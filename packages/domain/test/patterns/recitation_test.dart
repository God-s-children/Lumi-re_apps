// Écrire un verset à partir de sa référence, et donner la référence
// d'un verset affiché.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  late Book marc;
  late Verse verset;
  late VerseAnnotation annotation;
  late LexicalAnswerValidator validateur;

  setUpAll(() async {
    final corpus = InMemoryCorpus.markSample();
    marc = (await corpus.book('Mark'))!;
    verset = (await corpus.verse('Mark.1.1'))!;
    annotation = (await corpus.annotation('Mark.1.1'))!;
    validateur = LexicalAnswerValidator(ProperNameLexicon(const []));
  });

  test('Écrivez Marc 1:1 : le texte tapé est validé', () {
    final q = generateWriteVerse(
      verse: verset,
      annotation: annotation,
      book: marc,
      gridRow: 1,
      seed: 1,
      corpusVersion: markSampleCorpusVersion,
    )!;
    expect(q.prompt, 'Écrivez Marc 1:1.');
    expect(q.contextVerseIds, isEmpty);
    expect(questionProblems(q, verses: {verset.id: verset}), isEmpty);
    expect(
      validateur.validate(q, UserAnswer.typing(blanks: [verset.text])).status,
      AnswerStatus.correct,
    );
    expect(
      validateur
          .validate(q, const UserAnswer.typing(blanks: ['un autre texte']))
          .status,
      AnswerStatus.incorrect,
    );
  });

  test('le verset affiché : la référence tapée est validée', () {
    final q = generateCiteReference(
      verse: verset,
      annotation: annotation,
      book: marc,
      gridRow: 1,
      seed: 2,
      corpusVersion: markSampleCorpusVersion,
    )!;
    expect(q.prompt, 'Quelle est la référence de ce verset ?');
    expect(q.passage, [PassageSegment.text(verset.text)]);
    expect(q.contextVerseIds, isEmpty);
    expect(questionProblems(q, verses: {verset.id: verset}), isEmpty);
    expect(
      validateur
          .validate(q, const UserAnswer.typing(blanks: ['Marc 1:1']))
          .status,
      AnswerStatus.correct,
    );
    expect(
      validateur
          .validate(q, const UserAnswer.typing(blanks: ['marc 1 1']))
          .status,
      AnswerStatus.correct,
    );
    expect(
      validateur
          .validate(q, const UserAnswer.typing(blanks: ['Jean 3:16']))
          .status,
      AnswerStatus.incorrect,
    );
  });

  test('un verset trop long n’est pas demandé à l’écrit', () {
    final long = verset.copyWith(text: 'a' * (maxWriteVerseLength + 1));
    expect(
      generateWriteVerse(
        verse: long,
        annotation: annotation,
        book: marc,
        gridRow: 1,
        seed: 3,
        corpusVersion: markSampleCorpusVersion,
      ),
      isNull,
    );
    expect(
      generateCiteReference(
        verse: long,
        annotation: annotation,
        book: marc,
        gridRow: 1,
        seed: 4,
        corpusVersion: markSampleCorpusVersion,
      ),
      isNotNull,
    );
  });
}
