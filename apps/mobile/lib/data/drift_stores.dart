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
class DriftSqlReader implements SqlReader {
  DriftSqlReader(this._db);

  final DatabaseConnectionUser _db;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) async => [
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
