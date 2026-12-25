// LUM-154 : la voix entre joueurs, avec une doublure du micro.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/partie/moteur_webrtc.dart';
import 'package:lumiere/partie/voix.dart';
import 'package:lumiere/sync/client_camarades.dart';
import 'package:lumiere/sync/client_salon.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:lumiere/ui/partie/discussion.dart';
import 'package:lumiere/ui/screens/ecran_salon_branche.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

const _parler = 'Maintenir pour parler';
const _entendu = 'On vous entend';
const _repli = 'Le micro est désactivé. La discussion écrite reste disponible.';

class _Liaison extends LiaisonVoix {
  final recues = <Map<String, Object?>>[];
  var reprises = 0;
  var fermee = false;

  @override
  Future<Map<String, Object?>> offre() async => {'sdp': 'offre'};
  @override
  Future<Map<String, Object?>> repondre(Map<String, Object?> offre) async {
    recues.add(offre);
    return {'sdp': 'reponse'};
  }

  @override
  Future<void> accepter(Map<String, Object?> reponse) async =>
      recues.add(reponse);
  @override
  Future<void> reprendre() async => reprises++;
  @override
  Future<void> fermer() async => fermee = true;
}

class _Moteur implements MoteurVoix {
  var micro = false;
  var ouvertures = 0;
  var refuse = false;

  /// L'autorisation, quand on veut la faire attendre.
  Completer<void>? autorisation;
  final sorties = <_Liaison>[];
  final ecoutes = <_Liaison>[];

  @override
  Future<void> ouvrirMicro() async {
    await autorisation?.future;
    if (refuse) throw StateError('refusé');
    ouvertures++;
    micro = true;
  }

  @override
  Future<void> fermerMicro() async => micro = false;
  @override
  Future<LiaisonVoix> emettre() async {
    sorties.add(_Liaison());
    return sorties.last;
  }

  @override
  Future<LiaisonVoix> ecouter() async {
    ecoutes.add(_Liaison());
    return ecoutes.last;
  }
}

const _session = SessionCompte(compteId: 'anne', accessToken: 'a');

class _Session extends SessionCompteNotifier {
  @override
  SessionCompte build() => _session;
}

class _Salon extends ClientSalon {
  _Salon({this.libre = false}) : super(session: () => _session);

  final bool libre;
  final flux = StreamController<Object?>();
  final envoyes = <Map<String, Object?>>[];
  var bloques = <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>> appeler(
    String methode,
    String chemin, [
    Map<String, Object?> corps = const {},
  ]) async => {
    for (final liste in ['camarades', 'recues', 'envoyees']) liste: <Object?>[],
    'bloques': bloques,
  };

  @override
  Future<Map<String, Object?>> lire(String code) async => {
    'code': code,
    'livre': 'Mark',
    'statut': 'attente',
    'libre': libre,
    'hoteId': 'anne',
    'attendus': 1,
    'presents': [
      {'compteId': 'anne', 'nom': 'Anne'},
      {'compteId': 'paul', 'nom': 'Paul'},
    ],
  };

  @override
  WebSocketChannel direct(String code) => _Canal(this);
}

class _Canal implements WebSocketChannel {
  _Canal(this.salon);

  final _Salon salon;
  @override
  Stream<Object?> get stream => salon.flux.stream;
  @override
  WebSocketSink get sink => _Sortie(salon);
  @override
  dynamic noSuchMethod(Invocation appel) => super.noSuchMethod(appel);
}

class _Sortie implements WebSocketSink {
  _Sortie(this.salon);

  final _Salon salon;
  @override
  void add(Object? message) => salon.envoyes.add(
    Map<String, Object?>.from(jsonDecode('$message') as Map),
  );
  @override
  Future<void> close([int? code, String? raison]) async {}
  @override
  dynamic noSuchMethod(Invocation appel) => super.noSuchMethod(appel);
}

