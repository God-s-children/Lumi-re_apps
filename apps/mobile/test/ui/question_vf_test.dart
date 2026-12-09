// LUM-097d : vrai ou faux, deux grands boutons, au toucher et au clavier.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'question_support.dart';

void main() {
  final q = questionDu(PatternId.trueFalse);

  testWidgets('le verset est affiché tel quel, avec l\'affirmation', (
    tester,
  ) async {
    await afficher(tester, q);
    expect(find.text(q.prompt), findsOneWidget);
    expect(
      find.textContaining(
        'il y avait aussi d’autres barques',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text('Valider'), findsNothing); // les boutons valident
  });

  testWidgets('toucher : « Faux » valide la réponse', (tester) async {
    final validees = await afficher(tester, q);
    await tester.tap(find.text('Faux'));
    expect(validees, [const UserAnswer.trueFalse(value: false)]);
  });

  testWidgets('clavier : focus sur « Vrai », Entrée', (tester) async {
    final validees = await afficher(tester, q);
    await focusPuisEntree(tester, 'Vrai');
    expect(validees, [const UserAnswer.trueFalse(value: true)]);
  });
}
