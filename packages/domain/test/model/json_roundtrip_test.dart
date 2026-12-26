// LUM-040 : un aller-retour JSON redonne un objet égal, pour chaque modèle.
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

/// Encode en texte JSON puis relit, comme pour un fichier ou une base.
T allerRetour<T>(
  T objet,
  Map<String, dynamic> Function(T) toJson,
  T Function(Map<String, dynamic>) fromJson,
) => fromJson(jsonDecode(jsonEncode(toJson(objet))) as Map<String, dynamic>);

void main() {
  final date = DateTime.utc(2026, 12, 7, 20, 30);
  final questions = FakeSeriesGenerator.sampleQuestions();
  final revision = RevisionItem(
    verseId: 'Mark.4.40',
    bookId: 'Mark',
    box: 2,
    dueAt: date,
    lastPatternId: PatternId.fillBlankChoice,
    lastFingerprint: '0123456789abcdef0123456789abcdef',
  );

  group('corpus', () {
    test('Category, Book, Chapter, Verse', () {
      const category = Category(
        id: 'evangiles',
        name: 'Évangiles',
        testament: Testament.newTestament,
        rank: 5,
      );
      expect(
        allerRetour(category, (o) => o.toJson(), Category.fromJson),
        category,
      );
      for (final v in markSampleVerses) {
        expect(allerRetour(v, (o) => o.toJson(), Verse.fromJson), v);
      }
      const chapter = Chapter(bookId: 'Mark', number: 4, verseCount: 41);
      expect(
        allerRetour(chapter, (o) => o.toJson(), Chapter.fromJson),
        chapter,
      );
    });

    test(
      'Book, VerseAnnotation, LevelAllocation, ProperName, manifeste',
      () async {
        final corpus = InMemoryCorpus.markSample();
        for (final b in await corpus.books()) {
          expect(allerRetour(b, (o) => o.toJson(), Book.fromJson), b);
        }
        for (final v in corpus.allVerses) {
          final a = (await corpus.annotation(v.id))!;
          expect(
            allerRetour(a, (o) => o.toJson(), VerseAnnotation.fromJson),
            a,
          );
        }
        for (final a in await corpus.levelAllocations('Mark')) {
          expect(
            allerRetour(a, (o) => o.toJson(), LevelAllocation.fromJson),
            a,
          );
        }
        for (final n in await corpus.properNames()) {
          expect(allerRetour(n, (o) => o.toJson(), ProperName.fromJson), n);
        }
        final m = await corpus.manifest();
        expect(allerRetour(m, (o) => o.toJson(), CorpusManifest.fromJson), m);
      },
    );

    test(
      'palier B : Entity, Mention, SpeakerAnnotation, StoryEvent, Pericope',
      () async {
        final corpus = InMemoryCorpus.markSample();
        for (final e in await corpus.entities('Mark')) {
          expect(allerRetour(e, (o) => o.toJson(), Entity.fromJson), e);
        }
        for (final m in await corpus.mentions('Mark')) {
          expect(allerRetour(m, (o) => o.toJson(), Mention.fromJson), m);
        }
        for (final s in await corpus.speakers('Mark')) {
          expect(
            allerRetour(s, (o) => o.toJson(), SpeakerAnnotation.fromJson),
            s,
          );
        }
        for (final e in await corpus.storyEvents('Mark')) {
          expect(allerRetour(e, (o) => o.toJson(), StoryEvent.fromJson), e);
        }
        for (final p in await corpus.pericopes('Mark')) {
          expect(allerRetour(p, (o) => o.toJson(), Pericope.fromJson), p);
        }
      },
    );
  });

  group('jeu', () {
    test('Question, pour chacun des 9 patrons', () {
      for (final q in [
        ...questions,
        ...FakeSeriesGenerator.longChoiceQuestions(),
      ]) {
        expect(allerRetour(q, (o) => o.toJson(), Question.fromJson), q);
      }
    });

    test('Series et SeriesRequest', () async {
      final request = SeriesRequest(
        seriesId: 'b2f6c1de-4a1b-4c55-9d1e-2f9f0c8a7e11',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.review,
        index: 0,
        seenVerseIds: const ['Mark.4.40'],
        dueItems: [revision],
        servedFingerprints: const ['0123456789abcdef0123456789abcdef'],
      );
      expect(
        allerRetour(request, (o) => o.toJson(), SeriesRequest.fromJson),
        request,
      );
      final series = (await const FakeSeriesGenerator().buildSeries(
        request.copyWith(kind: SeriesKind.discovery, seenVerseIds: []),
      ))!;
      expect(allerRetour(series, (o) => o.toJson(), Series.fromJson), series);
    });

    test('UserAnswer, pour chacun des 4 modes', () {
      for (final a in const [
        UserAnswer.choice(choiceIndex: 2),
        UserAnswer.typing(blanks: ['désert']),
        UserAnswer.ordering(order: [1, 3, 0, 2]),
        UserAnswer.trueFalse(value: false),
      ]) {
        expect(allerRetour(a, (o) => o.toJson(), UserAnswer.fromJson), a);
      }
    });

    test('ValidationResult', () {
      const r = ValidationResult(
        status: AnswerStatus.incorrect,
        expectedAnswer: 'désert',
        correctBlanks: [false],
        missingWords: ['désert'],
        extraWords: ['jardin'],
        referenceVerseIds: ['Mark.1.3'],
      );
      expect(allerRetour(r, (o) => o.toJson(), ValidationResult.fromJson), r);
    });
  });

  group('journal', () {
    test('les 5 types d\'événements', () {
      final events = <JournalEvent>[
        JournalEvent.answer(
          eventId: 'e1',
          profileId: 'profil-1',
          deviceId: 'appareil-1',
          occurredAt: date,
          corpusVersion: markSampleCorpusVersion,
          generatorVersion: FakeSeriesGenerator.generatorVersion,
          seriesId: 's1',
          seriesKind: SeriesKind.discovery,
          bookId: 'Mark',
          level: 1,
          fingerprint: questions.first.fingerprint,
          patternId: PatternId.fillBlankChoice,
          supportVerseIds: const ['Mark.4.40'],
          status: AnswerStatus.correct,
        ),
        JournalEvent.series(
          eventId: 'e2',
          profileId: 'profil-1',
          deviceId: 'appareil-1',
          occurredAt: date,
          corpusVersion: markSampleCorpusVersion,
          generatorVersion: FakeSeriesGenerator.generatorVersion,
          seriesId: 's1',
          seriesEventType: SeriesEventType.started,
          bookId: 'Mark',
          level: 1,
          seriesKind: SeriesKind.discovery,
          seriesIndex: 0,
          seed: 42,
        ),
        JournalEvent.milestone(
          eventId: 'e3',
          profileId: 'profil-1',
          deviceId: 'appareil-1',
          occurredAt: date,
          corpusVersion: markSampleCorpusVersion,
          generatorVersion: FakeSeriesGenerator.generatorVersion,
          bookId: 'Mark',
          threshold: 10,
        ),
        JournalEvent.encouragementShown(
          eventId: 'e4',
          profileId: 'profil-1',
          deviceId: 'appareil-1',
          occurredAt: date,
          corpusVersion: markSampleCorpusVersion,
          generatorVersion: FakeSeriesGenerator.generatorVersion,
          messageId: 'question_correct.001',
          trigger: EncouragementTrigger.questionCorrect,
        ),
        JournalEvent.bookReset(
          eventId: 'e5',
          profileId: 'profil-1',
          deviceId: 'appareil-1',
          occurredAt: date,
          corpusVersion: markSampleCorpusVersion,
          generatorVersion: FakeSeriesGenerator.generatorVersion,
          bookId: 'Mark',
        ),
      ];
      for (final e in events) {
        final relu = allerRetour(e, (o) => o.toJson(), JournalEvent.fromJson);
        expect(relu, e);
        expect(relu.runtimeType, e.runtimeType);
        expect(relu.occurredAt.isUtc, isTrue);
      }
    });
  });

  group('projections et encouragements', () {
    test('SeenVerse, BookFacts, BookProgress, RevisionItem', () {
      final seen = SeenVerse(
        profileId: 'profil-1',
        bookId: 'Mark',
        verseId: 'Mark.4.40',
        firstSeenAt: date,
        firstSeenLevel: 1,
      );
      expect(allerRetour(seen, (o) => o.toJson(), SeenVerse.fromJson), seen);
      const facts = BookFacts(
        bookId: 'Mark',
        levelCount: 2,
        gridRowByLevel: {1: 1, 2: 2},
        eligibleVerseIdsByLevel: {
          1: ['Mark.4.35', 'Mark.4.36'],
          2: ['Mark.1.1'],
        },
      );
      expect(allerRetour(facts, (o) => o.toJson(), BookFacts.fromJson), facts);
      const progress = BookProgress(
        bookId: 'Mark',
        seenEligibleCount: 3,
        eligibleCount: 10,
        unlockedLevels: [1, 2],
        exhaustedLevels: [1],
        passedSeriesByLevel: {1: 2},
        state: BookProgressState.inProgress,
      );
      expect(
        allerRetour(progress, (o) => o.toJson(), BookProgress.fromJson),
        progress,
      );
      final item = revision;
      expect(allerRetour(item, (o) => o.toJson(), RevisionItem.fromJson), item);
    });

    test('EncouragementContext et Encouragement', () async {
      final book = (await InMemoryCorpus.markSample().book('Mark'))!;
      final context = EncouragementContext(
        trigger: EncouragementTrigger.coverageMilestone,
        eventId: 'e3',
        book: book,
        categoryName: 'Évangiles',
        percentage: 10,
        milestone: 10,
      );
      expect(
        allerRetour(context, (o) => o.toJson(), EncouragementContext.fromJson),
        context,
      );
      const message = Encouragement(
        messageId: 'palier.010',
        trigger: EncouragementTrigger.coverageMilestone,
        text: "Vous avez étudié 10 % de l'Évangile selon Marc.",
      );
      expect(
        allerRetour(message, (o) => o.toJson(), Encouragement.fromJson),
        message,
      );
    });
  });

  test('une date locale est enregistrée en UTC', () {
    final locale = DateTime(2026, 12, 7, 21, 30);
    const c = UtcDateTimeConverter();
    expect(c.toJson(locale), endsWith('Z'));
    expect(c.fromJson(c.toJson(locale)), locale.toUtc());
    expect(c.fromJson(c.toJson(locale)).isUtc, isTrue);
  });

  test('les clés JSON sont en snake_case', () {
    final json = jsonEncode(questions.first.toJson());
    expect(json, contains('"pattern_id":"fill_blank_choice"'));
    expect(json, contains('"support_verse_ids"'));
    expect(json, contains('"mode":"choice"'));
    expect(json, isNot(contains('runtimeType')));
  });
}
