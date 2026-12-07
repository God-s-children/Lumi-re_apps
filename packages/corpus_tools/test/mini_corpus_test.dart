// LUM-008 : les versets du mini-corpus provisoire sont exactement ceux de la
// Segond 1910 (texte affiché et texte normalisé).
import 'dart:io';

import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  test('Marc 1 à 4 : texte identique à la source USFM', () {
    final data = p.normalize(
      p.join(Directory.current.path, '..', '..', 'data'),
    );
    final source = {
      for (final v in lireVersetsCorpus(data))
        if (RegExp(r'^Mark\.[1-4]\.').hasMatch(v.id))
          v.id: (v.texte, v.texteNormalise),
    };
    final db = sqlite3.open(
      p.join(
        '..',
        'domain',
        'test',
        'fixtures',
        'mini_corpus_provisoire.sqlite',
      ),
      mode: OpenMode.readOnly,
    );
    addTearDown(db.close);
    final mini = {
      for (final r in db.select('SELECT id, text, text_norm FROM verses'))
        r['id'] as String: (r['text'] as String, r['text_norm'] as String),
    };
    expect(mini, source);
  });
}
