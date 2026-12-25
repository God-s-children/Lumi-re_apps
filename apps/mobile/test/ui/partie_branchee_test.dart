// LUM-152 : l'écran de partie branché, quand le réseau ou le temps manquent.
import 'dart:async';
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/sync/client_salon.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:lumiere/ui/screens/ecran_salon_branche.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

const _session = SessionCompte(compteId: 'anne', accessToken: 'a');

final _question = <String, Object?>{
  'type': 'question',
  'index': 0,
  'question': {
    'mode': 'choice',
    'patternId': 'fillBlankChoice',
    'prompt': 'Complétez le verset.',
    'passage': [const PassageSegment.text('Dieu créa ').toJson()],
    'choix': ['les cieux', 'la mer'],
  },
};

class _Session extends SessionCompteNotifier {
  @override
  SessionCompte build() => _session;
}

/// Un salon sans serveur : ses réponses et ses canaux sont donnés d'avance.
class _FauxSalon extends ClientSalon {
  _FauxSalon() : super(session: () => _session);

  var lectures = 0;
  var canalCoupe = false;
  var canaux = 0;

  /// Les erreurs des prochaines lectures, dans l'ordre.
  final pannes = <Object>[];
  Object? refus;
  var reponses = 0;
  Map<String, Object?> jeu = _question;
  final flux = <StreamController<Object?>>[];

  /// Une réponse du serveur qui n'arrive jamais.
  var muet = false;

  @override
  Future<Map<String, Object?>> lire(String code) async {
    lectures++;
    if (lectures > 1 && pannes.isNotEmpty) throw pannes.removeAt(0);
    return {'code': code, 'livre': 'Mark', 'statut': 'enCours', 'jeu': jeu};
  }

  @override
  Future<Map<String, Object?>> repondre({
    required String code,
    required int index,
    required Map<String, Object?> reponse,
  }) async {
    reponses++;
    if (muet) await Completer<void>().future;
    if (refus case final Object erreur) throw erreur;
    return {'ok': true};
  }

  @override
  WebSocketChannel direct(String code) {
    canaux++;
    final canal = StreamController<Object?>();
    flux.add(canal);
    if (canalCoupe) unawaited(canal.close());
    return _Canal(canal.stream);
  }
}

/// Seulement ce que l'écran utilise d'un canal.
class _Canal implements WebSocketChannel {
  _Canal(this.stream);

  @override
  final Stream<Object?> stream;
  @override
  final WebSocketSink sink = _Sortie();

  @override
  dynamic noSuchMethod(Invocation appel) => super.noSuchMethod(appel);
}

class _Sortie implements WebSocketSink {
  @override
  void add(Object? message) {}
  @override
  Future<void> close([int? code, String? raison]) async {}

  @override
  dynamic noSuchMethod(Invocation appel) => super.noSuchMethod(appel);
}

