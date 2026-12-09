/// Accès en lecture à une base SQLite, sans dépendre d'une bibliothèque
/// précise (LUM-008).
///
/// L'application le fournit avec Drift, sur Android et sur le Web (LUM-091,
/// LUM-092) ; les tests, avec `package:sqlite3`. Le paquet `domain` reste
/// ainsi sans Flutter ni Drift (PR-4).
abstract interface class SqlReader {
  /// Les lignes de [sql], chaque ligne étant un dictionnaire colonne →
  /// valeur. Les `?` de [sql] sont remplacés par [arguments], dans l'ordre.
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]);
}
