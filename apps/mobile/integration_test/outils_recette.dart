// Outils des recettes jouées dans la vraie application (LUM-149, LUM-152) :
// un appareil simulé, et de quoi toucher l'écran comme une personne.
import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/data/open_data_layer_native.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/routeur.dart';
import 'package:lumiere/sync/connexion_compte.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Le réseau d'un appareil, que l'on peut couper.
class ReseauCoupable extends http.BaseClient {
  final _vrai = IOClient(HttpClient());
  var coupe = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest requete) {
    if (coupe) throw http.ClientException('réseau coupé');
    return _vrai.send(requete);
  }

  @override
  void close() => _vrai.close();
}

/// L'application sur un appareil : son dossier, ses préférences, son réseau.
class Appareil {
  Appareil._(this.nom, this.reseau, this.app);

  static Future<Appareil> neuf(
    String nom,
    String api,
    String compte, {
    String prenom = '',
  }) async {
    final dossier = await Directory.systemTemp.createTemp('lumiere-j5-$nom-');
    // Des préférences en mémoire, neuves : celles de l'appareil qui lance le
    // test ne sont ni lues ni changées.
    SharedPreferences.setMockInitialValues({'introVue': true});
    final preferences = await SharedPreferences.getInstance();
    final reseau = ReseauCoupable();
    final app = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        ouvrirDonneesProvider.overrideWithValue(
          () => openDataLayer(directory: dossier),
        ),
        adresseApiProvider.overrideWithValue(api),
        clientHttpProvider.overrideWithValue(reseau),
        jetonGoogleProvider.overrideWithValue(() async {
          final reponse = await reseau.get(
            Uri.parse('$api/essai/jeton?sub=$compte&prenom=$prenom'),
          );
          return (jsonDecode(reponse.body) as Map)['idToken'] as String;
        }),
      ],
    );
    addTearDown(() async {
      final donnees = await app.read(coucheDonneesProvider.future);
      app.dispose();
      // Les bases se ferment en tâche de fond ; `close` se rappelle sans mal.
      await donnees.close();
      reseau.close();
      await dossier.delete(recursive: true);
    });
    return Appareil._(nom, reseau, app);
  }

  final String nom;
  final ReseauCoupable reseau;
  final ProviderContainer app;

  SessionCompte get session => app.read(sessionCompteProvider);

  Future<List<JournalEvent>> journal() async =>
      (await app.read(coucheDonneesProvider.future)).events.all();

  Future<List<String>> ids() async =>
      [for (final e in await journal()) e.eventId]..sort();

  Future<int> reponses() async =>
      (await journal()).whereType<AnswerEvent>().length;
}

const boutonConnexion = 'Se connecter avec Google';

/// Passe sur [appareil], comme si on rouvrait l'application.
Future<void> prendre(WidgetTester tester, Appareil appareil) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: appareil.app,
      child: const LumiereApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

/// Attend que [vrai] le soit : la base et le réseau prennent un vrai temps.
Future<void> jusqua(
  WidgetTester tester,
  String quoi,
  Future<bool> Function() vrai,
) async {
  final fin = DateTime.now().add(const Duration(seconds: 30));
  while (!await vrai()) {
    if (DateTime.now().isAfter(fin)) {
      final textes = [
        for (final t in tester.widgetList<Text>(find.byType(Text)))
          t.data ?? t.textSpan?.toPlainText() ?? '',
      ].join(' | ');
      fail('Pas arrivé : $quoi. À l\'écran : $textes');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> attendre(WidgetTester tester, Finder cible) async {
  await jusqua(tester, '$cible', () async => cible.evaluate().isNotEmpty);
  // Laisse finir l'animation d'entrée de l'écran.
  await tester.pump(const Duration(milliseconds: 400));
}

/// Choisit chaque paire dans les menus, juste ou décalée d'un cran.
Future<void> associerPaires(
  WidgetTester tester,
  MatchingAnswerKey cle, {
  required bool juste,
}) async {
  for (final (i, attendu) in cle.correctRightIndices.indexed) {
    final voulu = juste ? attendu : (attendu + 1) % cle.right.length;
    await toucher(tester, find.byType(DropdownButtonFormField<int>).at(i));
    await toucher(tester, find.text(cle.right[voulu]).last);
  }
}

Future<void> toucher(WidgetTester tester, Finder cible) async {
  await attendre(tester, cible);
  // Ne fait défiler que s'il le faut, comme une personne : sinon le haut de
  // l'écran, où l'on lit le résultat, disparaîtrait.
  if (cible.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(cible.first);
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.tap(cible.first);
  await tester.pump(const Duration(milliseconds: 300));
}

void aller(Appareil appareil, String adresse) =>
    appareil.app.read(routeurProvider).go(adresse);

/// « N versets vus sur M », lu sur l'écran de Marc.
Future<String> versetsVus(WidgetTester tester, Appareil appareil) async {
  aller(appareil, '/');
  await attendre(tester, find.text('Faire un quiz'));
  aller(appareil, '/livre/Mark');
  final vus = find.textContaining(RegExp(r'versets? vus? sur'));
  await attendre(tester, vus);
  return tester.widget<Text>(vus.first).data!;
}

Future<void> ouvrirCompte(WidgetTester tester, Appareil appareil) async {
  aller(appareil, '/parametres/compte');
  await attendre(tester, find.text('Compte'));
}

/// Se connecte depuis l'écran Compte et attend la première synchronisation.
Future<void> connecter(WidgetTester tester, Appareil appareil) async {
  await toucher(tester, find.text(boutonConnexion));
  await attendre(tester, find.text('Synchronisé'));
  expect(appareil.session.connecte, isTrue);
}
