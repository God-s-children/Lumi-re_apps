import 'package:drift/drift.dart';

part 'user_database.g.dart';

/// Le journal (LUM-070) : un événement par ligne, en ajout seul. Le contenu
/// complet est en JSON (`JournalEvent.toJson`) ; les autres colonnes servent
/// aux requêtes et à l'ordre de lecture.
@DataClassName('EventRow')
class Events extends Table {
  TextColumn get eventId => text()();

  /// Livre concerné, `null` pour un encouragement affiché.
  TextColumn get bookId => text().nullable()();

  /// Date de l'événement, en millisecondes UTC depuis 1970.
  IntColumn get occurredAt => integer()();

  /// Type de l'événement (`answer`, `series`…).
  TextColumn get type => text()();

  TextColumn get json => text()();

  @override
  Set<Column<Object>> get primaryKey => {eventId};
}

/// Les séries générées, gardées entières pour être reprises (LUM-074).
@DataClassName('SeriesRow')
class StoredSeries extends Table {
  @override
  String get tableName => 'series';

  TextColumn get seriesId => text()();
  TextColumn get bookId => text()();
  TextColumn get json => text()();

  @override
  Set<Column<Object>> get primaryKey => {seriesId};
}

/// La base de l'utilisateur (`user.sqlite`, CLI-03) : son journal et ses
/// séries. Elle est séparée du corpus : une mise à jour du corpus n'y
/// touche jamais.
@DriftDatabase(tables: [Events, StoredSeries])
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.e);

  /// Version du schéma. Toute modification passe par une migration et par
  /// `dart run drift_dev make-migrations` (voir test/drift/).
  @override
  int get schemaVersion => 1;

  /// Vide le journal et les séries, d'un seul coup ou pas du tout (LUM-146).
  Future<void> eraseProgress() => transaction(() async {
    await delete(events).go();
    await delete(storedSeries).go();
  });

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_events_order '
        'ON events (occurred_at, event_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_events_book ON events (book_id)',
      );
    },
  );
}
