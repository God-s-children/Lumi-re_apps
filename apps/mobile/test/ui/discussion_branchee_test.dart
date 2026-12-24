// LUM-153 : la discussion branchée sur le direct d'une salle.
import 'dart:async';
import 'dart:convert';

import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/sync/client_salon.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:lumiere/ui/partie/discussion.dart';
import 'package:lumiere/ui/screens/ecran_salon_branche.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

const _session = SessionCompte(compteId: 'anne', accessToken: 'a');

class _Session extends SessionCompteNotifier {
  @override
  SessionCompte build() => _session;
}

/// Une salle qui attend, et un canal tenu par le test.
class _FauxSalon extends ClientSalon {
  _FauxSalon({this.libre = false}) : super(session: () => _session);

  final bool libre;
  final flux = StreamController<Object?>();
  final envois = <Object?>[];

  void recevoir(Map<String, Object?> message) => flux.add(jsonEncode(message));

  /// Les textes écrits par le joueur.
  List<Object?> get textes => [
    for (final envoi in envois)
      if (jsonDecode('$envoi') case {'type': 'message', 'texte': final texte})
        texte,
  ];

  @override
  Future<Map<String, Object?>> lire(String code) async => {
    'code': code,
    'livre': 'Mark',
    'statut': 'attente',
    'hote': 'anne',
    'places': 3,
    'libre': libre,
    'presents': [
      {'compteId': 'anne', 'nom': 'Anne'},
      {'compteId': 'paul', 'nom': 'Paul'},
    ],
  };

  @override
  WebSocketChannel direct(String code) => _Canal(flux.stream, _Sortie(envois));
}

/// Seulement ce que l'écran utilise d'un canal.
class _Canal implements WebSocketChannel {
  _Canal(this.stream, this.sink);

  @override
  final Stream<Object?> stream;
  @override
  final WebSocketSink sink;

  @override
  dynamic noSuchMethod(Invocation appel) => super.noSuchMethod(appel);
}

class _Sortie implements WebSocketSink {
  _Sortie(this.envois);

  final List<Object?> envois;

  @override
  void add(Object? message) => envois.add(message);
  @override
  Future<void> close([int? code, String? raison]) async {}

  @override
  dynamic noSuchMethod(Invocation appel) => super.noSuchMethod(appel);
}

void main() {
  Future<void> avancer(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  Future<void> monter(WidgetTester tester, _FauxSalon salon) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionCompteProvider.overrideWith(_Session.new),
          adresseApiProvider.overrideWithValue('https://api.exemple'),
          clientSalonProvider.overrideWithValue(salon),
          coucheDonneesProvider.overrideWith(
            (ref) async => DataLayer(
              corpus: InMemoryCorpus.markSample(),
              events: InMemoryEventStore(),
              series: InMemorySeriesStore(),
              storage: 'mémoire',
              close: () async {},
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const EcranAttenteBranche(code: 'ABCDE'),
        ),
      ),
    );
    await avancer(tester);
  }

  final champ = find.descendant(
    of: find.byType(Discussion),
    matching: find.byType(TextField),
  );
  String saisie(WidgetTester tester) =>
      tester.widget<TextField>(champ).controller!.text;

  Future<void> ecrire(WidgetTester tester, String texte) async {
    await tester.enterText(champ, texte);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await avancer(tester);
  }

  testWidgets('le champ se vide quand la salle a reçu le message', (
    tester,
  ) async {
    final salon = _FauxSalon();
    await monter(tester, salon);
    await ecrire(tester, 'Bonjour');
    expect(salon.textes, ['Bonjour']);
    expect(saisie(tester), 'Bonjour');

    salon.recevoir({
      'type': 'message',
      'compteId': 'anne',
      'nom': 'Anne',
      'texte': 'Bonjour',
    });
    await avancer(tester);
    expect(saisie(tester), isEmpty);
    expect(find.textContaining('Bonjour', findRichText: true), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('un message refusé ou sans réponse reste dans le champ', (
    tester,
  ) async {
    final salon = _FauxSalon();
    await monter(tester, salon);
    await ecrire(tester, 'Bonjour');
    salon.recevoir({'type': 'refus', 'erreur': 'debit', 'message': ''});
    await avancer(tester);
    expect(find.textContaining('Trop de messages'), findsOneWidget);
    expect(saisie(tester), 'Bonjour');

    await ecrire(tester, 'Bonjour');
    expect(salon.textes, hasLength(2));
    expect(find.textContaining('Trop de messages'), findsNothing);
    await tester.pump(const Duration(seconds: 9));
    expect(find.textContaining('n\'est pas parti'), findsOneWidget);
    expect(saisie(tester), 'Bonjour');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pas de discussion dans une partie ouverte à tous', (
    tester,
  ) async {
    await monter(tester, _FauxSalon(libre: true));
    expect(find.text('Paul'), findsOneWidget);
    expect(find.byType(Discussion), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('arrivé pendant une question : le texte reste, sans erreur à la '
      'correction suivante', (tester) async {
    final salon = _FauxSalon();
    await monter(tester, salon);
    await ecrire(tester, 'Bonjour');
    salon.recevoir({'type': 'refus', 'erreur': 'question_en_cours'});
    await avancer(tester);
    expect(saisie(tester), 'Bonjour');
    expect(find.textContaining('reprend après'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
