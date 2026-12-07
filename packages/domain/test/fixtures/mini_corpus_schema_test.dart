// LUM-008 : le mini-corpus provisoire a exactement le schéma de la
// section 3.4 d (mêmes tables, mêmes colonnes, mêmes index, même manifeste).
// Le même contrôle s'applique au vrai corpus.sqlite dès qu'il existe.
@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

/// `dart test` s'exécute depuis packages/domain.
final String racine = p.normalize(p.join(Directory.current.path, '..', '..'));

/// Le bloc SQL de la section 3.4 d de docs/Lumiere-Tickets.md.
String schemaDeReference() {
  final doc = File(p.join(racine, 'docs', 'Lumiere-Tickets.md'))
      .readAsStringSync();
  final section = doc.indexOf('#### d) Schéma complet de `corpus.sqlite`');
  expect(section, isNot(-1), reason: 'section 3.4 d introuvable');
  final debut = doc.indexOf('```sql', section) + '```sql'.length;
  final fin = doc.indexOf('```', debut);
  return doc.substring(debut, fin);
}

/// Tables et index, avec leurs colonnes : nom, type, NOT NULL, défaut, clé.
Map<String, List<String>> structure(Database db) {
  final s = <String, List<String>>{};
  for (final t in db.select(
    "SELECT name, type FROM sqlite_master WHERE type IN ('table', 'index') "
    "AND name NOT LIKE 'sqlite_%' ORDER BY name",
  )) {
    final nom = t['name'] as String;
    s['${t['type']} $nom'] = t['type'] == 'table'
        ? [
            for (final c in db.select('PRAGMA table_info("$nom")'))
              '${c['name']} ${c['type']} notnull=${c['notnull']} '
                  'default=${c['dflt_value']} pk=${c['pk']}',
          ]
        : [
            for (final c in db.select('PRAGMA index_info("$nom")'))
              '${c['name']}',
          ];
  }
  return s;
}

void main() {
  late Database reference;
  setUpAll(() {
    reference = sqlite3.openInMemory()..execute(schemaDeReference());
  });
  tearDownAll(() => reference.close());

  void verifier(String chemin) {
    final db = sqlite3.open(chemin, mode: OpenMode.readOnly);
    addTearDown(db.close);
    expect(structure(db), structure(reference));
    // Le manifeste : les mêmes clés que la construction du vrai corpus.
    expect(
      {for (final r in db.select('SELECT key FROM meta')) r['key']},
      {
        'corpus_version',
        'allocation_version',
        'source_sha256',
        'generated_from',
        'attribution_openbible',
      },
    );
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
  }

  test('le mini-corpus provisoire a le schéma de la section 3.4 d', () {
    verifier(p.join('test', 'fixtures', 'mini_corpus_provisoire.sqlite'));
  });

  final vrai = File(p.join(racine, 'build', 'corpus.sqlite'));
  test(
    'le vrai corpus.sqlite a le même schéma',
    () => verifier(vrai.path),
    skip: vrai.existsSync()
        ? false
        : 'build/corpus.sqlite pas encore construit',
  );

  test('le fichier SQL et le fichier SQLite décrivent la même base', () {
    final depuisSql = sqlite3.openInMemory()
      ..execute(
        File(p.join('test', 'fixtures', 'mini_corpus_provisoire.sql'))
            .readAsStringSync(),
      );
    addTearDown(depuisSql.close);
    final fichier = sqlite3.open(
      p.join('test', 'fixtures', 'mini_corpus_provisoire.sqlite'),
      mode: OpenMode.readOnly,
    );
    addTearDown(fichier.close);
    for (final table in [
      'books',
      'verses',
      'verse_annotations',
      'level_allocation',
      'proper_names',
      'entities',
      'mentions',
      'speakers',
      'events',
      'event_verses',
      'pericopes',
      'meta',
    ]) {
      List<String> lignes(Database db) => [
        for (final r in db.select('SELECT * FROM $table ORDER BY 1, 2'))
          r.values.join('|'),
      ];
      expect(lignes(fichier), lignes(depuisSql), reason: table);
    }
  });
}
