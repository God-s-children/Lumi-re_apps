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

  test('dans_le_corpus: false retient un livre, sans effet sur les autres', () {
    final racine = trouverRacine(Directory.current);
    final exemple = Directory(
      p.join(racine.path, 'docs', 'annotation', 'exemple', 'Mark'),
    );
    final tmp = Directory.systemTemp.createTempSync('palier_b_retenu');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final copie = Directory(p.join(tmp.path, 'Mark'))..createSync();
    for (final f in exemple.listSync().whereType<File>()) {
      f.copySync(p.join(copie.path, p.basename(f.path)));
    }
    final livre = File(p.join(copie.path, 'livre.yaml'));
    final contenu = livre.readAsStringSync();

    int entites(String ajout) {
      livre.writeAsStringSync('$contenu\n$ajout');
      final db = sqlite3.openInMemory()
        ..execute('CREATE TABLE entities (a, b, c, d)');
      try {
        insererPalierB(
          db,
          dossierAnnotations: tmp,
          textes: const {},
          ords: const {},
        );
        return db.select('SELECT COUNT(*) AS n FROM entities').single['n']
            as int;
      } finally {
        db.close();
      }
    }

    expect(entites(''), 11);
    expect(entites('dans_le_corpus: true\n'), 11);
    expect(entites('dans_le_corpus: false\n'), 0);
    expect(() => entites('dans_le_corpus: non\n'), throwsFormatException);
  });

  test('sensibles.yaml et hors_episode.yaml marquent leurs versets', () {
    final tmp = Directory.systemTemp.createTempSync('palier_b_marques');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final dossier = Directory(p.join(tmp.path, 'Mark'))..createSync();
    File(p.join(dossier.path, 'sensibles.yaml'))
        .writeAsStringSync('- {verset: Mark.1.1, raison: x}\n');
    File(p.join(dossier.path, 'hors_episode.yaml')).writeAsStringSync(
      '- {verset: Mark.1.2, raison: x}\n- {verset: Mark.9.1, raison: x}\n',
    );
    final db = sqlite3.openInMemory()
      ..execute(
        'CREATE TABLE verse_annotations '
        '(verse_id, sensitive DEFAULT 0, hors_episode DEFAULT 0)',
      )
      ..execute(
        "INSERT INTO verse_annotations (verse_id) VALUES ('Mark.1.1'), "
        "('Mark.1.2'), ('Mark.1.3')",
      );
    addTearDown(db.close);
    insererPalierB(
      db,
      dossierAnnotations: tmp,
      textes: const {'Mark.1.1': 'a', 'Mark.1.2': 'b', 'Mark.1.3': 'c'},
      ords: const {},
    );
    expect(
      [
        for (final r in db.select('SELECT * FROM verse_annotations ORDER BY 1'))
          r.values.join(' '),
      ],
      ['Mark.1.1 1 0', 'Mark.1.2 0 1', 'Mark.1.3 0 0'],
    );
  });

  test('un livre du corpus a ses versets sensibles relevés', () {
    final annotations = Directory(
      p.join(trouverRacine(Directory.current).path, 'data', 'annotations'),
    );
    for (final dossier in annotations.listSync().whereType<Directory>()) {
      final livre = File(p.join(dossier.path, 'livre.yaml'));
      final retenu = livre.readAsStringSync().contains(
        '\ndans_le_corpus: false',
      );
      final sensibles = File(p.join(dossier.path, 'sensibles.yaml'));
      expect(
        retenu || sensibles.existsSync(),
        isTrue,
        reason: p.basename(dossier.path),
      );
    }
  });
}
