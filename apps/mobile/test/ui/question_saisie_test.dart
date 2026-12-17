// LUM-097b : un champ par trou, Entrée valide, pas de correction
// automatique du clavier.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

void main() {
  final q = questionDu(PatternId.fillBlankTyped); // « désert »

  testWidgets('un champ, sans correction automatique ni suggestions', (
    tester,
  ) async {
    await afficher(tester, q);
    final champ = tester.widget<TextField>(find.byType(TextField));
    expect(find.byType(TextField), findsOneWidget);
    expect(champ.autocorrect, isFalse);
    expect(champ.enableSuggestions, isFalse);
    expect(find.text('Mot manquant'), findsOneWidget);
  });

  testWidgets('clavier : taper, puis Entrée valide', (tester) async {
    final validees = await afficher(tester, q);
    await tester.enterText(find.byType(TextField), 'desert');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(validees, [
      const UserAnswer.typing(blanks: ['desert']),
    ]);
  });

  testWidgets('toucher : taper, puis Valider', (tester) async {
    final validees = await afficher(tester, q);
    await tester.enterText(find.byType(TextField), 'désert');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    expect(validees, [
      const UserAnswer.typing(blanks: ['désert']),
    ]);
  });

  testWidgets('un champ vide ne valide rien', (tester) async {
    final validees = await afficher(tester, q);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(validees, isEmpty);
  });

  testWidgets('Écrivez Marc 2:1 : le verset se tape, il n’est pas affiché', (
    tester,
  ) async {
    final ecrire = questionDu(PatternId.writeVerse);
    final validees = await afficher(tester, ecrire);
    expect(find.text('Écrivez Marc 2:1.'), findsOneWidget);
    expect(find.text('Texte du verset'), findsOneWidget);
    expect(find.textContaining('____'), findsNothing);
    expect(find.textContaining('Capernaüm'), findsNothing);
    final champ = tester.widget<TextField>(find.byType(TextField));
    expect(champ.maxLines, 6);
    await tester.enterText(
      find.byType(TextField),
      'Quelques jours après, Jésus revint à Capernaüm.',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    expect(validees, hasLength(1));
  });

  testWidgets('le verset est affiché, la référence se tape', (tester) async {
    final citer = questionDu(PatternId.citeReference);
    final validees = await afficher(tester, citer);
    expect(find.text('Quelle est la référence de ce verset ?'), findsOneWidget);
    expect(find.textContaining('annonçait la parole'), findsOneWidget);
    expect(find.text('Référence'), findsOneWidget);
    expect(referenceVisible(tester), isFalse);
    await tester.enterText(find.byType(TextField), 'Marc 2:2');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    expect(validees, [
      const UserAnswer.typing(blanks: ['Marc 2:2']),
    ]);
  });
}
