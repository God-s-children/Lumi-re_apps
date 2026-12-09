// Worker de Drift pour le Web (LUM-092) : il fait tourner SQLite
// (WebAssembly) hors du fil de l'interface, et partage la base entre les
// onglets quand le navigateur le permet.
//
// Compilé dans web/drift_worker.js par :
//   dart compile js -O4 tool/drift_worker.dart -o web/drift_worker.js
// (depuis apps/mobile ; à refaire après une mise à jour de drift).
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
