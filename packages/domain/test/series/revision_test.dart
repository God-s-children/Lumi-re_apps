// LUM-051 : séries de révision (GEN-09).
library;

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

import 'discovery_fixture.dart';

RevisionItem _due(
  String verseId, {
  PatternId lastPatternId = PatternId.fillBlankChoice,
  String lastFingerprint = 'fp-ancien',
  int box = 1,
}) => RevisionItem(
  verseId: verseId,
  bookId: 'Demo',
  box: box,
  dueAt: DateTime.utc(2026, 1, 1),
  lastPatternId: lastPatternId,
  lastFingerprint: lastFingerprint,
);

void main() {
  late InMemoryCorpus corpus;
  late DiscoverySeriesGenerator gen;
  late List<String> verseIds;

  setUpAll(() async {
    corpus = discoveryCorpus(gridRow: 1, verseCount: 30, hasTierB: true);
    gen = DiscoverySeriesGenerator(corpus);
    verseIds = [
      for (final a in await corpus.levelAnnotations('Demo', 1)) a.verseId,
    ];
  });

  SeriesRequest req({
    required List<RevisionItem> dus,
    List<String> served = const [],
    int index = 0,
  }) => SeriesRequest(
    seriesId: 'rev-$index',
    profileId: 'profile-1',
    bookId: 'Demo',
    level: 1,
    kind: SeriesKind.review,
    index: index,
    dueItems: dus,
    servedFingerprints: served,
  );

  test('moins de REVISION_MIN dus → null', () async {
    final dus = [for (var i = 0; i < 4; i++) _due(verseIds[i])];
    expect(await gen.buildSeries(req(dus: dus)), isNull);
  });

  test('déterminisme : même entrée → même série', () async {
    final dus = [for (var i = 0; i < 8; i++) _due(verseIds[i])];
    final a = await gen.buildSeries(req(dus: dus, index: 2));
    final b = await gen.buildSeries(req(dus: dus, index: 2));
    expect(a, isNotNull);
    expect(a, b);
  });

  test('longueur plafonnée à REVISION_LONGUEUR', () async {
    final many = [for (var i = 0; i < 12; i++) _due(verseIds[i])];
    final series = (await gen.buildSeries(req(dus: many)))!;
    expect(series.questions.length, lessThanOrEqualTo(reviewSeriesLength));
    expect(series.questions.length, greaterThanOrEqualTo(reviewMinDueItems));
    expect(series.kind, SeriesKind.review);
  });

  test('jamais d’empreinte déjà servie', () async {
    final dus = [for (var i = 0; i < 8; i++) _due(verseIds[i])];
    final first = (await gen.buildSeries(req(dus: dus, index: 0)))!;
    final served = [for (final q in first.questions) q.fingerprint];
    final second = await gen.buildSeries(
      req(dus: dus, served: served, index: 1),
    );
    expect(second, isNotNull);
    for (final q in second!.questions) {
      expect(served.contains(q.fingerprint), isFalse, reason: q.fingerprint);
    }
  });

  test('patron différent du précédent quand une alternative existe', () async {
    // Tous les versets ont des mots masquables + locuteurs : plusieurs patrons
    // possibles. lastPatternId = chapter → on attend un autre patron.
    final dus = [
      for (var i = 0; i < 8; i++)
        _due(verseIds[i], lastPatternId: PatternId.chapter),
    ];
    final series = (await gen.buildSeries(req(dus: dus)))!;
    final same = series.questions
        .where((q) => q.patternId == PatternId.chapter)
        .length;
    // La majorité doit différer (tolérance : au plus 2 replis).
    expect(same, lessThanOrEqualTo(2));
    expect(
      series.questions.any((q) => q.patternId != PatternId.chapter),
      isTrue,
    );
  });

  test('ligne 1 : pas de TROU_LIBRE en révision', () async {
    final dus = [for (var i = 0; i < 8; i++) _due(verseIds[i])];
    final series = (await gen.buildSeries(req(dus: dus)))!;
    expect(series.questions, isNotEmpty);
    for (final q in series.questions) {
      expect(
        q.patternId,
        isNot(PatternId.fillBlankTyped),
        reason: q.patternId.name,
      );
      expect(q.gridRow, 1);
    }
  });

  test('ligne 5 : TROU_LIBRE reste possible en révision', () async {
    final corpus5 = discoveryCorpus(gridRow: 5, verseCount: 30, hasTierB: true);
    final gen5 = DiscoverySeriesGenerator(corpus5);
    final ids = [
      for (final a in await corpus5.levelAnnotations('Demo', 1)) a.verseId,
    ];
    final dus = [for (var i = 0; i < 8; i++) _due(ids[i])];
    final vus = <PatternId>{};
    for (var index = 0; index < 12; index++) {
      final series = await gen5.buildSeries(req(dus: dus, index: index));
      if (series == null) continue;
      vus.addAll(series.questions.map((q) => q.patternId));
    }
    expect(vus, contains(PatternId.fillBlankTyped));
  });

  test('un verset support par question (pas de doublon de due)', () async {
    final dus = [for (var i = 0; i < 8; i++) _due(verseIds[i])];
    final series = (await gen.buildSeries(req(dus: dus)))!;
    final primaries = [
      for (final q in series.questions) q.supportVerseIds.first,
    ];
    expect(primaries.toSet(), hasLength(primaries.length));
    final dueSet = {for (final d in dus) d.verseId};
    for (final id in primaries) {
      expect(dueSet.contains(id), isTrue);
    }
  });
}
