// LUM-091 : la base de l'utilisateur correspond exactement au schéma
// versionné (drift_schemas/user/). Si une table change sans nouvelle version
// ni migration, ce test échoue.
//
// Après une modification du schéma : augmenter `schemaVersion`, écrire la
// migration, puis lancer `dart run drift_dev make-migrations` dans
// apps/mobile, qui enregistre le nouveau schéma et génère les tests de
// migration dans test/drift/user/.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/user_database.dart';

import '../drift/user/generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;
  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('version 1 : la base créée par l\'application est conforme', () async {
    final connexion = await verifier.startAt(1);
    final db = UserDatabase(connexion);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);
  });

  test('la version courante du schéma est enregistrée', () async {
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(GeneratedHelper.versions, contains(db.schemaVersion));
  });
}
