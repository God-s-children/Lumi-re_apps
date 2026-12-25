// D26 : des versets entiers comme choix, jusqu'à 200 caractères.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

void main() {
  // Les cinq versets les plus longs de l'extrait, le plus long en dernier.
  final longs =
      (markSampleVerses.where((v) => v.id != 'Mark.4.40').toList()
            ..sort((a, b) => b.text.length.compareTo(a.text.length)))
          .take(5)
          .toList()
          .reversed
          .toList();
  final question = questionDu(PatternId.fillBlankChoice).copyWith(
    answerKey: AnswerKey.choice(
      choices: [
        for (final v in longs) Choice(parts: [v.text]),
      ],
      correctIndex: 4,
    ),
  );

  Future<List<UserAnswer>> monter(
    WidgetTester tester, {
    required double echelle,
    ValidationResult? result,
  }) async {
    final validees = <UserAnswer>[];
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeClair,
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
          body: VueQuestion(
            question: question,
            position: 3,
            total: 7,
            verses: versetsMarc,
            bookName: 'Marc',
            onValidate: validees.add,
            result: result,
            onNext: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return validees;
  }

  for (final echelle in [1.0, 2.0]) {
    testWidgets('petit téléphone, texte à ${(echelle * 100).round()} % : le '
        'dernier choix se lit en entier, se touche et se valide', (
      tester,
    ) async {
      expect(longs[4].text.length, greaterThan(190));
      final validees = await monter(tester, echelle: echelle);
      final dernier = find.text(longs[4].text);
      await tester.ensureVisible(dernier);
      await tester.pumpAndSettle();
      expect(
        tester.renderObject<RenderBox>(dernier).size.height,
        greaterThan(60),
        reason: 'le texte passe à la ligne, il n\'est pas coupé',
      );
      await tester.tap(dernier);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Valider'));
      await tester.tap(find.text('Valider'));
      expect(validees, [const UserAnswer.choice(choiceIndex: 4)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('la correction tient aussi à ${(echelle * 100).round()} %', (
      tester,
    ) async {
      await monter(
        tester,
        echelle: echelle,
        result: ValidationResult(
          status: AnswerStatus.incorrect,
          expectedAnswer: longs[4].text,
          correctBlanks: const [false],
          referenceVerseIds: const ['Mark.4.40'],
        ),
      );
      await tester.ensureVisible(find.text('Question suivante'));
      expect(tester.takeException(), isNull);
    });
  }
}
