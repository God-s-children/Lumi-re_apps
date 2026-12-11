import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  late InMemorySeriesStore store;
  late Series enCours;
  late Series terminee;

  setUp(() async {
    store = InMemorySeriesStore();
    const gen = FakeSeriesGenerator();
    enCours = (await gen.buildSeries(
      const SeriesRequest(
        seriesId: 'ouverte',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 0,
      ),
    ))!;
    terminee = (await gen.buildSeries(
      const SeriesRequest(
        seriesId: 'finie',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 1,
      ),
    ))!.copyWith(state: SeriesState.passed);
    await store.save(enCours);
    await store.save(terminee);
  });

  test(
    'persistSeries garde les séries en cours et efface les terminées',
    () async {
      await persistSeries(store, enCours);
      expect(await store.load('ouverte'), enCours);

      await persistSeries(store, terminee);
      expect(await store.load('finie'), isNull);
    },
  );

  test('purgeFinished ne touche pas aux séries en cours', () async {
    expect(await store.purgeFinished(), 1);
    expect(await store.load('ouverte'), enCours);
    expect(await store.load('finie'), isNull);
  });

  test('delete est idempotent', () async {
    await store.delete('finie');
    await store.delete('finie');
    expect(await store.load('finie'), isNull);
  });
}
