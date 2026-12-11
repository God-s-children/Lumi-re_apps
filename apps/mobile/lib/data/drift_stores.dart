import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart';

import 'user_database.dart';

/// [EventStore] (LUM-070) sur la base de l'utilisateur. Aucune méthode ne
/// modifie ni ne supprime un événement.
class DriftEventStore implements EventStore {
  DriftEventStore(this._db);

  final UserDatabase _db;

  @override
  Future<bool> append(JournalEvent event) =>
      _db.transaction(() => _insert(event));

  @override
  Future<int> appendAll(Iterable<JournalEvent> events) =>
      _db.transaction(() async {
        var added = 0;
        for (final e in events) {
          if (await _insert(e)) added++;
        }
        return added;
      });

  /// Ajoute [event] s'il n'existe pas déjà ; à appeler dans une transaction.
  Future<bool> _insert(JournalEvent event) async {
    final exists = await (_db.select(
      _db.events,
    )..where((t) => t.eventId.equals(event.eventId))).getSingleOrNull();
    if (exists != null) return false;
    final json = event.toJson();
    await _db
        .into(_db.events)
        .insert(
          EventsCompanion.insert(
            eventId: event.eventId,
            bookId: Value(bookIdOf(event)),
            occurredAt: event.occurredAt.toUtc().millisecondsSinceEpoch,
            type: '${json['type']}',
            json: jsonEncode(json),
          ),
        );
    return true;
  }

  @override
  Future<List<JournalEvent>> all() => _read(_db.select(_db.events));

  @override
  Future<List<JournalEvent>> byBook(String bookId) =>
      _read(_db.select(_db.events)..where((t) => t.bookId.equals(bookId)));

  Future<List<JournalEvent>> _read(
    SimpleSelectStatement<$EventsTable, EventRow> query,
  ) async {
    final rows = await query.get();
    final events = [
      for (final r in rows)
        JournalEvent.fromJson(jsonDecode(r.json) as Map<String, dynamic>),
    ]..sort(compareJournalEvents);
    return List.unmodifiable(events);
  }
}

/// [SeriesStore] (LUM-074) sur la base de l'utilisateur.
class DriftSeriesStore implements SeriesStore {
  DriftSeriesStore(this._db);

  final UserDatabase _db;

  @override
  Future<void> save(Series series) => _db
      .into(_db.storedSeries)
      .insertOnConflictUpdate(
        StoredSeriesCompanion.insert(
          seriesId: series.id,
          bookId: series.bookId,
          json: jsonEncode(series.toJson()),
        ),
      );

  @override
  Future<Series?> load(String seriesId) async {
    final row = await (_db.select(
      _db.storedSeries,
    )..where((t) => t.seriesId.equals(seriesId))).getSingleOrNull();
    return row == null
        ? null
        : Series.fromJson(jsonDecode(row.json) as Map<String, dynamic>);
  }

  @override
  Future<void> delete(String seriesId) => (_db.delete(
    _db.storedSeries,
  )..where((t) => t.seriesId.equals(seriesId))).go();

  @override
  Future<int> purgeFinished() async {
    final rows = await _db.select(_db.storedSeries).get();
    var removed = 0;
    for (final row in rows) {
      final series = Series.fromJson(
        jsonDecode(row.json) as Map<String, dynamic>,
      );
      if (series.state == SeriesState.inProgress) continue;
      await delete(series.id);
      removed++;
    }
    return removed;
  }
}

/// [SqlReader] (LUM-008) sur une base Drift : `SqlCorpusRepository` lit
/// ainsi le corpus sur Android comme sur le Web.
///
/// **Règle** : le texte SQL est écrit dans le code, jamais construit avec
/// une valeur venue d'ailleurs (saisie, identifiant, filtre). Toute valeur
/// passe par un `?` et par `arguments`. Pour limiter ce qu'une entorse à
/// cette règle pourrait faire, seule **une** requête de lecture est
/// acceptée ([checkReadOnlySql]) ; le corpus est de plus ouvert en lecture
/// seule.
class DriftSqlReader implements SqlReader {
  DriftSqlReader(this._db);

  final DatabaseConnectionUser _db;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) async {
    checkReadOnlySql(sql, arguments);
    return [
      for (final row
          in await _db
              .customSelect(
                sql,
                variables: [for (final a in arguments) Variable(a)],
              )
              .get())
        row.data,
    ];
  }
}

final RegExp _readOnlyStart = RegExp(
  r'^\s*(SELECT|WITH)\b',
  caseSensitive: false,
);

/// Refuse (`ArgumentError`) tout [sql] qui n'est pas une seule requête de
/// lecture dont chaque valeur est un paramètre :
/// - il commence par `SELECT` ou `WITH` ;
/// - il ne contient ni `;` (une seule instruction), ni commentaire, ni
///   chaîne ou nombre écrit en dur à la place d'un paramètre entre
///   guillemets simples ;
/// - il a autant de `?` que d'[arguments].
void checkReadOnlySql(String sql, List<Object?> arguments) {
  String? reason;
  if (!_readOnlyStart.hasMatch(sql)) {
    reason = 'seules les lectures (SELECT, WITH) sont permises';
  } else if (sql.contains(';')) {
    reason = 'une seule instruction par appel';
  } else if (sql.contains('--') || sql.contains('/*')) {
    reason = 'pas de commentaire dans le SQL';
  } else if (sql.contains("'")) {
    reason = 'pas de chaîne dans le SQL : passer la valeur en paramètre';
  } else if ('?'.allMatches(sql).length != arguments.length) {
    reason = 'autant de ? que de paramètres';
  }
  if (reason != null) {
    throw ArgumentError.value(sql, 'sql', 'Requête refusée : $reason');
  }
}
