/// Ouvre la couche de données de la plateforme : SQLite natif sur Android
/// (LUM-091), SQLite en WebAssembly sur le Web (LUM-092).
library;

export 'open_data_layer_web.dart'
    if (dart.library.io) 'open_data_layer_native.dart';
