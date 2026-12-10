// LUM-094 : deux questions à saisie de suite. Le champ de la seconde est
// un champ neuf : il est vide, reçoit la frappe et peut être validé.
//
// Le défaut d'origine (frappe perdue sur le second champ) ne se voit que
// sur un appareil : il est couvert par
// integration_test/j1_tranche_verticale_test.dart. Ce test garde le
// comportement attendu.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

const ValidationResult juste = ValidationResult(
  status: AnswerStatus.correct,
  expectedAnswer: 'désert',
  correctBlanks: [true],
  referenceVerseIds: ['Mark.1.3'],
);

void main() {
  testWidgets('la seconde question reçoit la frappe et peut être validée', (
    tester,
  ) async {
    final premiere = questionDu(PatternId.fillBlankTyped);
    final seconde = premiere.copyWith(fingerprint: 'une-autre-question');

    await afficher(tester, premiere);
    await tester.enterText(find.byType(TextField), 'désert');
    await tester.pump();
    // La réponse est jugée : le champ n'est plus modifiable.
    await afficher(tester, premiere, result: juste);

    final validees = await afficher(tester, seconde);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await tester.enterText(find.byType(TextField), 'mer');
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'mer',
    );
    await tester.tap(find.text('Valider'));
    expect(validees, [
      const UserAnswer.typing(blanks: ['mer']),
    ]);
  });
}
