// LUM-149 : la recette du jalon J5, jouée dans la vraie application (vrai
// corpus, vrai générateur, vraies bases) contre la vraie API.
//
//   1. Jouer hors ligne sur le téléphone, puis se connecter.
//   2. Ouvrir un second appareil avec le même compte, y retrouver la
//      progression.
//   3. Jouer sur le second, puis voir le résultat sur le téléphone.
//   4. Se déconnecter, puis se reconnecter.
//   5. Supprimer le compte et vérifier qu'il est effacé.
//
// Les deux appareils sont deux applications séparées dans le même test :
// chacune a son dossier, ses préférences et son réseau. Seule la fenêtre de
// Google est remplacée par un compte de test, neuf à chaque lancement.
//
// Dans la CI et sur un poste, sans appareil : test/sync/recette_j5_test.dart.
// Sur l'émulateur Android, l'API d'essai étant démarrée sur le poste
// (apps/server/test/serveur_essai.dart) :
//   flutter test integration_test/j5_recette_test.dart -d <appareil> \
//     --dart-define=API_ESSAI=http://10.0.2.2:8099
//
// Le Web n'est pas joué ici : voir la liste de docs/runbooks/serveur.md.
import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:integration_test/integration_test.dart';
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
class _Reseau extends http.BaseClient {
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
class _Appareil {
  _Appareil._(this.nom, this.reseau, this.app);

  static Future<_Appareil> neuf(String nom, String api, String compte) async {
    final dossier = await Directory.systemTemp.createTemp('lumiere-j5-$nom-');
    // Des préférences en mémoire, neuves : celles de l'appareil qui lance le
    // test ne sont ni lues ni changées.
    SharedPreferences.setMockInitialValues({'introVue': true});
    final preferences = await SharedPreferences.getInstance();
    final reseau = _Reseau();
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
            Uri.parse('$api/essai/jeton?sub=$compte'),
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
    return _Appareil._(nom, reseau, app);
  }

  final String nom;
  final _Reseau reseau;
  final ProviderContainer app;

  SessionCompte get session => app.read(sessionCompteProvider);

  Future<List<JournalEvent>> journal() async =>
      (await app.read(coucheDonneesProvider.future)).events.all();

  Future<List<String>> ids() async =>
      [for (final e in await journal()) e.eventId]..sort();

