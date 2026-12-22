// LUM-101 : ce que dit un lecteur d'écran sur une question, et une réponse
// donnée au clavier seul (Tab, Entrée, Échap).
import 'dart:ui' show Tristate;

import 'package:domain/domain.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

void main() {
  testWidgets('la position et le trou se disent en mots', (tester) async {
    final semantique = tester.ensureSemantics();
    await afficher(tester, questionDu(PatternId.fillBlankChoice));
    final position = tester.getSemantics(
      find.bySemanticsLabel('Question 3 sur 7'),
    );
    // Annoncée quand la question change.
    expect(position.flagsCollection.isLiveRegion, isTrue);
    expect(find.bySemanticsLabel(RegExp(r'\(Mot manquant\)')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('____')), findsNothing);
    semantique.dispose();
  });

  testWidgets('la réponse choisie s\'annonce sur son bouton', (tester) async {
    final semantique = tester.ensureSemantics();
    await afficher(tester, questionDu(PatternId.fillBlankChoice));

    /// Le nœud annoncé : le bouton, fusionné avec son état.
    SemanticsData bouton(String lettre) {
      final n = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^$lettre\\.')),
      );
      return (n.isMergedIntoParent ? n.parent! : n).getSemanticsData();
    }

    expect(bouton('B').flagsCollection.isSelected, Tristate.isFalse);
    await tester.tap(find.text('B.'));
    await tester.pumpAndSettle();
    expect(bouton('B').flagsCollection.isButton, isTrue);
    expect(bouton('B').flagsCollection.isSelected, Tristate.isTrue);
    expect(bouton('A').flagsCollection.isSelected, Tristate.isFalse);
    semantique.dispose();
  });

  testWidgets('remettre dans l\'ordre : chaque flèche nomme son élément, et '
      'la nouvelle place s\'annonce', (tester) async {
    final semantique = tester.ensureSemantics();
    final q = questionDu(PatternId.order);
    final items = (q.answerKey as OrderingAnswerKey).items;
    final n = items.length;
    await afficher(tester, q);
    final place1 = find.bySemanticsLabel('Place 1 sur $n : ${items[0]}');
    expect(place1, findsOneWidget);
    expect(tester.getSemantics(place1).flagsCollection.isLiveRegion, isFalse);
    await tester.tap(find.bySemanticsLabel('Descendre : ${items[0]}'));
    await tester.pumpAndSettle();
    final place2 = find.bySemanticsLabel('Place 2 sur $n : ${items[0]}');
    expect(tester.getSemantics(place2).flagsCollection.isLiveRegion, isTrue);
    semantique.dispose();
  });

  /// Appuie sur Tab jusqu'à ce que le bouton qui contient [texte] ait le
  /// focus.
  Future<void> tabJusqua(WidgetTester tester, String texte) async {
    for (var i = 0; i < 20; i++) {
      final contexte = FocusManager.instance.primaryFocus?.context;
      final bouton = contexte
          ?.findAncestorStateOfType<State<ButtonStyleButton>>()
          ?.widget;
      if (bouton != null &&
          find
              .descendant(of: find.byWidget(bouton), matching: find.text(texte))
              .evaluate()
              .isNotEmpty) {
        return;
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    fail('« $texte » ne se trouve pas avec Tab');
  }

  testWidgets('au clavier seul : Tab, Entrée, puis Valider', (tester) async {
    final validees = await afficher(
      tester,
      questionDu(PatternId.fillBlankChoice),
    );
    await tabJusqua(tester, 'C.');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tabJusqua(tester, 'Valider');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(validees, [const UserAnswer.choice(choiceIndex: 2)]);
  });

  testWidgets('Échap ferme une boîte de dialogue', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const AlertDialog(title: Text('Question')),
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    expect(find.text('Question'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Question'), findsNothing);
  });
}
