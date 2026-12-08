import 'package:drift/drift.dart';

part 'corpus_database.g.dart';

/// Le corpus (`corpus.sqlite`, LUM-016 ; d'abord le mini-corpus de
/// LUM-008), **en lecture seule**. Ses tables sont décrites par le schéma
/// de la section 3.4 d ; elles sont lues par `SqlCorpusRepository` du
/// paquet `domain`, au travers de `DriftSqlReader`. Drift ne crée ni ne
/// modifie rien : la connexion est ouverte avec `PRAGMA query_only = ON`.
@DriftDatabase()
class CorpusDatabase extends _$CorpusDatabase {
  CorpusDatabase(super.e);

  /// Numéro de schéma attendu par Drift. Il est inscrit dans la copie
  /// locale du corpus avant l'ouverture, pour que Drift n'écrive rien.
  static const int version = 1;

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Le fichier existe déjà, avec ses tables : rien à créer.
    onCreate: (_) async {},
  );
}