void main() {
  late _FauxSalon salon;

  Future<void> monter(WidgetTester tester, {Future<void>? versetsPrets}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionCompteProvider.overrideWith(_Session.new),
          adresseApiProvider.overrideWithValue('https://api.exemple'),
          clientSalonProvider.overrideWithValue(salon),
          coucheDonneesProvider.overrideWith((ref) async {
            await versetsPrets;
            return DataLayer(
              corpus: InMemoryCorpus.markSample(),
              events: InMemoryEventStore(),
              series: InMemorySeriesStore(),
              storage: 'mémoire',
              close: () async {},
            );
          }),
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
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  Future<void> valider(WidgetTester tester) async {
    await tester.tap(find.text('les cieux'));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  setUp(() => salon = _FauxSalon());

  testWidgets('trop tard, ou réseau coupé : un message, pas l\'écran '
      'd\'erreur, et on peut renvoyer', (tester) async {
    await monter(tester);
    salon.refus = ErreurSalon('close', 'Cette question est close.');
    await valider(tester);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Trop tard'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));

    salon.refus = http.ClientException('coupé');
    await tester.tap(find.text('Valider'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('n\'a pas confirmé'), findsOneWidget);

    salon.refus = null;
    await tester.tap(find.text('Valider'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Réponse envoyée'), findsOneWidget);
    expect(salon.reponses, 3);
    await tester.pumpWidget(const SizedBox());
  });

  Map<String, Object?> question({int reste = 20000, List<String>? repondu}) => {
    ..._question,
    'resteMs': reste,
    'repondu': repondu ?? <String>[],
  };

  testWidgets('le temps restant descend, et se recale au message suivant '
      '(LUM-169)', (tester) async {
    salon.jeu = question(reste: 12000);
    await monter(tester);
    expect(find.text('Il reste 12 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Il reste 9 s'), findsOneWidget);
    salon.flux.last.add(jsonEncode(question(reste: 5000)));
    await tester.pump();
    await tester.pump();
    expect(find.text('Il reste 5 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Temps écoulé'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('revenir après avoir répondu ne repose pas la question', (
    tester,
  ) async {
    salon.jeu = question(repondu: ['anne']);
    await monter(tester);
    expect(find.text('Réponse envoyée'), findsOneWidget);
    expect(find.text('Valider'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('la réponse est arrivée mais sa confirmation s\'est perdue : '
      'aucune erreur', (tester) async {
    salon
      ..jeu = question()
      ..muet = true;
    await monter(tester);
    await valider(tester);
    salon.flux.last.add(jsonEncode(question(repondu: ['anne'])));
    await tester.pump();
    await tester.pump();
    expect(find.text('Réponse envoyée'), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sans aucune confirmation, on peut renvoyer', (tester) async {
    salon
      ..jeu = question()
      ..muet = true;
    await monter(tester);
    await valider(tester);
    await tester.pump(const Duration(seconds: 8));
    await tester.pump();
    expect(find.textContaining('n\'a pas confirmé'), findsOneWidget);
    salon.muet = false;
    await tester.tap(find.text('Valider'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Réponse envoyée'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('une question en retard n\'efface pas sa correction', (
    tester,
  ) async {
    salon.jeu = question();
    await monter(tester);
    salon.flux.last
      ..add(
        jsonEncode({
          'type': 'cloture',
          'index': 0,
          'correction': {'reponseAttendue': 'les cieux'},
          'resultats': <Object?>[],
        }),
      )
      ..add(jsonEncode(question(repondu: ['anne'])));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('les cieux'), findsOneWidget);
    expect(find.text('Réponse envoyée'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('un canal qui se ferme sans cesse ne fait pas des reprises sans '
      'fin', (tester) async {
    salon.canalCoupe = true;
    await monter(tester);
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // À 1, 3 et 7 secondes, après la première ouverture.
    expect(salon.lectures, 4);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('après une coupure, une erreur passagère du serveur n\'arrête '
      'pas les reprises', (tester) async {
    salon
      ..canalCoupe = true
      ..pannes.addAll([
        ErreurSalon('erreur', 'Panne.'),
        ErreurSalon('trop_de_requetes', 'Trop de requêtes.'),
      ]);
    await monter(tester);
    expect(salon.lectures, 1);
    salon.canalCoupe = false;
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Deux pannes, puis le retour à 7 secondes.
    expect(salon.lectures, 4);
    expect(salon.canaux, 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('une salle inconnue arrête les reprises', (tester) async {
    salon
      ..canalCoupe = true
      ..pannes.add(ErreurSalon('code_inconnu', 'Code inconnu.'));
    await monter(tester);
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(salon.lectures, 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('quitter pendant le chargement des versets n\'ouvre pas de '
      'canal', (tester) async {
    final attente = Completer<void>();
    await monter(tester, versetsPrets: attente.future);
    await tester.pumpWidget(const SizedBox());
    attente.complete();
    await tester.pump();
    await tester.pump();
    expect(salon.canaux, 0);
  });

  test('le salon passe par le client HTTP de l\'application', () async {
    final app = ProviderContainer(
      overrides: [
        sessionCompteProvider.overrideWith(_Session.new),
        adresseApiProvider.overrideWithValue('https://api.exemple'),
        clientHttpProvider.overrideWithValue(
          MockClient(
            (requete) async => http.Response('{"code":"${requete.url}"}', 200),
          ),
        ),
      ],
    );
    addTearDown(app.dispose);
    final salle = await app.read(clientSalonProvider).lire('ABCDE');
    expect(salle['code'], 'https://api.exemple/v1/parties/ABCDE');
  });
}
