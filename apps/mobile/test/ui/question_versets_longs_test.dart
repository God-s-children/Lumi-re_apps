// D26 (#229) : « la suite du verset » et « le verset suivant » à l'écran.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'question_support.dart';

void main() {
  for (final patron in [PatternId.verseEnding, PatternId.nextVerse]) {
    testWidgets('${patron.name} : passage, choix entiers, réponse validée', (
      tester,
    ) async {
      final q = questionDu(patron);
      final cle = q.answerKey as ChoiceAnswerKey;
      final validees = await afficher(tester, q);

      expect(find.text(q.prompt), findsOneWidget);
      expect(
        find.textContaining(
          (q.passage.single as TextSegment).text.trim(),
          findRichText: true,
        ),
        findsOneWidget,
      );
      for (final choix in cle.choices) {
        expect(
          find.textContaining(choix.label, findRichText: true),
          findsOneWidget,
        );
      }

      await tester.tap(
        find.textContaining(
          cle.choices[cle.correctIndex].label,
          findRichText: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider'));
      expect(validees, [UserAnswer.choice(choiceIndex: cle.correctIndex)]);
    });
  }
}
