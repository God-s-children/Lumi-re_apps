// Insertion du palier B (LUM-016 + LUM-030) à partir de l'exemple Mark 1:1-11.
import 'dart:io';

import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/annotation/palier_b.dart';
import 'package:corpus_tools/corpus/construction.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support/livres_provisoires.dart';

void main() {
  test('spanForme : occurrence et bornes inclusives', () {
    expect(spanForme('Jean baptise Jean', 'Jean', 1), (0, 3));
    expect(spanForme('Jean baptise Jean', 'Jean', 2), (13, 16));
    expect(spanForme('Jean-Baptiste', 'Jean', 1), isNull);
  });

  test('exemple docs/annotation/exemple : tables B remplies', () {
    final racine = trouverRacine(Directory.current);
    final data = p.join(racine.path, 'data');
    final palier = PalierA.calculer(data)
        .reduire(livre: 'Mark', maxChapitre: 1);
    final tmp = Directory.systemTemp.createTempSync('palier_b');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final sortie = File(p.join(tmp.path, 'corpus.sqlite'));
    construireCorpus(
      palier: palier,
      livres: [
        for (final l in livresProvisoires)
          if (l.id == 'Mark') l,
      ],
      versionCorpus: lireVersionCorpus(data),
      empreinte: empreinteSources(data),
      sortie: sortie,
      dossierAnnotations: Directory(
        p.join(racine.path, 'docs', 'annotation', 'exemple'),
      ),
    );
    final db = sqlite3.open(sortie.path, mode: OpenMode.readOnly);
    addTearDown(db.close);
    expect(
      db
          .select("SELECT palier_b FROM books WHERE id = 'Mark'")
          .single['palier_b'],
      1,
    );
    expect(db.select('SELECT COUNT(*) AS n FROM entities').single['n'], 11);
    expect(
      db.select('SELECT COUNT(*) AS n FROM mentions').single['n'],
      greaterThan(5),
    );
    expect(db.select('SELECT COUNT(*) AS n FROM speakers').single['n'], 3);
    expect(db.select('SELECT COUNT(*) AS n FROM events').single['n'], 2);
    expect(db.select('SELECT COUNT(*) AS n FROM pericopes').single['n'], 2);
    // Fin YAML exclusive → inclusive en base.
    final parole = db
        .select("SELECT debut, fin FROM speakers WHERE verse_id = 'Mark.1.7'")
        .single;
    expect(parole['debut'], 21);
    expect(parole['fin'], 155);
  });
}
