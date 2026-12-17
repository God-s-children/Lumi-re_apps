// LUM-097a : choix A, B, C, D, au toucher et au clavier.
import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/ui/question/reponse_choix.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

void main() {
  final q = questionDu(PatternId.fillBlankChoice); // « foi », choix C

  testWidgets('progression, trou et choix A à D', (tester) async {
    await afficher(tester, q);
    expect(find.text('3/7'), findsOneWidget);
    expect(find.text('A.'), findsOneWidget);
    expect(find.text('D.'), findsOneWidget);
    expect(find.textContaining('____', findRichText: true), findsOneWidget);
    // La référence reste cachée tant qu'on n'a pas répondu.
    expect(referenceVisible(tester), isFalse);
  });

  testWidgets('toucher : choisir, puis valider', (tester) async {
    final validees = await afficher(tester, q);
    await tester.tap(find.text('Valider'));
    expect(validees, isEmpty); // rien de choisi : bouton inactif
    await tester.tap(find.text('foi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    expect(validees, [const UserAnswer.choice(choiceIndex: 2)]);
  });

  testWidgets('clavier : focus sur le choix C, Entrée, puis Valider', (
    tester,
  ) async {
    final validees = await afficher(tester, q);
    await focusPuisEntree(tester, 'foi'); // choix C
    await focusPuisEntree(tester, 'Valider');
    expect(validees, [const UserAnswer.choice(choiceIndex: 2)]);
  });

  testWidgets('la touche 3 choisit C, Entrée valide', (tester) async {
    final validees = await afficher(tester, q);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(validees, [const UserAnswer.choice(choiceIndex: 2)]);
  });

  testWidgets('après la réponse : retour, référence et bonne réponse', (
    tester,
  ) async {
    await afficher(
      tester,
      q,
      result: const ValidationResult(
        status: AnswerStatus.incorrect,
        expectedAnswer: 'foi',
        correctBlanks: [false],
        referenceVerseIds: ['Mark.4.40'],
      ),
    );
    expect(find.text('Ce n\'est pas la bonne réponse.'), findsOneWidget);
    expect(find.text('Réponse attendue : foi'), findsOneWidget);
    expect(referenceVisible(tester), isTrue);
    expect(find.text('Question suivante'), findsOneWidget);
    expect(find.text('Valider'), findsNothing);
  });

  testWidgets('le bon choix devient vert, le mauvais devient rouge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReponseChoix(
            choices: const [
              Choice(parts: ['force']),
              Choice(parts: ['foi']),
            ],
            selected: 0,
            correctIndex: 1,
            onSelected: null,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    final boutons = tester
        .widgetList<FilledButton>(find.byType(FilledButton))
        .toList();
    Color? fond(FilledButton b) => b.style?.backgroundColor?.resolve({});
    expect(fond(boutons[0]), const Color(0xFFFFDFE0));
    expect(fond(boutons[1]), const Color(0xFFD7FFB8));
  });
}
