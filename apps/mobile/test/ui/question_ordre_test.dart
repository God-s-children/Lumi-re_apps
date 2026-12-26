// LUM-097c : remise en ordre avec les boutons ↑ et ↓ (accessibilité) et par
// glisser-déposer.
import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

void main() {
  final q = questionDu(PatternId.order);
  final cle = q.answerKey as OrderingAnswerKey;

  Finder fleche(IconData icone) => find.widgetWithIcon(IconButton, icone);

  /// Les libellés dans l'ordre affiché à l'écran.
  List<String> affiches(WidgetTester tester) {
    final titres = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((t) => ((t.title! as Semantics).child! as Text).data!)
        .toList();
    return titres;
  }

  testWidgets('boutons ↑ et ↓ : remettre dans l\'ordre, puis valider', (
    tester,
  ) async {
    final validees = await afficher(tester, q);
    expect(affiches(tester), cle.items);
    // Tri par sélection avec les seuls boutons « Monter ».
    for (var cible = 0; cible < cle.correctOrder.length; cible++) {
      final libelle = cle.items[cle.correctOrder[cible]];
      var position = affiches(tester).indexOf(libelle);
      while (position > cible) {
        await tester.tap(fleche(Icons.arrow_upward).at(position));
        await tester.pumpAndSettle();
        position--;
      }
    }
    expect(affiches(tester), [for (final i in cle.correctOrder) cle.items[i]]);
    await tester.tap(find.text('Valider'));
    expect(validees, [UserAnswer.ordering(order: cle.correctOrder)]);
  });

  testWidgets('les versets en contexte ne sont pas montrés : ils donneraient '
      'l’ordre (D26)', (tester) async {
    await afficher(
      tester,
      q.copyWith(
        supportVerseIds: ['Mark.4.35', 'Mark.4.37', 'Mark.4.39'],
        contextVerseIds: ['Mark.4.41'],
      ),
    );
    expect(affiches(tester), cle.items);
    expect(find.text(versetsMarc['Mark.4.41']!.text), findsNothing);
  });

  testWidgets('les boutons des extrémités sont inactifs', (tester) async {
    await afficher(tester, q);
    IconButton bouton(Finder f) => tester.widget<IconButton>(f);
    expect(bouton(fleche(Icons.arrow_upward).first).onPressed, isNull);
    expect(bouton(fleche(Icons.arrow_downward).last).onPressed, isNull);
  });

  testWidgets('clavier : Entrée sur « Descendre » du premier élément', (
    tester,
  ) async {
    await afficher(tester, q);
    final avant = affiches(tester);
    // Le focus sur le bouton qui contient la flèche (l'icône est à l'intérieur).
    Focus.of(tester.element(find.byIcon(Icons.arrow_downward).first))
        .requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(affiches(tester), [avant[1], avant[0], ...avant.skip(2)]);
  });

  testWidgets('glisser-déposer disponible', (tester) async {
    await afficher(tester, q);
    final liste = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    expect(liste.buildDefaultDragHandles, isTrue);
  });
}
