import 'package:domain/domain.dart';
import 'package:sqlite3/sqlite3.dart';

/// [SqlReader] sur `package:sqlite3`, pour les tests sur la VM.
class Sqlite3Reader implements SqlReader {
  Sqlite3Reader(this.db);

  final Database db;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) async => [for (final row in db.select(sql, arguments)) Map.of(row)];
}
