import 'data_layer.dart';

/// Sur le Web, la couche de données (SQLite en WebAssembly avec Drift)
/// vient avec LUM-092.
Future<DataLayer> openDataLayer() =>
    throw UnsupportedError('Couche de données Web : LUM-092');
