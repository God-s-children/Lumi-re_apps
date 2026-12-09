import 'package:domain/domain.dart';

/// La couche de données de l'application (LUM-091, LUM-092) : le corpus en
/// lecture seule, le journal et les séries de l'utilisateur.
///
/// Elle s'ouvre avec `openDataLayer()` (open_data_layer.dart), qui choisit
/// l'implémentation de la plateforme : SQLite natif sur Android, SQLite en
/// WebAssembly sur le Web.
class DataLayer {
  DataLayer({
    required this.corpus,
    required this.events,
    required this.series,
    required Future<void> Function() close,
  }) : _closeDatabases = close;

  final CorpusRepository corpus;
  final EventStore events;
  final SeriesStore series;
  final Future<void> Function() _closeDatabases;

  /// Ferme les bases.
  Future<void> close() => _closeDatabases();
}