void main() {
  late _Moteur moteur;
  late VoixPartie voix;
  late List<Map<String, Object?>> envoyes;
  late TextEditingController saisie;

  setUp(() {
    moteur = _Moteur();
    envoyes = [];
    voix = VoixPartie(moteur: moteur, envoyer: envoyes.add)
      ..mettreAJour(ouverte: true, autres: {'paul'});
    saisie = TextEditingController();
  });
  tearDown(() {
    voix.dispose();
    saisie.dispose();
  });

  Future<void> monter(
    WidgetTester tester, {
    double echelle = 1,
    bool nuit = false,
  }) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: nuit ? themeSombre : themeClair,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, page) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(echelle)),
          child: page!,
        ),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: voix,
            builder: (context, _) => avecDiscussion(
              const SizedBox.expand(),
              Discussion(
                messages: const [
                  (compteId: 'paul', nom: 'Paul', texte: 'Bonjour'),
                ],
                moi: 'anne',
                saisie: saisie,
                onEnvoyer: () {},
                ouverte: voix.ouverte,
                voix: voix,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Laisse passer les étapes en attente.
  Future<void> etapes(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  testWidgets('appuyer ouvre le micro et la liaison, relâcher ferme le micro', (
    tester,
  ) async {
    await monter(tester);
    expect(moteur.ouvertures, 0, reason: 'rien avant le premier appui');
    final doigt = await tester.startGesture(
      tester.getCenter(find.text(_parler)),
    );
    await etapes(tester);
    expect(moteur.micro, isTrue);
    expect(find.text('Connexion…'), findsOneWidget);
    final offre = envoyes.single;
    expect((offre['type'], offre['a']), ('offre', 'paul'));

    voix.recevoir({
      'type': 'reponse',
      'de': 'paul',
      'donnees': {'sdp': 'r', 'id': (offre['donnees']! as Map)['id']},
    });
    moteur.sorties.single.onEtat!(true);
    await etapes(tester);
    expect(moteur.sorties.single.recues, hasLength(1));
    expect(find.text(_entendu), findsOneWidget);

    await doigt.up();
    await etapes(tester);
    expect(moteur.micro, isFalse);
    expect(find.text(_parler), findsOneWidget);

    // L'appui suivant reprend la même liaison.
    final encore = await tester.startGesture(
      tester.getCenter(find.text(_parler)),
    );
    await etapes(tester);
    expect(moteur.sorties, hasLength(1));
    expect(find.text(_entendu), findsOneWidget);
    await encore.up();
    await etapes(tester);
    expect(moteur.micro, isFalse);
  });

  testWidgets('au bout de 30 s, le micro se ferme sans relâcher', (
    tester,
  ) async {
    await monter(tester);
    final doigt = await tester.startGesture(
      tester.getCenter(find.text(_parler)),
    );
    await etapes(tester);
    moteur.sorties.single.onEtat!(true);
    await tester.pump(const Duration(seconds: 29));
    expect(moteur.micro, isTrue);
    await tester.pump(const Duration(seconds: 1));
    await etapes(tester);
    expect(moteur.micro, isFalse);
    await doigt.up();
    await etapes(tester);
  });

  testWidgets('la question coupe tout, et le bouton est inactif', (
    tester,
  ) async {
    await monter(tester);
    final doigt = await tester.startGesture(
      tester.getCenter(find.text(_parler)),
    );
    voix.recevoir({
      'type': 'offre',
      'de': 'paul',
      'donnees': {'sdp': 'o', 'id': '7'},
    });
    await etapes(tester);
    expect(envoyes.last, {
      'type': 'reponse',
      'a': 'paul',
      'donnees': {'sdp': 'reponse', 'id': '7'},
    });
    voix.mettreAJour(ouverte: false, autres: {'paul'});
    await etapes(tester);
    expect(moteur.micro, isFalse);
    expect(moteur.sorties.single.fermee, isTrue);
    expect(moteur.ecoutes.single.fermee, isTrue);
    expect(find.text(_parler), findsNothing);
    final bouton = tester.widget<IconButton>(find.byType(IconButton));
    expect(bouton.onPressed, isNull);
    voix.appuyer();
    voix.recevoir({
      'type': 'offre',
      'de': 'paul',
      'donnees': <String, Object?>{},
    });
    await etapes(tester);
    expect(moteur.micro, isFalse);
    expect(moteur.ecoutes, hasLength(1));
    await doigt.up();
    await etapes(tester);
  });

  testWidgets('micro refusé : le bouton laisse la place à la phrase, et '
      'l\'écrit reste', (tester) async {
    moteur.refuse = true;
    await monter(tester);
    await tester.tap(find.text(_parler));
    await etapes(tester);
    expect(find.text(_repli), findsOneWidget);
    expect(find.text(_parler), findsNothing);
    expect(find.text('Envoyer'), findsOneWidget);
    // Le refus tient jusqu'au bout de la partie.
    voix
      ..mettreAJour(ouverte: false, autres: {'paul'})
      ..mettreAJour(ouverte: true, autres: {'paul'});
    await etapes(tester);
    expect(find.text(_repli), findsOneWidget);
  });

  testWidgets('liaison impossible : la même phrase, puis un nouvel essai à la '
      'correction suivante', (tester) async {
    await monter(tester);
    final doigt = await tester.startGesture(
      tester.getCenter(find.text(_parler)),
    );
    await etapes(tester);
    await tester.pump(VoixPartie.delaiLiaison);
    await etapes(tester);
    expect(find.text(_repli), findsOneWidget);
    expect(moteur.micro, isFalse);
    await doigt.up();
    voix
      ..mettreAJour(ouverte: false, autres: {'paul'})
      ..mettreAJour(ouverte: true, autres: {'paul'});
    await etapes(tester);
    expect(find.text(_parler), findsOneWidget);
  });

  testWidgets('l\'autorisation donnée après avoir relâché n\'ouvre rien', (
    tester,
  ) async {
    moteur.autorisation = Completer();
    await monter(tester);
    await tester.tap(find.text(_parler));
    await etapes(tester);
    moteur.autorisation!.complete();
    await etapes(tester);
    expect(moteur.micro, isFalse);
    expect(envoyes, isEmpty);
    expect(find.text(_parler), findsOneWidget);
  });

  testWidgets('au clavier et au lecteur d\'écran', (tester) async {
    final semantique = tester.ensureSemantics();
    await monter(tester);
    Focus.of(tester.element(find.text(_parler))).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await etapes(tester);
    expect(moteur.micro, isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await etapes(tester);
    expect(moteur.micro, isFalse);

    // Sans pouvoir maintenir : un toucher ouvre, le suivant ferme.
    tester.semantics.tap(find.semantics.byLabel(_parler));
    await etapes(tester);
    expect(moteur.micro, isTrue);
    tester.semantics.tap(find.semantics.byLabel('Connexion…'));
    await etapes(tester);
    expect(moteur.micro, isFalse);
    semantique.dispose();
    voix.couper();
  });

  testWidgets('un joueur parti ne s\'entend plus ; un inconnu jamais', (
    tester,
  ) async {
    voix
      ..mettreAJour(ouverte: true, autres: {'paul', 'lea'})
      ..recevoir({
        'type': 'offre',
        'de': 'paul',
        'donnees': {'id': '1'},
      })
      ..recevoir({
        'type': 'offre',
        'de': 'lea',
        'donnees': {'id': '1'},
      })
      ..recevoir({
        'type': 'offre',
        'de': 'max',
        'donnees': {'id': '1'},
      });
    await etapes(tester);
    expect(moteur.ecoutes, hasLength(2));
    voix.recevoir({'type': 'voix_finie', 'compteId': 'paul'});
    expect([for (final l in moteur.ecoutes) l.fermee], [true, false]);
  });

  for (final (nuit, echelle) in [(false, 1.0), (true, 2.0)]) {
    testWidgets('tient sur un petit téléphone, texte à '
        '${(echelle * 100).round()} %', (tester) async {
      await monter(tester, echelle: echelle, nuit: nuit);
      expect(tester.takeException(), isNull);
      final doigt = await tester.startGesture(
        tester.getCenter(find.text(_parler)),
      );
      await etapes(tester);
      expect(moteur.micro, isTrue);
      await doigt.up();
      await etapes(tester);
      moteur.refuse = true;
      await tester.tap(find.text(_parler));
      await etapes(tester);
      expect(find.text(_repli), findsOneWidget);
      expect(tester.takeException(), isNull);
      voix.couper();
    });
  }

  group('dans la vraie salle', () {
    Future<_Salon> ouvrir(WidgetTester tester, {bool libre = false}) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final salon = _Salon(libre: libre);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionCompteProvider.overrideWith(_Session.new),
            adresseApiProvider.overrideWithValue('http://serveur.test'),
            clientHttpProvider.overrideWithValue(
              MockClient((_) async => http.Response('{}', 200)),
            ),
            clientSalonProvider.overrideWithValue(salon),
            moteurVoixProvider.overrideWithValue(moteur),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: EcranAttenteBranche(code: 'ABCDEF'),
          ),
        ),
      );
      await etapes(tester);
      return salon;
    }

    testWidgets('la première question coupe le micro ouvert dans la salle '
        'd\'attente', (tester) async {
      final salon = await ouvrir(tester);
      final doigt = await tester.startGesture(
        tester.getCenter(find.text(_parler)),
      );
      await etapes(tester);
      expect(moteur.micro, isTrue);
      expect(salon.envoyes.last['type'], 'offre');
      expect(salon.envoyes.last['a'], 'paul');
      salon.flux.add(
        jsonEncode({
          'type': 'question',
          'index': 0,
          'question': {
            'mode': 'choice',
            'patternId': 'fillBlankChoice',
            'prompt': 'Complétez le verset.',
            'passage': [const PassageSegment.text('Dieu créa ').toJson()],
            'choix': ['les cieux', 'la mer'],
          },
        }),
      );
      await etapes(tester);
      expect(moteur.micro, isFalse);
      expect(moteur.sorties.single.fermee, isTrue);
      expect(find.text(_parler), findsNothing);
      await doigt.up();
      await etapes(tester);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'bloquer un joueur coupe aussitôt la voix, dans les deux sens',
      (tester) async {
        final salon = await ouvrir(tester);
        salon.flux.add(
          jsonEncode({
            'type': 'offre',
            'de': 'paul',
            'donnees': <String, Object?>{},
          }),
        );
        final doigt = await tester.startGesture(
          tester.getCenter(find.text(_parler)),
        );
        await etapes(tester);
        expect(moteur.micro, isTrue);
        expect(moteur.ecoutes.single.fermee, isFalse);
        salon.bloques = [
          {'compteId': 'paul', 'nom': 'Paul'},
        ];
        ProviderScope.containerOf(
          tester.element(find.byType(EcranAttenteBranche)),
        ).invalidate(camaradesProvider);
        await etapes(tester);
        expect(moteur.micro, isFalse);
        expect(moteur.sorties.single.fermee, isTrue);
        expect(moteur.ecoutes.single.fermee, isTrue);
        expect(find.text(_parler), findsNothing);
        await doigt.up();
        await etapes(tester);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('pas de voix dans une partie ouverte à tous', (tester) async {
      final salon = await ouvrir(tester, libre: true);
      expect(find.text(_parler), findsNothing);
      salon.flux.add(
        jsonEncode({
          'type': 'offre',
          'de': 'paul',
          'donnees': <String, Object?>{},
        }),
      );
      await etapes(tester);
      expect(moteur.ecoutes, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  });

  test('aucun appel d\'enregistrement dans l\'application', () {
    final fautifs = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          if (RegExp('MediaRecorder|startRecord')
              .hasMatch(f.readAsStringSync()))
            f.path,
    ];
    expect(fautifs, isEmpty);
  });
}
