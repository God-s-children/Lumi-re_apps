// LUM-153 : la discussion écrite d'une salle, à l'écran.

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/partie/discussion.dart';
import 'package:lumiere/ui/screens/ecran_partie.dart';
import 'package:lumiere/ui/screens/ecran_salon.dart';
import 'package:material_ui/material_ui.dart';

const _fermee = 'La discussion reprend après la correction.';

const _messages = <MessageSalon>[
  (compteId: 'anne', nom: 'Anne', texte: 'Bonjour'),
  (compteId: 'paul', nom: 'Paul', texte: 'Bonjour Anne'),
];

void main() {
  late TextEditingController saisie;
  setUp(() => saisie = TextEditingController());
  tearDown(() => saisie.dispose());

  Discussion discussion({
    bool ouverte = true,
    VoidCallback? onEnvoyer,
    List<MessageSalon> messages = _messages,
    String? erreur,
  }) => Discussion(
    messages: messages,
    moi: 'anne',
    saisie: saisie,
    onEnvoyer: onEnvoyer ?? () {},
    ouverte: ouverte,
    erreur: erreur,
  );

  Future<void> monter(
    WidgetTester tester,
    Widget ecran, {
    Size taille = const Size(360, 640),
    double echelle = 1,
    double clavier = 0,
    bool nuit = false,
  }) async {
    tester.view.physicalSize = taille;
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = FakeViewPadding(bottom: clavier);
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
        home: ecran,
      ),
    );
    await tester.pumpAndSettle();
  }

  EcranPartie partie(PhasePartie phase, {required Discussion discussion}) =>
      EcranPartie(
        phase: phase,
        nomLivre: 'Marc',
        question: questionDuJeu(_question),
        bilan: const {'phrase': 'Gagnant : Anne', 'lignes': <Object?>[]},
        onQuitter: () {},
        onLivres: () {},
        discussion: discussion,
      );

  EcranAttentePartie attente(Discussion discussion) => EcranAttentePartie(
    code: 'ABCDEF',
    presents: const ['Anne', 'Paul'],
    attendus: 1,
    hote: true,
    onCopier: () {},
    onAnnuler: () {},
    onCommencer: () {},
    discussion: discussion,
  );

  testWidgets('dans la salle, on lit et on envoie', (tester) async {
    var envois = 0;
    await monter(tester, attente(discussion(onEnvoyer: () => envois++)));
    expect(find.text('Vous : Bonjour'), findsOneWidget);
    expect(find.text('Paul : Bonjour Anne'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'On commence ?');
    await tester.tap(find.text('Envoyer'));
    await tester.testTextInput.receiveAction(TextInputAction.send);
    expect(envois, 2);
  });

  testWidgets('texte à 200 % : le champ garde sa place, le bouton son nom', (
    tester,
  ) async {
    var envois = 0;
    await monter(
      tester,
      attente(discussion(onEnvoyer: () => envois++)),
      echelle: 2,
    );
    expect(tester.getSize(find.byType(TextField)).width, greaterThan(250));
    await tester.tap(find.byTooltip('Envoyer'));
    expect(envois, 1);
  });

  testWidgets('pendant la question, le champ est fermé et dit pourquoi ; les '
      'messages restent', (tester) async {
    for (final phase in [PhasePartie.question, PhasePartie.envoyee]) {
      await monter(
        tester,
        partie(phase, discussion: discussion(ouverte: false)),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(find.text(_fermee), findsOneWidget);
      expect(find.text('Envoyer'), findsNothing);
      expect(find.text('Paul : Bonjour Anne'), findsOneWidget);
    }
  });

  testWidgets('le clavier d\'une réponse ne laisse que la question', (
    tester,
  ) async {
    await monter(
      tester,
      partie(PhasePartie.question, discussion: discussion(ouverte: false)),
      clavier: 280,
    );
    expect(find.byType(Discussion), findsNothing);
  });

  testWidgets('ouvrir puis fermer le clavier garde la réponse commencée', (
    tester,
  ) async {
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.question,
        nomLivre: 'Marc',
        question: questionDuJeu(_aEcrire),
        onValider: (_) async {},
        onQuitter: () {},
        onLivres: () {},
        discussion: discussion(ouverte: false),
      ),
    );
    final champ = find.byWidgetPredicate(
      (w) => w is TextField && w.enabled != false,
    );
    await tester.tap(champ);
    for (final hauteur in [280.0, 0.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: hauteur);
      await tester.pumpAndSettle();
      if (hauteur > 0) await tester.enterText(champ, 'les cieux');
      await tester.pumpAndSettle();
      expect(find.byType(Discussion), findsNWidgets(hauteur > 0 ? 0 : 1));
      expect(find.text('les cieux'), findsOneWidget);
    }
  });

  for (final (nom, taille, clavier, echelle) in [
    ('petit téléphone', const Size(360, 640), 0.0, 1.0),
    ('petit téléphone et clavier', const Size(360, 640), 280.0, 1.0),
    ('téléphone couché et clavier', const Size(640, 360), 200.0, 1.0),
    ('texte à 200 %', const Size(360, 800), 0.0, 2.0),
    ('texte à 200 % et clavier', const Size(360, 800), 300.0, 2.0),
    ('ordinateur', const Size(1280, 800), 0.0, 1.0),
  ]) {
    testWidgets('$nom : rien ne déborde', (tester) async {
      final longs = <MessageSalon>[
        for (var i = 0; i < 40; i++)
          (
            compteId: 'paul',
            nom: 'Paul',
            texte: 'Un message $i ${'mot ' * 45}',
          ),
      ];
      for (final ecran in [
        attente(discussion(messages: longs, erreur: 'Message non parti.')),
        for (final phase in [
          PhasePartie.question,
          PhasePartie.envoyee,
          PhasePartie.cloture,
          PhasePartie.bilan,
        ])
          partie(
            phase,
            discussion: discussion(
              messages: longs,
              ouverte:
                  phase == PhasePartie.cloture || phase == PhasePartie.bilan,
            ),
          ),
      ]) {
        await monter(
          tester,
          ecran,
          taille: taille,
          clavier: clavier,
          echelle: echelle,
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  for (final nuit in [false, true]) {
    testWidgets('${nuit ? 'nuit' : 'jour'} : cibles, libellés, contraste', (
      tester,
    ) async {
      final semantique = tester.ensureSemantics();
      for (final ouverte in [true, false]) {
        await monter(
          tester,
          partie(
            ouverte ? PhasePartie.bilan : PhasePartie.envoyee,
            discussion: discussion(ouverte: ouverte, erreur: 'Non parti.'),
          ),
          nuit: nuit,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      semantique.dispose();
    });
  }
}

final _aEcrire = <String, Object?>{
  'type': 'question',
  'index': 0,
  'question': {
    'mode': 'typing',
    'patternId': 'fillBlankTyped',
    'prompt': 'Complétez le verset.',
    'passage': [
      const PassageSegment.text('Dieu créa ').toJson(),
      const PassageSegment.blank(0).toJson(),
    ],
    'trous': 1,
  },
};

const _question = <String, Object?>{
  'type': 'question',
  'index': 0,
  'question': {
    'mode': 'choice',
    'patternId': 'fillBlankChoice',
    'prompt': 'Complétez le verset.',
    'passage': <Object?>[],
    'choix': ['les cieux', 'la mer'],
  },
};
