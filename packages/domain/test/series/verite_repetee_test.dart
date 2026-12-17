// Plusieurs séries de suite : chaque question générée a une seule bonne
// réponse, et une réponse fausse est refusée.
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'discovery_fixture.dart';

void main() {
  final validateur = LexicalAnswerValidator(ProperNameLexicon(const []));

  for (final row in [1, 5, 10]) {
    test('ligne $row : 20 séries, juste accepté et faux refusé', () async {
      final corpus = discoveryCorpus(
        gridRow: row,
        verseCount: 40,
        hasTierB: true,
        chapterCount: 6,
      );
      final versets = <String, Verse>{};
      for (final ch in await corpus.chapters('Demo')) {
        for (final v in await corpus.chapterVerses('Demo', ch.number)) {
          versets[v.id] = v;
        }
      }
      final gen = DiscoverySeriesGenerator(corpus);
      var ecritures = 0;
      var references = 0;

      for (var i = 0; i < 20; i++) {
        final serie = await gen.buildSeries(
          discoveryRequest(bookId: 'Demo', index: i, seriesId: 's-$row-$i'),
        );
        expect(serie, isNotNull, reason: 'série $i');
        final questions = serie!.questions;
        expect(
          questions.where((q) => q.patternId == PatternId.writeVerse),
          isNotEmpty,
          reason: 'série $i sans récitation',
        );
        expect(
          questions.where((q) => q.patternId == PatternId.citeReference),
          isNotEmpty,
          reason: 'série $i sans référence',
        );
        for (final q in questions) {
          expect(
            questionProblems(q, verses: versets),
            isEmpty,
            reason: '${q.patternId.name} série $i',
          );
          expect(
            validateur.validate(q, _bonne(q)).status,
            AnswerStatus.correct,
            reason: '${q.patternId.name} série $i',
          );
          expect(
            validateur.validate(q, _mauvaise(q)).status,
            AnswerStatus.incorrect,
            reason: '${q.patternId.name} série $i',
          );
          if (q.patternId == PatternId.writeVerse) ecritures++;
          if (q.patternId == PatternId.citeReference) references++;
        }
      }
      expect(ecritures, greaterThanOrEqualTo(20));
      expect(references, greaterThanOrEqualTo(20));
    });
  }
}

UserAnswer _bonne(Question q) => switch (q.answerKey) {
  ChoiceAnswerKey(:final correctIndex) => UserAnswer.choice(
    choiceIndex: correctIndex,
  ),
  TypingAnswerKey(:final blanks) => UserAnswer.typing(
    blanks: [for (final b in blanks) b.acceptedForms.first],
  ),
  OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
    order: correctOrder,
  ),
  TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(value: isTrue),
};

UserAnswer _mauvaise(Question q) => switch (q.answerKey) {
  ChoiceAnswerKey(:final correctIndex) => UserAnswer.choice(
    choiceIndex: correctIndex == 0 ? 1 : 0,
  ),
  TypingAnswerKey(:final blanks) => UserAnswer.typing(
    blanks: [for (final _ in blanks) 'zzz'],
  ),
  OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
    order: [correctOrder[1], correctOrder[0], ...correctOrder.skip(2)],
  ),
  TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(value: !isTrue),
};
