// LUM-008 : écrit packages/domain/test/fixtures/mini_corpus_provisoire.sql,
// le mini-corpus provisoire (Marc 1 à 4), à partir du vrai corpus.
//
// Le texte et les annotations de palier A viennent tels quels de
// build/corpus.sqlite, pour qu'aucun mot ne soit recopié à la main : lancer
// d'abord `dart run corpus_tools build` (il faut data/livres.yaml). Le palier
// B (entités, locuteurs, péricopes, événements) est un petit exemple écrit
// ici ; ses positions sont calculées sur le texte exact.
//
// Usage, depuis packages/corpus_tools :
//   dart run tool/write_mini_corpus_sql.dart
//   dart run tool/build_mini_corpus.dart
import 'dart:io';

import 'package:corpus_tools/corpus/schema.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Version du mini-corpus : elle ne se confond jamais avec un vrai corpus.
const String miniCorpusVersion = 'mini-provisoire-1';

const String _book = 'Mark';
const int _lastChapter = 4;

/// Une péricope par chapitre : titres de section de la Segond 1910.
const List<(String, String, String, String)> _pericopes = [
  ('PER:mark-001', 'Prédication de Jean-Baptiste', 'Mark.1.1', 'Mark.1.8'),
  (
    'PER:mark-009',
    'Jésus de retour à Capernaüm. Guérison d’un paralytique',
    'Mark.2.1',
    'Mark.2.12',
  ),
  ('PER:mark-020', 'Choix des douze apôtres', 'Mark.3.13', 'Mark.3.19'),
  ('PER:mark-036', 'La tempête apaisée', 'Mark.4.35', 'Mark.4.41'),
];

/// Un événement par chapitre, dans l'ordre du récit ; le libellé est une
/// citation exacte du verset clé.
const List<(String, String)> _events = [
  ('Mark.1.9', 'il fut baptisé par Jean dans le Jourdain'),
  ('Mark.2.14', 'Suis-moi. Lévi se leva, et le suivit.'),
  ('Mark.3.14', 'Il en établit douze'),
  ('Mark.4.39', 'Silence! Tais-toi!'),
];

/// Trois entités.
const List<(String, String, String, String)> _entities = [
  ('PERS:jesus', 'PERS', 'Jésus', 'Jésus de Nazareth'),
  ('PERS:jean-baptiste', 'PERS', 'Jean-Baptiste', 'Jean, qui baptisait'),
  ('PERS:levi', 'PERS', 'Lévi', 'Lévi, fils d’Alphée'),
];

/// Quelques mentions : (verset, forme exacte, entité).
const List<(String, String, String)> _mentions = [
  ('Mark.1.9', 'Jésus', 'PERS:jesus'),
  ('Mark.1.9', 'Jean', 'PERS:jean-baptiste'),
  ('Mark.2.14', 'Lévi', 'PERS:levi'),
];

/// Deux locuteurs : (verset, paroles exactes, entité).
const List<(String, String, String)> _speakers = [
  (
    'Mark.1.7',
    'Il vient après moi celui qui est plus puissant que moi, et je ne suis '
        'pas digne de délier, en me baissant, la courroie de ses souliers.',
    'PERS:jean-baptiste',
  ),
  ('Mark.4.39', 'Silence! Tais-toi!', 'PERS:jesus'),
];

