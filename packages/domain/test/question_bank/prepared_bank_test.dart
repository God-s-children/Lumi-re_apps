import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../series/discovery_fixture.dart';

void main() {
  late InMemoryCorpus corpus;
  late List<PreparedQuestion> markBank;

  setUpAll(() {
    final root = Directory.current.path.endsWith('domain')
        ? p.normalize(p.join(Directory.current.path, '../..'))
        : Directory.current.path;
    final file = File(p.join(root, 'data/question_bank/Mark.json'));
    final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    markBank = [
      for (final q in raw['questions'] as List)
        PreparedQuestion.fromJson(Map<String, dynamic>.from(q as Map)),
    ];
    expect(markBank.length, greaterThanOrEqualTo(20));
  });

  setUp(() {
    corpus = InMemoryCorpus.markSample(preparedQuestions: markBank);
  });

  test('preparedQuestions filtre par livre', () async {
    final mark = await corpus.preparedQuestions('Mark');
    expect(mark, hasLength(markBank.length));
    expect(await corpus.preparedQuestions('Gen'), isEmpty);
  });

  test(
    'DiscoverySeriesGenerator sert la banque Mark avec explanations',
    () async {
      final gen = DiscoverySeriesGenerator(corpus);
      final series = await gen.buildSeries(
        SeriesRequest(
          seriesId: 'bank-mark-1',
          profileId: 'test',
          bookId: 'Mark',
          level: 1,
          kind: SeriesKind.discovery,
          index: 0,
          seenVerseIds: const [],
          dueItems: const [],
          servedFingerprints: const [],
        ),
      );
      expect(series, isNotNull);
      expect(series!.questions, isNotEmpty);
      for (final q in series.questions) {
        expect(q.patternId.isPreparedBank, isTrue, reason: q.prompt);
        expect(q.explanation, isNotNull);
        expect(q.explanation!.trim(), isNotEmpty);
        expect(q.generatorVersion, startsWith('bank-'));
        expect(questionProblems(q), isEmpty, reason: q.fingerprint);
      }
      final fillFacts = series.questions
          .where((q) => q.patternId == PatternId.bankFillFact)
          .length;
      expect(fillFacts, lessThanOrEqualTo(2));
      final types = {for (final q in series.questions) q.patternId};
      expect(types.length, greaterThanOrEqualTo(3));
    },
  );

  test('sans banque assez fournie, fallback v10 (fixture Demo)', () async {
    // markSample n'a que 7 versets au niveau 1 (< seriesMinLength) : le
    // fallback v10 y est null. On vérifie le basculement via Demo.
    final demo = discoveryCorpus(gridRow: 1);
    expect(await demo.preparedQuestions('Demo'), isEmpty);
    final gen = DiscoverySeriesGenerator(demo);
    final series = await gen.buildSeries(
      SeriesRequest(
        seriesId: 'v10-demo-1',
        profileId: 'test',
        bookId: 'Demo',
        level: 1,
        kind: SeriesKind.discovery,
        index: 0,
      ),
    );
    expect(series, isNotNull);
    expect(series!.questions.every((q) => !q.patternId.isPreparedBank), isTrue);
  });
}
