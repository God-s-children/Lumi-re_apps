import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/partie/discussion.dart';
import 'package:lumiere/ui/partie/temps_restant.dart';
import 'package:lumiere/ui/screens/ecran_partie.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final question = Question(
    fingerprint: 'partie-0',
    patternId: PatternId.fillBlankChoice,
    gridRow: 1,
    prompt: 'Complétez le verset.',
    passage: const [
      PassageSegment.text('Au commencement Dieu créa '),
      PassageSegment.blank(0),
    ],
    passageVerseId: 'Gen.1.1',
    supportVerseIds: const [],
    answerKey: const AnswerKey.choice(
      choices: [
        Choice(parts: ['les cieux']),
        Choice(parts: ['la mer']),
      ],
      correctIndex: 0,
    ),
    seed: 0,
    generatorVersion: '1',
    corpusVersion: '1',
  );

  const verset = Verse(
    id: 'Gen.1.1',
    bookId: 'Gen',
    chapter: 1,
    number: 1,
    text: 'Au commencement Dieu créa les cieux et la terre.',
    normalizedText: 'au commencement dieu crea les cieux et la terre',
  );

  Future<void> monter(
    WidgetTester tester,
    Widget ecran, {
    Size taille = const Size(540, 1200),
  }) async {
    tester.view.physicalSize = taille * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ecran,
      ),
    );
    await tester.pump();
  }

  testWidgets('Valider envoie la réponse et reste gris sans choix', (
    tester,
  ) async {
    UserAnswer? envoyee;
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.question,
        nomLivre: 'Genèse',
        question: question,
        versets: const {'Gen.1.1': verset},
        onValider: (reponse) async => envoyee = reponse,
        onQuitter: () {},
        onLivres: () {},
      ),
    );
    final bouton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Valider'),
    );
    expect(bouton.onPressed, isNull);
    await tester.tap(find.text('la mer'));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pump();
    expect(envoyee, isA<ChoiceUserAnswer>());
    expect((envoyee! as ChoiceUserAnswer).choiceIndex, 1);
  });

  testWidgets('une association se joue avec les paires, pas Vrai ou Faux', (
    tester,
  ) async {
    UserAnswer? envoyee;
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.question,
        nomLivre: 'Marc',
        question: const Question(
          fingerprint: 'partie-4',
          patternId: PatternId.bankMatch,
          gridRow: 8,
          prompt: 'Associez chaque geste de Jésus dans le temple.',
          passage: [],
          supportVerseIds: [],
          answerKey: AnswerKey.matching(
            left: ['Vendeurs et acheteurs', 'Tables des changeurs'],
            right: ['Il les renverse', 'Il les chasse'],
            correctRightIndices: [1, 0],
          ),
          seed: 0,
          generatorVersion: 'bank-1',
          corpusVersion: '1',
        ),
        onValider: (reponse) async => envoyee = reponse,
        onQuitter: () {},
        onLivres: () {},
      ),
    );
    expect(find.text('Vrai'), findsNothing);
    expect(find.text('Faux'), findsNothing);
    expect(find.text('Vendeurs et acheteurs'), findsOneWidget);
    expect(find.text('Valider'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Il les chasse').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Il les renverse').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pump();
    expect(envoyee, isA<MatchingUserAnswer>());
    expect((envoyee! as MatchingUserAnswer).rightIndices, [1, 0]);
  });

  testWidgets('petit téléphone, texte à 200 %, discussion ouverte : le temps '
      'restant tient et le lecteur d\'écran le dit en entier (LUM-169)', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final saisie = TextEditingController();
    addTearDown(saisie.dispose);
    for (final phase in [PhasePartie.question, PhasePartie.envoyee]) {
      await monter(
        tester,
        EcranPartie(
          phase: phase,
          nomLivre: 'Genèse',
          question: question,
          versets: const {'Gen.1.1': verset},
          temps: const TempsRestant(duree: Duration(seconds: 20)),
          discussion: Discussion(
            messages: const [],
            moi: 'anne',
            saisie: saisie,
            onEnvoyer: () {},
            ouverte: false,
            envoi: false,
          ),
          onQuitter: () {},
          onLivres: () {},
        ),
        taille: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Il reste 20 s'), findsOneWidget);
      expect(find.bySemanticsLabel('Il reste 20 secondes'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('après l\'envoi, la bonne réponse n\'apparaît pas', (
    tester,
  ) async {
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.envoyee,
        nomLivre: 'Genèse',
        scores: const [
          {'nom': 'Anne', 'score': 0},
          {'nom': 'Paul', 'score': 1},
        ],
        onQuitter: () {},
        onLivres: () {},
      ),
    );
    expect(find.text('Réponse envoyée'), findsOneWidget);
    expect(find.text('Paul : 1'), findsOneWidget);
    expect(find.text('Juste !'), findsNothing);
    expect(find.textContaining('Réponse attendue'), findsNothing);
    expect(find.text('les cieux'), findsNothing);
  });

  testWidgets('bandeau vert pour une réponse juste', (tester) async {
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.cloture,
        nomLivre: 'Genèse',
        juste: true,
        reponseAttendue: 'les cieux',
        versetsCorrection: const {'Gen.1.1': verset},
        references: const ['Gen.1.1'],
        resultats: const [
          {'nom': 'Anne', 'juste': true, 'score': 1},
          {'nom': 'Paul', 'juste': false, 'score': 0},
        ],
        onQuitter: () {},
        onLivres: () {},
      ),
    );
    expect(find.text('Juste !'), findsOneWidget);
    expect(find.textContaining('les cieux'), findsWidgets);
    expect(find.textContaining('Genèse 1:1'), findsOneWidget);
    expect(find.textContaining('Paul : raté'), findsOneWidget);
  });

  testWidgets('bandeau rouge pour une réponse fausse', (tester) async {
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.cloture,
        nomLivre: 'Genèse',
        juste: false,
        reponseAttendue: 'les cieux',
        versetsCorrection: const {'Gen.1.1': verset},
        references: const ['Gen.1.1'],
        resultats: const [
          {'nom': 'Anne', 'juste': false, 'score': 0},
        ],
        onQuitter: () {},
        onLivres: () {},
      ),
    );
    expect(find.text('Ce n\'est pas la bonne réponse.'), findsOneWidget);
    expect(find.textContaining('Réponse attendue : les cieux'), findsOneWidget);
  });

  testWidgets(
    'sur un téléphone, une longue correction laisse voir les scores',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      // Une question à remettre dans l'ordre : quatre versets à relire.
      final versets = {
        for (var n = 1; n <= 4; n++)
          'Gen.1.$n': verset.copyWith(
            id: 'Gen.1.$n',
            number: n,
            text: List.filled(8, verset.text).join(' '),
          ),
      };
      await monter(
        tester,
        EcranPartie(
          phase: PhasePartie.cloture,
          nomLivre: 'Genèse',
          juste: false,
          reponseAttendue: 'le commencement → la lumière → le ciel → la terre',
          versetsCorrection: versets,
          references: versets.keys.toList(),
          resultats: const [
            {'nom': 'Anne', 'juste': false, 'score': 0},
            {'nom': 'Ben', 'juste': true, 'score': 1},
            {'nom': 'Carl', 'juste': true, 'score': 1},
            {'nom': 'Dora', 'juste': false, 'score': 0},
          ],
          discussion: const SizedBox(height: 300),
          onQuitter: () {},
          onLivres: () {},
        ),
      );
      for (final visible in [
        find.textContaining('Anne : 0'),
        find.textContaining('Dora : 0'),
        find.text('Ce n\'est pas la bonne réponse.'),
      ]) {
        expect(visible.hitTestable(), findsOneWidget);
      }
    },
  );

  testWidgets('le classement nomme le gagnant', (tester) async {
    var livres = 0;
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.bilan,
        nomLivre: 'Genèse',
        bilan: const {
          'phrase': 'Gagnant : Anne',
          'lignes': [
            {'rang': 1, 'nom': 'Anne', 'score': 8},
            {'rang': 2, 'nom': 'Paul', 'score': 5},
          ],
        },
        onQuitter: () {},
        onLivres: () => livres++,
      ),
    );
    expect(find.text('Gagnant : Anne'), findsOneWidget);
    expect(find.text('1. Anne — 8 / 10'), findsOneWidget);
    expect(find.text('2. Paul — 5 / 10'), findsOneWidget);
    await tester.tap(find.text('Retour aux livres'));
    expect(livres, 1);
  });

  testWidgets('une égalité est annoncée', (tester) async {
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.bilan,
        nomLivre: 'Genèse',
        bilan: const {
          'phrase': 'Égalité : Anne, Paul',
          'lignes': [
            {'rang': 1, 'nom': 'Anne', 'score': 7},
            {'rang': 1, 'nom': 'Paul', 'score': 7},
          ],
        },
        onQuitter: () {},
        onLivres: () {},
      ),
    );
    expect(find.text('Égalité : Anne, Paul'), findsOneWidget);
  });

  testWidgets('le départ des autres propose de quitter', (tester) async {
    var quitte = 0;
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.seul,
        nomLivre: 'Genèse',
        onQuitter: () => quitte++,
        onLivres: () {},
      ),
    );
    expect(find.text('Vous êtes seul. La partie s\'arrête.'), findsOneWidget);
    await tester.tap(find.text('Quitter'));
    expect(quitte, 1);
  });
}
