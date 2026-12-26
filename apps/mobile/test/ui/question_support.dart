// Outils communs aux tests de l'écran question (LUM-097).
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:material_ui/material_ui.dart';

/// La question du faux générateur pour [pattern] (texte exact de Marc).
Question questionDu(PatternId pattern) => [
  ...FakeSeriesGenerator.sampleQuestions(),
  ...FakeSeriesGenerator.longChoiceQuestions(),
].singleWhere((q) => q.patternId == pattern);

/// Les versets de l'extrait de Marc, par identifiant.
final Map<String, Verse> versetsMarc = {
  for (final v in markSampleVerses) v.id: v,
};

/// Affiche [question] ; rend la liste des réponses validées.
Future<List<UserAnswer>> afficher(
  WidgetTester tester,
  Question question, {
  ValidationResult? result,
  String? encouragement,
}) async {
  final validees = <UserAnswer>[];
  // Un écran de téléphone en hauteur : toute la question est visible.
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: VueQuestion(
          question: question,
          position: 3,
          total: 7,
          verses: versetsMarc,
          bookName: 'Marc',
          onValidate: validees.add,
          result: result,
          encouragement: encouragement,
          onNext: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return validees;
}

/// Donne le focus au bouton qui contient [texte], puis appuie sur Entrée.
Future<void> focusPuisEntree(WidgetTester tester, String texte) async {
  Focus.of(tester.element(find.text(texte))).requestFocus();
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

/// Vrai si une référence de verset (« Marc 4:40 ») est affichée.
bool referenceVisible(WidgetTester tester) => find
    .textContaining(RegExp(r'Marc \d+:\d+'), findRichText: true)
    .evaluate()
    .isNotEmpty;
