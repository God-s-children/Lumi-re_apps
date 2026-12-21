// LUM-094 : sur un petit écran, le retour et le bouton « Question
// suivante » arrivent sous le bas de l'écran. Après la réponse, l'écran
// défile jusqu'à eux ; à la question suivante, il revient en haut.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

const ValidationResult faux = ValidationResult(
  status: AnswerStatus.incorrect,
  expectedAnswer: 'foi',
  correctBlanks: [false],
  missingWords: ['foi'],
  referenceVerseIds: ['Mark.4.40'],
);

Future<void> afficherPetit(
  WidgetTester tester,
  Question question, {
  ValidationResult? result,
  bool sansAnimation = false,
}) async {
  // Un petit téléphone : 360 × 640 points, le plus petit format courant.
  // (420 points de haut ne suffisent plus depuis que les versets sont
  // plus grands, LUM-106 : aucun téléphone en service n'est si petit.)
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: sansAnimation),
        child: child!,
      ),
      home: Scaffold(
        // La barre de titre écoute le défilement, comme dans l'application.
        appBar: AppBar(title: const Text('Marc')),
        body: VueQuestion(
          question: question,
          position: 3,
          total: 7,
          verses: versetsMarc,
          bookName: 'Marc',
          onValidate: (_) {},
          result: result,
          onNext: () {},
        ),
      ),
    ),
  );
}

double defilement(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;

void main() {
  final question = questionDu(PatternId.fillBlankChoice);

  testWidgets('après la réponse, le bouton « Question suivante » est à '
      'l\'écran sans faire défiler', (tester) async {
    await afficherPetit(tester, question);
    await tester.pumpAndSettle();
    expect(defilement(tester), 0);

    await afficherPetit(tester, question, result: faux);
    await tester.pumpAndSettle();
    expect(defilement(tester), greaterThan(0));
    expect(find.text('Question suivante').hitTestable(), findsOneWidget);
    expect(
      find.text('Ce n\'est pas la bonne réponse.').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('animations réduites : le retour arrive sans glisser', (
    tester,
  ) async {
    await afficherPetit(tester, question, sansAnimation: true);
    await tester.pumpAndSettle();
    await afficherPetit(tester, question, result: faux, sansAnimation: true);
    // Une image suffit : pas d'animation à attendre.
    await tester.pump();
    await tester.pump();
    expect(find.text('Question suivante').hitTestable(), findsOneWidget);
  });

  testWidgets('la question suivante se lit depuis le haut', (tester) async {
    await afficherPetit(tester, question);
    await tester.pumpAndSettle();
    await afficherPetit(tester, question, result: faux);
    await tester.pumpAndSettle();
    expect(defilement(tester), greaterThan(0));

    await afficherPetit(tester, questionDu(PatternId.chapter));
    await tester.pumpAndSettle();
    expect(defilement(tester), 0);
  });

  testWidgets('sur un grand écran, où tout tient, rien ne bouge', (
    tester,
  ) async {
    await afficher(tester, question);
    await afficher(tester, question, result: faux);
    expect(defilement(tester), 0);
  });
}
