import '../model/series.dart';
import '../progress/series_lifecycle.dart';

/// Un [SeriesStore] en mémoire, pour les tests (LUM-074).
class InMemorySeriesStore implements SeriesStore {
  final Map<String, Series> _series = {};

  @override
  Future<void> save(Series series) async => _series[series.id] = series;

  @override
  Future<Series?> load(String seriesId) async => _series[seriesId];
}
