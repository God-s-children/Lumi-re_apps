// Audit design, point 2 : après la validation, on voit sa propre réponse et
// la bonne. La bonne est verte avec une coche, la réponse choisie et fausse
// rouge avec une croix, les autres restent lisibles (plus de boutons
// désactivés, grisés par Material).
import 'package:domain/domain.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/question/case_corrigee.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

/// Affiche [question] (avec [result], ou sans) dans le thème clair de
/// l'application. Rappelée avec un résultat, la même vue garde son état :
/// c'est ce qui se passe dans une série.
Future<List<UserAnswer>> monter(
  WidgetTester tester,
  Question question, {
  ValidationResult? result,
  List<UserAnswer>? validees,
}) async {
  final liste = validees ?? <UserAnswer>[];
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: themeClair,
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
          onValidate: liste.add,
          result: result,
          onNext: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return liste;
}

ValidationResult resultat(AnswerStatus status, String attendu) =>
    ValidationResult(
      status: status,
      expectedAnswer: attendu,
      correctBlanks: [status == AnswerStatus.correct],
      referenceVerseIds: const ['Mark.4.40'],
    );

EtatCorrige etatDe(WidgetTester tester, String texte) => tester
    .widget<CaseCorrigee>(
      find.ancestor(of: find.text(texte), matching: find.byType(CaseCorrigee)),
    )
    .etat;

Color? couleurDuTexte(WidgetTester tester, String texte) =>
    tester.renderObject<RenderParagraph>(find.text(texte)).text.style?.color;

void main() {
  group('choix A, B, C, D', () {
    final q = questionDu(PatternId.fillBlankChoice);
    final cle = q.answerKey as ChoiceAnswerKey;
    final libelles = [for (final c in cle.choices) c.label];
    final bonne = libelles[cle.correctIndex];
    final fausse = libelles.firstWhere((l) => l != bonne);

    testWidgets('réponse fausse : la sienne en rouge, la bonne en vert', (
      tester,
    ) async {
      final semantique = tester.ensureSemantics();
      final validees = await monter(tester, q);
      await tester.tap(find.text(fausse));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider'));
      await monter(
        tester,
        q,
        result: resultat(AnswerStatus.incorrect, bonne),
        validees: validees,
      );

      expect(etatDe(tester, fausse), EtatCorrige.fausseChoisie);
      expect(etatDe(tester, bonne), EtatCorrige.bonne);
      for (final l in libelles.where((l) => l != bonne && l != fausse)) {
        expect(etatDe(tester, l), EtatCorrige.autre);
      }
      // La coche et la croix suffisent sans les couleurs.
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      // Plus aucun bouton désactivé (grisé).
      expect(find.byType(OutlinedButton), findsNothing);
      // Un lecteur d'écran entend l'état de chaque réponse.
      final lettreFausse = String.fromCharCode(65 + libelles.indexOf(fausse));
      final lettreBonne = String.fromCharCode(65 + cle.correctIndex);
      expect(
        find.bySemanticsLabel('$lettreFausse. $fausse : votre réponse, fausse'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('$lettreBonne. $bonne : bonne réponse'),
        findsOneWidget,
      );
      semantique.dispose();
    });

    testWidgets('réponse juste : la sienne en vert, aucune croix', (
      tester,
    ) async {
      final validees = await monter(tester, q);
      await tester.tap(find.text(bonne));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valider'));
      await monter(
        tester,
        q,
        result: resultat(AnswerStatus.correct, bonne),
        validees: validees,
      );
      expect(etatDe(tester, bonne), EtatCorrige.bonne);
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets(
      'les textes restent lisibles : couleurs du thème, pas grisées',
      (tester) async {
        final validees = await monter(tester, q);
        await tester.tap(find.text(fausse));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Valider'));
        await monter(
          tester,
          q,
          result: resultat(AnswerStatus.incorrect, bonne),
          validees: validees,
        );
        final couleurs = themeClair.colorScheme;
        expect(couleurDuTexte(tester, bonne), CouleursReponse.clair.texte);
        expect(couleurDuTexte(tester, fausse), couleurs.onErrorContainer);
        final autre = libelles.firstWhere((l) => l != bonne && l != fausse);
        expect(couleurDuTexte(tester, autre), couleurs.onSurface);
      },
    );
  });

  group('vrai ou faux', () {
    final q = questionDu(PatternId.trueFalse);
    final vrai = (q.answerKey as TrueFalseAnswerKey).isTrue;
    final libelleBon = vrai ? 'Vrai' : 'Faux';
    final libelleFaux = vrai ? 'Faux' : 'Vrai';

    testWidgets('réponse fausse : la valeur touchée en rouge, la bonne en '
        'vert', (tester) async {
      final validees = await monter(tester, q);
      await tester.tap(find.text(libelleFaux));
      expect(validees, [UserAnswer.trueFalse(value: !vrai)]);
      await monter(
        tester,
        q,
        result: resultat(AnswerStatus.incorrect, libelleBon),
        validees: validees,
      );
      expect(etatDe(tester, libelleFaux), EtatCorrige.fausseChoisie);
      expect(etatDe(tester, libelleBon), EtatCorrige.bonne);
    });

    testWidgets('réponse juste : la valeur touchée en vert, l\'autre neutre', (
      tester,
    ) async {
      final validees = await monter(tester, q);
      await tester.tap(find.text(libelleBon));
      await monter(
        tester,
        q,
        result: resultat(AnswerStatus.correct, libelleBon),
        validees: validees,
      );
      expect(etatDe(tester, libelleBon), EtatCorrige.bonne);
      expect(etatDe(tester, libelleFaux), EtatCorrige.autre);
    });
  });

  testWidgets('la carte « Juste ! » est verte, pas de la couleur d\'une '
      'réponse sélectionnée', (tester) async {
    final q = questionDu(PatternId.fillBlankChoice);
    final cle = q.answerKey as ChoiceAnswerKey;
    await monter(
      tester,
      q,
      result: resultat(
        AnswerStatus.correct,
        cle.choices[cle.correctIndex].label,
      ),
    );
    final carte = tester.widget<Card>(find.byType(Card));
    expect(carte.color, CouleursReponse.clair.fond);
    expect(carte.color, isNot(themeClair.colorScheme.primaryContainer));
  });
}
