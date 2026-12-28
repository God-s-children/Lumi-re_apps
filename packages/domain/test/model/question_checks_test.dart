// LUM-040 : le garde-fou de vérité refuse une question fausse, ambiguë ou
// qui modifie le texte biblique (décision D24).
import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  final versets = {for (final v in markSampleVerses) v.id: v};
  final questions = FakeSeriesGenerator.sampleQuestions();
  Question patron(PatternId p) =>
      questions.singleWhere((q) => q.patternId == p);
  final trou = patron(PatternId.fillBlankChoice);

  List<String> problemes(Question q) => questionProblems(q, verses: versets);

  test('un mot changé dans le texte du verset est refusé', () {
    final modifie = trou.copyWith(
      passage: [
        for (final s in trou.passage)
          if (s case TextSegment(:final text))
            PassageSegment.text(text.replaceFirst('peur', 'crainte'))
          else
            s,
      ],
    );
    expect(problemes(modifie), contains(startsWith('le passage ne redonne')));
  });

  test('une bonne réponse qui ne vient pas du verset est refusée', () {
    final cle = trou.answerKey as ChoiceAnswerKey;
    final faux = trou.copyWith(answerKey: cle.copyWith(correctIndex: 0));
    expect(problemes(faux), contains(startsWith('le passage ne redonne')));
  });

  group('suite du verset et verset suivant (D26)', () {
    final longues = FakeSeriesGenerator.longChoiceQuestions();
    final suite = longues.singleWhere(
      (q) => q.patternId == PatternId.verseEnding,
    );
    final suivant = longues.singleWhere(
      (q) => q.patternId == PatternId.nextVerse,
    );

    Question avecReponse(Question q, int index) => q.copyWith(
      answerKey: (q.answerKey as ChoiceAnswerKey).copyWith(correctIndex: index),
    );

    test('une fin qui n\'est pas celle du verset est refusée', () {
      expect(questionProblems(suite, verses: versets), isEmpty);
      expect(
        questionProblems(avecReponse(suite, 0), verses: versets),
        isNotEmpty,
      );
    });

    test('un verset qui n\'est pas le suivant est refusé', () {
      expect(questionProblems(suivant, verses: versets), isEmpty);
      expect(
        questionProblems(avecReponse(suivant, 0), verses: versets),
        isNotEmpty,
      );
    });

    test('le verset suivant dans le contexte est refusé', () {
      expect(
        questionProblems(
          suivant.copyWith(contextVerseIds: ['Mark.4.40']),
          verses: versets,
        ),
        isNotEmpty,
      );
    });
  });

  test('un verset vrai ou faux modifié est refusé', () {
    final vf = patron(PatternId.trueFalse);
    final modifie = vf.copyWith(
      passage: const [PassageSegment.text('Il n’y avait aucune autre barque.')],
    );
    expect(problemes(modifie), contains(startsWith('le passage ne redonne')));
  });

  test('deux choix identiques rendent la question ambiguë', () {
    final cle = trou.answerKey as ChoiceAnswerKey;
    final ambigu = trou.copyWith(
      answerKey: cle.copyWith(
        choices: [
          ...cle.choices.take(3),
          const Choice(parts: ['Foi']),
        ],
      ),
    );
    expect(problemes(ambigu), contains('deux choix identiques'));
  });

  test('un mode qui ne correspond pas au patron est refusé', () {
    final incoherent = trou.copyWith(
      answerKey: const AnswerKey.trueFalse(isTrue: true),
    );
    expect(problemes(incoherent), contains(startsWith('mode trueFalse')));
  });

  test('une remise en ordre qui n\'est pas une permutation est refusée', () {
    final ordre = patron(PatternId.order);
    final cle = ordre.answerKey as OrderingAnswerKey;
    final faux = ordre.copyWith(
      answerKey: cle.copyWith(correctOrder: [0, 0, 1, 2]),
    );
    expect(problemes(faux), contains(contains('permutation')));
  });

  test('un trou dans un patron sans trou est refusé', () {
    final chapitre = patron(PatternId.chapter);
    final faux = chapitre.copyWith(
      passage: [...chapitre.passage, const PassageSegment.blank(0)],
    );
    expect(problemes(faux), contains('trou dans un patron sans trou'));
  });

  group('empreinte (GEN-03)', () {
    String empreinte(Question q) => questionFingerprint(
      generatorVersion: q.generatorVersion,
      patternId: q.patternId,
      supportVerseIds: q.supportVerseIds,
      prompt: q.prompt,
      passage: q.passage,
      answerKey: q.answerKey,
    );
    final cle = trou.answerKey as ChoiceAnswerKey;

    test('ne dépend ni des mauvais choix ni de leur ordre', () {
      final autres = trou.copyWith(
        answerKey: const AnswerKey.choice(
          choices: [
            Choice(parts: ['foi']),
            Choice(parts: ['paix']),
            Choice(parts: ['vie']),
          ],
          correctIndex: 0,
        ),
      );
      expect(empreinte(autres), trou.fingerprint);
    });

    test('change avec la bonne réponse', () {
      final autre = trou.copyWith(answerKey: cle.copyWith(correctIndex: 0));
      expect(empreinte(autre), isNot(trou.fingerprint));
    });

    test('change avec la version du générateur', () {
      expect(
        empreinte(trou.copyWith(generatorVersion: 'fake-2')),
        isNot(trou.fingerprint),
      );
    });
  });

  test('seuils de validation par ligne de grille (Q7)', () {
    expect(seriesPassThreshold(1), 0.60);
    expect(seriesPassThreshold(3), 0.60);
    expect(seriesPassThreshold(4), 0.70);
    expect(seriesPassThreshold(6), 0.70);
    expect(seriesPassThreshold(7), 0.75);
    expect(seriesPassThreshold(10), 0.75);
    expect(() => seriesPassThreshold(0), throwsRangeError);
  });

  test('pourcentage affiché arrondi à l\'inférieur (PROG-03)', () {
    const p = BookProgress(
      bookId: 'Mark',
      seenEligibleCount: 199,
      eligibleCount: 200,
    );
    expect(p.displayedPercentage, 99);
    expect(p.unlockedLevels, [1]);
  });
}