  Future<int> reponses() async =>
      (await journal()).whereType<AnswerEvent>().length;
}

void main() => recetteJ5(const String.fromEnvironment('API_ESSAI'));

/// La recette contre l'API d'essai à l'adresse [api].
void recetteJ5(String api) {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  // Deux appareils, donc deux bases, dans un même test.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets(
    'J5 : hors ligne, connexion, second appareil, retour, '
    'déconnexion, suppression',
    (tester) async {
      final compte = 'recette-${DateTime.now().microsecondsSinceEpoch}';
      final telephone = await _Appareil.neuf('telephone', api, compte);
      final ordinateur = await _Appareil.neuf('ordinateur', api, compte);

      // 1. Hors ligne : une série, puis une connexion impossible.
      telephone.reseau.coupe = true;
      await _prendre(tester, telephone);
      expect(await _versetsVus(tester, telephone), startsWith('0 verset'));
      final premiere = await _jouerUneSerie(tester, telephone);
      final apresUneSerie = await _versetsVus(tester, telephone);
      expect(apresUneSerie, isNot(startsWith('0 verset')));

      await _ouvrirCompte(tester, telephone);
      await _toucher(tester, find.text(_connexion));
      await _attendre(tester, find.textContaining('n\'a pas abouti'));
      expect(telephone.session.connecte, isFalse);
      expect(await telephone.reponses(), premiere);

      // Le réseau revient.
      telephone.reseau.coupe = false;
      await _connecter(tester, telephone);
      await _attendre(
        tester,
        find.text(
          '$premiere réponses de cet appareil ont été ajoutées '
          'à votre compte.',
        ),
      );

      // 2. Le même compte sur un second appareil, vide.
      await _prendre(tester, ordinateur);
      expect(await _versetsVus(tester, ordinateur), startsWith('0 verset'));
      await _ouvrirCompte(tester, ordinateur);
      await _connecter(tester, ordinateur);
      expect(await ordinateur.ids(), await telephone.ids());
      expect(await _versetsVus(tester, ordinateur), apresUneSerie);

      // 3. Une série sur le second ; elle part seule, à la fin de la série.
      final seconde = await _jouerUneSerie(tester, ordinateur);
      final apresDeuxSeries = await _versetsVus(tester, ordinateur);
      expect(apresDeuxSeries, isNot(apresUneSerie));
      final toutes = await ordinateur.ids();
      await _jusqua(
        tester,
        'la série du second appareil part au serveur',
        () async => ordinateur.session.synchronises.containsAll(toutes),
      );

      // Rouvrir l'application sur le téléphone suffit à la recevoir.
      await _prendre(tester, telephone);
      await _jusqua(
        tester,
        'le téléphone reçoit la série du second appareil',
        () async => (await telephone.ids()).length == toutes.length,
      );
      expect(await telephone.ids(), toutes);
      expect(await telephone.reponses(), premiere + seconde);
      expect(await _versetsVus(tester, telephone), apresDeuxSeries);

      // 4. Se déconnecter en gardant la progression, puis se reconnecter.
      await _ouvrirCompte(tester, telephone);
      await _toucher(tester, find.text('Se déconnecter'));
      await _toucher(tester, find.text('Garder la progression'));
      await _attendre(tester, find.text(_connexion));
      expect(telephone.session.connecte, isFalse);
      expect(await telephone.ids(), toutes);
      await _connecter(tester, telephone);
      expect(await telephone.ids(), toutes);
      expect(await _versetsVus(tester, telephone), apresDeuxSeries);

      // 5. Supprimer le compte, avec les deux confirmations.
      await _ouvrirCompte(tester, telephone);
      await _toucher(tester, find.text('Supprimer mon compte'));
      await _attendre(tester, find.textContaining('sur le serveur ?'));
      await _toucher(tester, find.text('Continuer'));
      await _attendre(tester, find.textContaining('seconde fois'));
      await _toucher(tester, find.text('Continuer'));
      await _attendre(tester, find.text(_connexion));
      // La progression de l'appareil reste, comme l'écran l'a promis.
      expect(await telephone.ids(), toutes);

      // Le second appareil est prévenu, et ne perd rien non plus.
      await _prendre(tester, ordinateur);
      await _jusqua(
        tester,
        'la session du second appareil se ferme',
        () async => !ordinateur.session.connecte,
      );
      expect(await ordinateur.ids(), toutes);

      // Le serveur n'a plus rien : un appareil neuf, avec la même identité
      // Google, ne reçoit aucune réponse.
      final neuf = await _Appareil.neuf('neuf', api, compte);
      await _prendre(tester, neuf);
      await _ouvrirCompte(tester, neuf);
      await _connecter(tester, neuf);
      expect(await neuf.ids(), isEmpty);
      expect(await _versetsVus(tester, neuf), startsWith('0 verset'));

      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: api.isEmpty,
    timeout: const Timeout(Duration(minutes: 8)),
  );
}

const _connexion = 'Se connecter avec Google';

/// Passe sur [appareil], comme si on rouvrait l'application.
Future<void> _prendre(WidgetTester tester, _Appareil appareil) async {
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
Future<void> _jusqua(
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

Future<void> _attendre(WidgetTester tester, Finder cible) async {
  await _jusqua(tester, '$cible', () async => cible.evaluate().isNotEmpty);
  // Laisse finir l'animation d'entrée de l'écran.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _toucher(WidgetTester tester, Finder cible) async {
  await _attendre(tester, cible);
  // Ne fait défiler que s'il le faut, comme une personne : sinon le haut de
  // l'écran, où l'on lit le résultat, disparaîtrait.
  if (cible.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(cible.first);
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.tap(cible.first);
  await tester.pump(const Duration(milliseconds: 300));
}

void _aller(_Appareil appareil, String adresse) =>
    appareil.app.read(routeurProvider).go(adresse);

/// « N versets vus sur M », lu sur l'écran de Marc.
Future<String> _versetsVus(WidgetTester tester, _Appareil appareil) async {
  _aller(appareil, '/');
  await _attendre(tester, find.text('Faire un quiz'));
  _aller(appareil, '/livre/Mark');
  final vus = find.textContaining(RegExp(r'versets? vus? sur'));
  await _attendre(tester, vus);
  return tester.widget<Text>(vus.first).data!;
}

Future<void> _ouvrirCompte(WidgetTester tester, _Appareil appareil) async {
  _aller(appareil, '/parametres/compte');
  await _attendre(tester, find.text('Compte'));
}

/// Se connecte depuis l'écran Compte et attend la première synchronisation.
Future<void> _connecter(WidgetTester tester, _Appareil appareil) async {
  await _toucher(tester, find.text(_connexion));
  await _attendre(tester, find.text('Synchronisé'));
  expect(appareil.session.connecte, isTrue);
}

/// Joue une série de découverte de Marc, toute juste, jusqu'au bilan. Rend
/// le nombre de questions.
Future<int> _jouerUneSerie(WidgetTester tester, _Appareil appareil) async {
  _aller(appareil, '/livre/Mark');
  await _toucher(tester, find.text('Nouvelle série'));
  await _attendre(tester, find.textContaining('1/'));

  final donnees = await appareil.app.read(coucheDonneesProvider.future);
  final etat = projectJournal(await donnees.events.byBook('Mark')).book('Mark');
  final enCours = etat.series.values.singleWhere((s) => s.isInProgress);
  final questions = (await donnees.series.load(enCours.seriesId))!.questions;

  for (final (i, question) in questions.indexed) {
    await _attendre(tester, find.text('${i + 1}/${questions.length}'));
    switch (question.answerKey) {
      case ChoiceAnswerKey(:final correctIndex):
        await _toucher(tester, find.text('${'ABCD'[correctIndex]}.'));
        await _toucher(tester, find.text('Valider'));
      case TypingAnswerKey(:final blanks):
        await _attendre(tester, find.byType(TextField));
        for (final (j, trou) in blanks.indexed) {
          await tester.enterText(
            find.byType(TextField).at(j),
            trou.acceptedForms.first,
          );
        }
        await _toucher(tester, find.text('Valider'));
      case OrderingAnswerKey():
        // L'ordre proposé est validé tel quel : juste ou non, peu importe.
        await _toucher(tester, find.text('Valider'));
      case TrueFalseAnswerKey(:final isTrue):
        await _toucher(tester, find.text(isTrue ? 'Vrai' : 'Faux'));
    }
    await _toucher(
      tester,
      find.text(
        i < questions.length - 1 ? 'Question suivante' : 'Voir le bilan',
      ),
    );
  }
  await _attendre(tester, find.textContaining('bonnes réponses'));
  return questions.length;
}
