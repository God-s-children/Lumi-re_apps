// LUM-063 : trous multiples, garde-fous et retour à l'utilisateur.
@TestOn('vm')
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

import '../support/lexicon_loader.dart';

void main() {
  late LexicalAnswerValidator validateur;
  setUpAll(
    () => validateur = LexicalAnswerValidator(
      ProperNameLexicon(loadProperNames()),
    ),
  );

  /// Une question à trous tapés.
  Question question(List<List<String>> trous, {Severity s = Severity.normal}) {
    final passage = <PassageSegment>[
      for (var i = 0; i < trous.length; i++) ...[
        PassageSegment.text(i == 0 ? 'Début ' : ' puis '),
        PassageSegment.blank(i),
      ],
      const PassageSegment.text('.'),
    ];
    final key = AnswerKey.typing(
      blanks: [for (final t in trous) Blank(acceptedForms: t)],
      severity: s,
    );
    return Question(
      fingerprint: 'f',
      patternId: PatternId.fillBlankTyped,
      gridRow: 6,
      prompt: 'Complétez le verset.',
      passage: passage,
      passageVerseId: 'Mark.1.1',
      supportVerseIds: const ['Mark.1.1'],
      answerKey: key,
      seed: 1,
      generatorVersion: 'test',
      corpusVersion: 'test',
    );
  }

  ValidationResult tape(Question q, List<String> saisies) =>
      validateur.validate(q, UserAnswer.typing(blanks: saisies));

  group('trous multiples (VAL-05, D24)', () {
    test('2 trous dont 1 juste : faux, avec le trou juste signalé', () {
      final r = tape(
        question([
          ['vent'],
          ['mer'],
        ]),
        ['vent', 'terre'],
      );
      expect(r.status, AnswerStatus.incorrect);
      expect(r.correctBlanks, [true, false]);
      expect(r.missingWords, ['mer']);
      expect(r.extraWords, ['terre']);
      expect(r.expectedAnswer, 'vent … mer');
    });

    test('tous les trous justes : juste', () {
      final r = tape(
        question([
          ['vent'],
          ['mer'],
        ]),
        ['Vent', 'MER'],
      );
      expect(r.status, AnswerStatus.correct);
      expect(r.correctBlanks, [true, true]);
      expect(r.missingWords, isEmpty);
    });

    test('un trou laissé vide est faux', () {
      final r = tape(
        question([
          ['vent'],
          ['mer'],
        ]),
        ['vent'],
      );
      expect(r.correctBlanks, [true, false]);
    });
  });

  group('ordre des mots dans un trou', () {
    final trou = [
      ['grand calme'],
    ];
    test('inversé : accepté en souple', () {
      expect(
        tape(question(trou, s: Severity.lenient), ['calme grand']).status,
        AnswerStatus.correct,
      );
    });
    test('inversé : refusé en normale et en stricte', () {
      for (final s in [Severity.normal, Severity.strict]) {
        expect(
          tape(question(trou, s: s), ['calme grand']).status,
          AnswerStatus.incorrect,
          reason: s.name,
        );
      }
      expect(
        tape(question(trou, s: Severity.strict), ['grand calme']).status,
        AnswerStatus.correct,
      );
    });
  });

  group('garde-fous (VAL-06), à toutes les sévérités', () {
    test('« il mourut » contre « il ne mourut point » : refus', () {
      for (final s in Severity.values) {
        final r = tape(
          question([
            ['il ne mourut point'],
          ], s: s),
          ['il mourut'],
        );
        expect(r.status, AnswerStatus.incorrect, reason: s.name);
        expect(r.missingWords, containsAll(['ne', 'point']));
      }
    });

    test('négation ajoutée : refus', () {
      for (final s in Severity.values) {
        final r = tape(
          question([
            ['il mourut'],
          ], s: s),
          ['il ne mourut pas'],
        );
        expect(r.status, AnswerStatus.incorrect, reason: s.name);
        expect(r.extraWords, containsAll(['ne', 'pas']));
      }
    });

    test('un nom propre en trop : refus', () {
      for (final s in Severity.values) {
        final r = tape(
          question([
            ['Jésus'],
          ], s: s),
          ['Jésus et Pierre'],
        );
        expect(r.status, AnswerStatus.incorrect, reason: s.name);
        expect(r.extraWords, ['Pierre']);
      }
    });

    test('un autre personnage : refus, même à une faute près', () {
      final r = tape(
        question([
          ['Abraham'],
        ], s: Severity.lenient),
        ['Abram'],
      );
      expect(r.status, AnswerStatus.incorrect);
    });

    test('« Saul » refusé quand « Saül » est attendu, et inversement', () {
      for (final s in Severity.values) {
        expect(
          tape(
            question([
              ['Saül'],
            ], s: s),
            ['Saul'],
          ).status,
          AnswerStatus.incorrect,
          reason: s.name,
        );
        expect(
          tape(
            question([
              ['Saul'],
            ], s: s),
            ['Saül'],
          ).status,
          AnswerStatus.incorrect,
          reason: s.name,
        );
        expect(
          tape(
            question([
              ['Saül'],
            ], s: s),
            ['Saül'],
          ).status,
          AnswerStatus.correct,
          reason: s.name,
        );
        expect(
          tape(
            question([
              ['Jérusalem'],
            ], s: s),
            ['Jerusalem'],
          ).status,
          AnswerStatus.correct,
          reason: s.name,
        );
      }
    });
  });

  group('fautes de frappe et formes', () {
    test('une faute tolérée sur un mot de 5 à 8 lettres', () {
      expect(
        tape(
          question([
            ['calme'],
          ]),
          ['clame'],
        ).status,
        AnswerStatus.correct,
      );
      expect(
        tape(
          question([
            ['calme'],
          ], s: Severity.strict),
          ['clame'],
        ).status,
        AnswerStatus.incorrect,
      );
    });

    test('accents, majuscules, apostrophes et mots vides ignorés', () {
      expect(
        tape(
          question([
            ['l’Éternel'],
          ]),
          ["L'eternel"],
        ).status,
        AnswerStatus.correct,
      );
      expect(
        tape(
          question([
            ['l’Éternel'],
          ]),
          ['Éternel'],
        ).status,
        AnswerStatus.correct,
      );
    });

    test('une variante acceptée par la question est juste', () {
      expect(
        tape(
          question([
            ['Ésaïe', 'Isaïe'],
          ]),
          ['Isaie'],
        ).status,
        AnswerStatus.correct,
      );
    });

    test('la saisie d\'origine n\'est pas modifiée dans le retour', () {
      final r = tape(
        question([
          ['désert'],
        ]),
        ['jardin'],
      );
      expect(r.extraWords, ['jardin']);
      expect(r.missingWords, ['désert']);
    });
  });

  group('autres modes : simple comparaison', () {
    final questions = FakeSeriesGenerator.sampleQuestions();
    Question patron(PatternId p) =>
        questions.singleWhere((q) => q.patternId == p);

    test(
      'la bonne réponse de chaque question du faux générateur est juste',
      () {
        for (final q in questions) {
          final bonne = switch (q.answerKey) {
            ChoiceAnswerKey(:final correctIndex) => UserAnswer.choice(
              choiceIndex: correctIndex,
            ),
            TypingAnswerKey(:final blanks) => UserAnswer.typing(
              blanks: [for (final b in blanks) b.acceptedForms.first],
            ),
            OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
              order: correctOrder,
            ),
            TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(
              value: isTrue,
            ),
            MatchingAnswerKey(:final correctRightIndices) =>
              UserAnswer.matching(rightIndices: correctRightIndices),
          };
          final r = validateur.validate(q, bonne);
          expect(r.status, AnswerStatus.correct, reason: q.patternId.name);
          expect(r.referenceVerseIds, q.supportVerseIds);
        }
      },
    );

    test('choix : un mauvais choix est faux, la bonne réponse est donnée', () {
      final q = patron(PatternId.fillBlankChoice);
      final r = validateur.validate(q, const UserAnswer.choice(choiceIndex: 0));
      expect(r.status, AnswerStatus.incorrect);
      expect(r.expectedAnswer, 'foi');
      expect(r.correctBlanks, [false]);
    });

    test('remise en ordre et vrai ou faux', () {
      final ordre = patron(PatternId.order);
      expect(
        validateur
            .validate(ordre, const UserAnswer.ordering(order: [0, 1, 2, 3]))
            .status,
        AnswerStatus.incorrect,
      );
      final vf = patron(PatternId.trueFalse);
      final r = validateur.validate(
        vf,
        const UserAnswer.trueFalse(value: true),
      );
      expect(r.status, AnswerStatus.incorrect);
      expect(r.expectedAnswer, 'Faux');
    });

    test('une réponse d\'un autre mode est une erreur de programmation', () {
      expect(
        () => validateur.validate(
          patron(PatternId.trueFalse),
          const UserAnswer.choice(choiceIndex: 0),
        ),
        throwsArgumentError,
      );
    });
  });
}
