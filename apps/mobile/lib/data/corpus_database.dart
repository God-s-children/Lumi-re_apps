import 'package:drift/drift.dart';

part 'corpus_database.g.dart';

/// Le corpus (`corpus.sqlite`, LUM-016 ; d'abord le mini-corpus de
/// LUM-008), **en lecture seule**. Ses tables sont décrites par le schéma
/// de la section 3.4 d ; elles sont lues par `SqlCorpusRepository` du
/// paquet `domain`, au travers de `DriftSqlReader`. Drift ne crée ni ne
/// modifie rien.
@DriftDatabase()
class CorpusDatabase extends _$CorpusDatabase {
  CorpusDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Le fichier existe déjà : rien à créer.
    onCreate: (_) async {},
    // Toute écriture est refusée par SQLite à partir d'ici.
    beforeOpen: (_) => customStatement('PRAGMA query_only = ON'),
  );
}
