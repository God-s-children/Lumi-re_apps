// LUM-104 : répondre au clavier, sans la souris ni la touche Tab. 1 à 5
// (ou A à E) choisit, Entrée valide puis continue, Échap ferme.
import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/bilan/vue_bilan.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';
import 'revision_test.dart' show adresseCourante, ouvrir;

const _juste = ValidationResult(
  status: AnswerStatus.correct,
  expectedAnswer: 'foi',
  referenceVerseIds: ['Mark.4.40'],
);

Future<void> touche(WidgetTester tester, LogicalKeyboardKey t) async {
  await tester.sendKeyEvent(t);
  await tester.pumpAndSettle();
}

void main() {
  final choix = questionDu(PatternId.fillBlankChoice);

  group('choix', () {
    testWidgets('3 puis Entrée : la troisième réponse part', (tester) async {
      final validees = await afficher(tester, choix);
      await touche(tester, LogicalKeyboardKey.digit3);
      expect(validees, isEmpty);
      await touche(tester, LogicalKeyboardKey.enter);
      expect(validees, [const UserAnswer.choice(choiceIndex: 2)]);
    });

    testWidgets('clavier français : la touche 3, qui écrit « " », choisit la '
        'troisième réponse', (tester) async {
      final validees = await afficher(tester, choix);
      await tester.sendKeyEvent(
        LogicalKeyboardKey.quote,
        physicalKey: PhysicalKeyboardKey.digit3,
        character: '"',
      );
      await touche(tester, LogicalKeyboardKey.enter);
      expect(validees, [const UserAnswer.choice(choiceIndex: 2)]);
    });

    testWidgets('pavé numérique et lettres', (tester) async {
      final validees = await afficher(tester, choix);
      await touche(tester, LogicalKeyboardKey.numpad4);
      await touche(tester, LogicalKeyboardKey.keyB);
      await touche(tester, LogicalKeyboardKey.numpadEnter);
      expect(validees, [const UserAnswer.choice(choiceIndex: 1)]);
    });

    testWidgets('sans choix, ou au-delà des réponses : rien', (tester) async {
      final validees = await afficher(tester, choix); // quatre réponses
      await touche(tester, LogicalKeyboardKey.enter);
      await touche(tester, LogicalKeyboardKey.digit5);
      await touche(tester, LogicalKeyboardKey.enter);
      expect(validees, isEmpty);
    });

    testWidgets('Ctrl+3 reste au navigateur', (tester) async {
      final validees = await afficher(tester, choix);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await touche(tester, LogicalKeyboardKey.enter);
      expect(validees, isEmpty);
    });

    testWidgets('arrivé sur A par Tab, 3 puis Entrée valide C', (tester) async {
      final validees = await afficher(tester, choix);
      await touche(tester, LogicalKeyboardKey.tab);
      await touche(tester, LogicalKeyboardKey.digit3);
      await touche(tester, LogicalKeyboardKey.enter);
      expect(validees, [const UserAnswer.choice(choiceIndex: 2)]);
    });

    testWidgets('deux Entrées de suite : une seule réponse', (tester) async {
      final validees = await afficher(tester, choix);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(validees, hasLength(1));
    });

    testWidgets('réponse non enregistrée : l\'erreur se dit, et valider de '
        'nouveau reste possible', (tester) async {
      var essais = 0;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VueQuestion(
              question: choix,
              position: 1,
              total: 7,
              verses: versetsMarc,
              bookName: 'Marc',
              onValidate: (_) async {
                essais++;
                if (essais == 1) throw StateError('journal indisponible');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await touche(tester, LogicalKeyboardKey.digit3);
      final erreurs = <Object>[];
      await runZonedGuarded(() async {
        await touche(tester, LogicalKeyboardKey.enter);
      }, (e, _) => erreurs.add(e));
      expect([...erreurs, ?tester.takeException()], [isStateError]);
      expect(essais, 1);
      await touche(tester, LogicalKeyboardKey.enter);
      expect(essais, 2);
    });

    testWidgets('après la réponse, les chiffres ne changent plus rien', (
      tester,
    ) async {
      final validees = await afficher(tester, choix, result: _juste);
      await touche(tester, LogicalKeyboardKey.digit1);
      expect(validees, isEmpty);
    });
  });

  testWidgets('vrai ou faux : 1 pour Vrai, 2 pour Faux', (tester) async {
    final q = questionDu(PatternId.trueFalse);
    var validees = await afficher(tester, q);
    await touche(tester, LogicalKeyboardKey.digit2);
    expect(validees, [const UserAnswer.trueFalse(value: false)]);
    await tester.pumpWidget(const SizedBox());
    validees = await afficher(tester, q);
    await touche(tester, LogicalKeyboardKey.digit1);
    // Un second chiffre avant le verdict ne compte pas.
    await touche(tester, LogicalKeyboardKey.digit2);
    expect(validees, [const UserAnswer.trueFalse(value: true)]);
  });

  testWidgets('ordre : Entrée ne valide qu\'un ordre modifié', (tester) async {
    final q = questionDu(PatternId.order);
    final validees = await afficher(tester, q);
    await touche(tester, LogicalKeyboardKey.enter);
    expect(validees, isEmpty);
    await tester.tap(find.byIcon(Icons.arrow_downward).first);
    await tester.pumpAndSettle();
    await touche(tester, LogicalKeyboardKey.enter);
    expect(validees, hasLength(1));
  });

  testWidgets('saisie : un chiffre s\'écrit, il ne choisit rien', (
    tester,
  ) async {
    await afficher(tester, questionDu(PatternId.fillBlankTyped));
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.digit1), isFalse);
  });

  group('dans une série', () {
    testWidgets('au clavier seul, de la première question au bilan', (
      tester,
    ) async {
      await ouvrir(tester, '/livre/Mark/revision', manques: 5);
      for (var n = 1; n <= 5; n++) {
        expect(find.text('$n/5'), findsOneWidget);
        final vue = tester.widget<VueQuestion>(find.byType(VueQuestion));
        switch (vue.question.answerKey) {
          case ChoiceAnswerKey():
            await touche(tester, LogicalKeyboardKey.digit1);
            await touche(tester, LogicalKeyboardKey.enter);
          case TrueFalseAnswerKey():
            await touche(tester, LogicalKeyboardKey.digit1);
          case TypingAnswerKey():
            // Le champ a déjà le focus.
            tester.testTextInput.enterText('mot');
            await tester.testTextInput.receiveAction(TextInputAction.done);
            await tester.pumpAndSettle();
          case OrderingAnswerKey():
            await tester.tap(find.byIcon(Icons.arrow_downward).first);
            await tester.pumpAndSettle();
            await touche(tester, LogicalKeyboardKey.enter);
          case MatchingAnswerKey():
            await touche(tester, LogicalKeyboardKey.enter);
        }
        expect(
          find.text(n == 5 ? 'Voir le bilan' : 'Question suivante'),
          findsOneWidget,
          reason: 'question $n : ${vue.question.patternId}',
        );
        await touche(tester, LogicalKeyboardKey.enter);
      }
      expect(find.byType(VueBilan), findsOneWidget);
    });

    testWidgets('deux appuis sur « Question suivante » : on n\'avance que '
        'd\'une question', (tester) async {
      await ouvrir(tester, '/livre/Mark/revision', manques: 5);
      await touche(tester, LogicalKeyboardKey.digit1);
      await touche(tester, LogicalKeyboardKey.enter);
      tester.widget<VueQuestion>(find.byType(VueQuestion))
        ..onNext!()
        ..onNext!();
      await tester.pumpAndSettle();
      expect(find.text('2/5'), findsOneWidget);
    });

    testWidgets('Échap demande avant d\'abandonner, Échap encore continue la '
        'série', (tester) async {
      final routeur = await ouvrir(tester, '/livre/Mark/revision', manques: 5);
      await touche(tester, LogicalKeyboardKey.escape);
      expect(find.byType(AlertDialog), findsOneWidget);
      // Dialogue ouvert : la question dessous ne reçoit rien.
      await touche(tester, LogicalKeyboardKey.digit1);
      await touche(tester, LogicalKeyboardKey.escape);
      expect(find.byType(AlertDialog), findsNothing);
      expect(adresseCourante(routeur), '/livre/Mark/revision');
      final valider = find.widgetWithText(FilledButton, 'Valider');
      expect(tester.widget<FilledButton>(valider).onPressed, isNull);
    });

    testWidgets('pas de série à jouer : Échap revient au livre', (
      tester,
    ) async {
      final routeur = await ouvrir(tester, '/livre/Mark/revision', manques: 4);
      await touche(tester, LogicalKeyboardKey.escape);
      expect(adresseCourante(routeur), '/livre/Mark');
    });
  });
}
