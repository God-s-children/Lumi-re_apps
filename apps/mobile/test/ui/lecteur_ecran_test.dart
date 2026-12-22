// LUM-101 : ce que dit un lecteur d'écran sur une question, et une réponse
// donnée au clavier seul (Tab, Entrée, Échap).
import 'dart:ui' show Tristate;

import 'package:domain/domain.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/livre/etat_livre.dart';
import 'package:lumiere/ui/livre/vue_livre.dart';
import 'package:lumiere/ui/question/reponse_ordre.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

void main() {
  testWidgets('la position et le trou se disent en mots', (tester) async {
    final semantique = tester.ensureSemantics();
    await afficher(tester, questionDu(PatternId.fillBlankChoice));
    final position = tester.getSemantics(
      find.bySemanticsLabel('Question 3 sur 7'),
    );
    // Sur Android, le curseur y est placé : l'annoncer en plus la ferait
    // lire deux fois. Seul le Web l'annonce.
    expect(position.flagsCollection.isLiveRegion, isFalse);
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

  testWidgets('question d\'ordre suivante : rien n\'y est annoncé comme '
      'déplacé', (tester) async {
    final semantique = tester.ensureSemantics();
    Future<void> montrer(List<String> items) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReponseOrdre(
            items: items,
            order: const [0, 1, 2],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    bool annonce(String lu) => tester
        .getSemantics(find.bySemanticsLabel(lu))
        .flagsCollection
        .isLiveRegion;

    await montrer(['a', 'b', 'c']);
    await tester.tap(find.bySemanticsLabel('Descendre : a'));
    await tester.pumpAndSettle();
    expect(annonce('Place 1 sur 3 : a'), isTrue);
    // La même liste, redessinée : l'annonce reste.
    await montrer(['a', 'b', 'c']);
    expect(annonce('Place 1 sur 3 : a'), isTrue);
    await montrer(['d', 'e', 'f']);
    expect(annonce('Place 1 sur 3 : d'), isFalse);
    semantique.dispose();
  });

  /// Les textes, dans l'ordre où le lecteur d'écran les parcourt.
  List<String> lus(WidgetTester tester) => [
    for (final n in tester.semantics.simulatedAccessibilityTraversal()) n.label,
  ];

  testWidgets('la correction se lit dans l\'ordre : le verdict, puis la '
      'réponse attendue', (tester) async {
    final semantique = tester.ensureSemantics();
    final q = questionDu(PatternId.fillBlankChoice);
    await afficher(
      tester,
      q,
      result: ValidationResult(
        status: AnswerStatus.incorrect,
        expectedAnswer: 'foi',
        referenceVerseIds: q.supportVerseIds,
      ),
    );
    final ordre = lus(tester);
    final verdict = ordre.indexOf('Ce n\'est pas la bonne réponse.');
    expect(verdict, isNonNegative);
    expect(ordre[verdict + 1], 'Réponse attendue : foi');
    expect(ordre.last, 'Question suivante');
    semantique.dispose();
  });

  testWidgets('un niveau se lit dans l\'ordre : son nom, puis comment '
      'l\'ouvrir', (tester) async {
    final semantique = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: VueLivre(
            etat: const EtatLivre(
              idLivre: 'Mark',
              versetsVus: 0,
              versetsEligibles: 650,
              pourcentage: 0,
              versetsDus: 0,
              revisionProposee: false,
              niveaux: [
                EtatNiveau(
                  niveau: 2,
                  etat: LevelState.locked,
                  seriesValidees: 0,
                ),
              ],
            ),
            onSerie: (_) {},
            onRevision: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final ordre = lus(tester);
    final nom = ordre.indexWhere((t) => t.startsWith('Niveau 2'));
    expect(nom, isNonNegative);
    expect(ordre[nom + 1], startsWith('Validez 2 séries'));
    semantique.dispose();
  });

  testWidgets('le curseur du lecteur d\'écran va au verdict, puis à la '
      'question suivante', (tester) async {
    final semantique = tester.ensureSemantics();
    final messages = tester.binding.defaultBinaryMessenger;
    final cibles = <int>[];
    messages.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        if (message case {'type': 'focus', 'nodeId': final int id}) {
          cibles.add(id);
        }
        return null;
      },
    );
    addTearDown(
      () => messages.setMockDecodedMessageHandler<Object?>(
        SystemChannels.accessibility,
        null,
      ),
    );
    int noeud(String lu) => tester.getSemantics(find.bySemanticsLabel(lu)).id;

    final q = questionDu(PatternId.fillBlankChoice);
    await afficher(tester, q);
    expect(cibles, isEmpty);
    await afficher(
      tester,
      q,
      result: ValidationResult(
        status: AnswerStatus.correct,
        expectedAnswer: 'foi',
        referenceVerseIds: q.supportVerseIds,
      ),
    );
    expect(cibles, [noeud('Juste !')]);
    await afficher(tester, questionDu(PatternId.chapter));
    expect(cibles.last, noeud('Question 3 sur 7'));
    expect(cibles, hasLength(2));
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
