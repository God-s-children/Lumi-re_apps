// LUM-041 : construit packages/domain/test/fixtures/mini_corpus.sqlite
// (Marc 1 à 4) via le vrai pipeline du palier A (éligibilité → allocation →
// construction). Remplace le mini-corpus provisoire écrit à la main (LUM-008).
//
// Usage, depuis packages/corpus_tools :
//   dart run tool/build_fixture_mini_corpus.dart
import 'dart:io';

import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/corpus/construction.dart';
import 'package:corpus_tools/corpus/livres.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  final racine = _racine(Directory.current);
  final data = p.join(racine.path, 'data');
  final livres = lireLivres(File(p.join(data, 'livres.yaml')));
  final mark = livres.where((l) => l.id == 'Mark').toList();
  if (mark.length != 1) {
    stderr.writeln('data/livres.yaml doit contenir Mark.');
    exitCode = 1;
    return;
  }

  stdout.writeln('Calcul du palier A…');
  final palier = PalierA.calculer(data).reduire(livre: 'Mark', maxChapitre: 4);
  final sortie = File(
    p.join(
      racine.path,
      'packages',
      'domain',
      'test',
      'fixtures',
      'mini_corpus.sqlite',
    ),
  );
  stdout.writeln('Construction de ${sortie.path}…');
  final manifeste = construireCorpus(
    palier: palier,
    livres: mark,
    versionCorpus: lireVersionCorpus(data),
    empreinte: empreinteSources(data),
    sortie: sortie,
  );

  // Métadonnée distincte pour la fixture de test.
  final db = sqlite3.open(sortie.path);
  try {
    db.execute(
      "INSERT OR REPLACE INTO meta VALUES ('fixture', 'lum-041-mark-1-4')",
    );
    db.execute('VACUUM;');
  } finally {
    db.close();
  }

  stdout.writeln(
    'Fixture ${manifeste.versionCorpus} : ${manifeste.versets} versets, '
    '${manifeste.eligibles} éligibles, '
    '${sortie.lengthSync()} octets.',
  );
}

Directory _racine(Directory depuis) {
  var d = depuis.absolute;
  while (true) {
    if (Directory(p.join(d.path, 'data')).existsSync() &&
        File(p.join(d.path, 'pubspec.yaml')).existsSync()) {
      return d;
    }
    final parent = d.parent;
    if (parent.path == d.path) {
      throw StateError('Racine du dépôt introuvable depuis ${depuis.path}');
    }
    d = parent;
  }
}
