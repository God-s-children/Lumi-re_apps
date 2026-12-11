import '../model/series.dart';
import '../progress/series_lifecycle.dart';

/// Un [SeriesStore] en mémoire, pour les tests (LUM-074).
class InMemorySeriesStore implements SeriesStore {
  final Map<String, Series> _series = {};

  @override
  Future<void> save(Series series) async => _series[series.id] = series;

  @override
  Future<Series?> load(String seriesId) async => _series[seriesId];

  @override
  Future<void> delete(String seriesId) async => _series.remove(seriesId);

  @override
  Future<int> purgeFinished() async {
    final done = [
      for (final s in _series.values)
        if (s.state != SeriesState.inProgress) s.id,
    ];
    for (final id in done) {
      _series.remove(id);
    }
    return done.length;
  }
}
