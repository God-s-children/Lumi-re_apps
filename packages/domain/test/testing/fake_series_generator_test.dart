// LUM-040 : FakeSeriesGenerator renvoie une question valide de chacun des
// 9 patrons, au texte exact de la Segond (décision D24).
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  final questions = FakeSeriesGenerator.sampleQuestions();
  final longues = FakeSeriesGenerator.longChoiceQuestions();
  final versets = {for (final v in markSampleVerses) v.id: v};

  test('une question de chacun des patrons générés (hors banque)', () {
    expect(
      [...questions, ...longues].map((q) => q.patternId).toSet(),
      {
        PatternId.fillBlankChoice,
        PatternId.fillBlankTyped,
        PatternId.chapter,
        PatternId.episode,
        PatternId.order,
        PatternId.who,
        PatternId.trueFalse,
        PatternId.verseEnding,
        PatternId.nextVerse,
        PatternId.intruder,
      },
    );
  });

  test('chaque question passe le garde-fou de vérité', () {
    for (final q in [...questions, ...longues]) {
      expect(
        questionProblems(q, verses: versets),
        isEmpty,
        reason: q.patternId.name,
      );
    }
  });

  test('un verset différent par question (GEN-05)', () {
    final supports = [for (final q in questions) ...q.supportVerseIds];
    expect(supports.toSet(), hasLength(supports.length));
  });

  test('les empreintes sont uniques et recalculables (GEN-03)', () {
    expect(questions.map((q) => q.fingerprint).toSet(), hasLength(7));
    for (final q in questions) {
      expect(q.fingerprint, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(
        questionFingerprint(
          generatorVersion: q.generatorVersion,
          patternId: q.patternId,
          supportVerseIds: q.supportVerseIds,
          prompt: q.prompt,
          passage: q.passage,
          answerKey: q.answerKey,
        ),
        q.fingerprint,
      );
    }
  });

  test('les modes de réponse : choix, saisie, remise en ordre, vrai/faux', () {
    expect(
      questions.map((q) => q.answerMode).toSet(),
      {
        AnswerMode.choice,
        AnswerMode.typing,
        AnswerMode.ordering,
        AnswerMode.trueFalse,
      },
    );
  });

  test('les citations affichées sont des extraits exacts des versets', () {
    final ordre = questions.singleWhere((q) => q.patternId == PatternId.order);
    final items = (ordre.answerKey as OrderingAnswerKey).items;
    final textes = [for (final id in ordre.supportVerseIds) versets[id]!.text];
    for (final item in items) {
      expect(textes.any((t) => t.contains(item)), isTrue, reason: item);
    }
    final qui = questions.singleWhere((q) => q.patternId == PatternId.who);
    final citation = RegExp('« (.+) »').firstMatch(qui.prompt)!.group(1)!;
    expect(versets[qui.passageVerseId]!.text, contains(citation));
  });

  group('buildSeries', () {
    SeriesRequest demande({
      SeriesKind kind = SeriesKind.discovery,
      List<String> vus = const [],
      List<RevisionItem> dus = const [],
    }) => SeriesRequest(
      seriesId: 'serie-1',
      profileId: 'profil-1',
      bookId: 'Mark',
      level: 1,
      kind: kind,
      index: 0,
      seenVerseIds: vus,
      dueItems: dus,
    );
    const generateur = FakeSeriesGenerator();

    test(
      'découverte : les 7 questions, puis plus rien quand tout est vu',
      () async {
        final serie = (await generateur.buildSeries(demande()))!;
        expect(serie.questions, hasLength(7));
        expect(serie.state, SeriesState.inProgress);
        expect(serie.id, 'serie-1');
        final tout = [for (final q in questions) ...q.supportVerseIds];
        expect(await generateur.buildSeries(demande(vus: tout)), isNull);
      },
    );

    test('même demande, même série (GEN-01)', () async {
      expect(
        await generateur.buildSeries(demande()),
        await generateur.buildSeries(demande()),
      );
    });

    test('révision : seulement les versets dus', () async {
      final du = RevisionItem(
        verseId: 'Mark.1.3',
        bookId: 'Mark',
        box: 1,
        dueAt: DateTime.utc(2026, 12, 7),
        lastPatternId: PatternId.fillBlankTyped,
        lastFingerprint: questions[1].fingerprint,
      );
      final serie = (await generateur.buildSeries(
        demande(kind: SeriesKind.review, dus: [du]),
      ))!;
      expect(serie.questions.single.supportVerseIds, ['Mark.1.3']);
      expect(
        await generateur.buildSeries(demande(kind: SeriesKind.review)),
        isNull,
      );
    });
  });
}