void main() {
  final racine = p.normalize(p.join(Directory.current.path, '..', '..'));
  final source = File(p.join(racine, 'build', 'corpus.sqlite'));
  if (!source.existsSync()) {
    stderr.writeln('build/corpus.sqlite manque : lancer `corpus_tools build`.');
    exit(1);
  }
  final db = sqlite3.open(source.path, mode: OpenMode.readOnly);
  final out = StringBuffer()
    ..writeln('-- Mini-corpus provisoire (LUM-008) : Marc 1 à 4.')
    ..writeln(
      '-- Écrit par packages/corpus_tools/tool/write_mini_corpus_sql.dart',
    )
    ..writeln('-- à partir de build/corpus.sqlite : ne pas modifier à la main.')
    ..writeln('-- Il disparaît quand le vrai corpus est branché (LUM-094).')
    ..writeln()
    ..writeln(schemaCorpus.trim())
    ..writeln();
  void insert(String table, List<Object?> values) => out.writeln(
    'INSERT INTO $table VALUES (${values.map(_sql).join(', ')});',
  );

  try {
    // Versets de Marc 1 à 4 et leurs annotations.
    final verses = db.select(
      'SELECT * FROM verses WHERE book_id = ? AND chapter <= ? ORDER BY ord',
      [_book, _lastChapter],
    );
    final texts = {
      for (final v in verses) v['id'] as String: v['text'] as String,
    };
    final ords = {for (final v in verses) v['id'] as String: v['ord'] as int};
    final annotations = db.select(
      'SELECT a.* FROM verse_annotations a JOIN verses v ON v.id = a.verse_id '
      'WHERE v.book_id = ? AND v.chapter <= ? ORDER BY v.ord',
      [_book, _lastChapter],
    );
    // Deux niveaux : les niveaux 1 à 5 du vrai corpus deviennent le niveau
    // 1, les niveaux 6 à 10 le niveau 2 (l'ordre de difficulté est gardé).
    int? level(Object? real) =>
        real == null ? null : ((real as int) <= 5 ? 1 : 2);
    final eligible = annotations.where((a) => a['eligible'] == 1).toList();
    final countByLevel = <int, int>{};
    for (final a in eligible) {
      final l = level(a['level'])!;
      countByLevel[l] = (countByLevel[l] ?? 0) + 1;
    }

    out.writeln('-- Structure biblique');
    for (final t in db.select('SELECT * FROM testaments ORDER BY id')) {
      insert('testaments', t.values);
    }
    final book = db.select('SELECT * FROM books WHERE id = ?', [_book]).single;
    insert(
      'categories',
      db
          .select('SELECT * FROM categories WHERE id = ?', [
            book['category_id'],
          ])
          .single
          .values,
    );
    insert('books', [
      book['id'],
      book['usfm'],
      book['rang'],
      book['nom_court'],
      book['nom_long'],
      book['forme_nominale'],
      book['forme_genitive'],
      book['testament_id'],
      book['category_id'],
      _lastChapter,
      verses.length,
      eligible.length,
      2,
      1, // Palier B présent (exemple ci-dessous).
    ]);
    for (final c in db.select(
      'SELECT * FROM chapters WHERE book_id = ? AND numero <= ? ORDER BY numero',
      [_book, _lastChapter],
    )) {
      insert('chapters', c.values);
    }
    for (final v in verses) {
      final stockee = v['text_norm'];
      insert('verses', [
        v['id'],
        v['ord'],
        v['book_id'],
        v['chapter'],
        v['number'],
        v['text'],
        stockee is String && stockee.isNotEmpty
            ? stockee
            : normaliser(v['text'] as String),
      ]);
    }

    out
      ..writeln()
      ..writeln('-- Palier A (valeurs du vrai corpus, niveaux regroupés en 2)');
    for (final a in annotations) {
      insert('verse_annotations', [
        a['verse_id'],
        a['eligible'],
        a['exclusion_reason'],
        a['maskable_json'],
        a['notoriety'],
        a['difficulty'],
        level(a['level']),
        a['sensitive'],
      ]);
    }
    for (final l in [1, 2]) {
      insert('level_allocation', [_book, l, l, countByLevel[l] ?? 0]);
    }
    // Les noms propres présents dans ces versets.
    final norms = [
      for (final v in verses)
        ' ${v['text_norm'] is String && (v['text_norm'] as String).isNotEmpty ? v['text_norm'] : normaliser(v['text'] as String)} ',
    ];
    for (final n in db.select(
      'SELECT * FROM proper_names ORDER BY forme_norm',
    )) {
      final forme = ' ${n['forme_norm']} ';
      if (norms.any((t) => t.contains(forme))) insert('proper_names', n.values);
    }

    out
      ..writeln()
      ..writeln('-- Palier B (exemple écrit à la main, positions exactes)');
    for (final (id, type, name, description) in _entities) {
      insert('entities', [id, type, name, description]);
    }
    for (final (verseId, form, entityId) in _mentions) {
      final (start, end) = _span(texts, verseId, form);
      insert('mentions', [verseId, start, end, form, entityId]);
    }
    for (final (verseId, words, entityId) in _speakers) {
      final (start, end) = _span(texts, verseId, words);
      insert('speakers', [verseId, start, end, entityId]);
    }
    for (final (i, (verseId, quote)) in _events.indexed) {
      _span(texts, verseId, quote);
      final id = 'EVT:mark-debut-ministere-${i + 1}';
      insert('events', [id, _book, 'debut-ministere', i + 1, quote, verseId]);
      insert('event_verses', [id, verseId]);
    }
    for (final (id, title, first, last) in _pericopes) {
      insert('pericopes', [id, _book, title, ords[first], ords[last]]);
    }

    out
      ..writeln()
      ..writeln('-- Métadonnées');
    for (final m in db.select('SELECT * FROM meta ORDER BY key')) {
      final key = m['key'] as String;
      insert('meta', [
        key,
        switch (key) {
          'corpus_version' || 'allocation_version' => miniCorpusVersion,
          'generated_from' => 'tool/write_mini_corpus_sql.dart (LUM-008)',
          _ => m['value'],
        },
      ]);
    }
  } finally {
    db.close();
  }

  final cible = File(
    p.join(
      racine,
      'packages',
      'domain',
      'test',
      'fixtures',
      'mini_corpus_provisoire.sql',
    ),
  )..createSync(recursive: true);
  cible.writeAsStringSync(out.toString());
  stdout.writeln('${p.relative(cible.path, from: racine)} écrit.');
}

/// Position (début, fin incluse) de [words] dans le texte exact du verset.
(int, int) _span(Map<String, String> texts, String verseId, String words) {
  final start = texts[verseId]?.indexOf(words) ?? -1;
  if (start < 0) throw StateError('« $words » absent de $verseId');
  return (start, start + words.length - 1);
}

/// Une valeur SQL littérale.
String _sql(Object? v) => switch (v) {
  null => 'NULL',
  int() || double() => '$v',
  String() => "'${v.replaceAll("'", "''")}'",
  _ => throw ArgumentError('type non géré : ${v.runtimeType}'),
};
