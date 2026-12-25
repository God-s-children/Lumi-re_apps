// Échantillon de questions à trous sur tout le corpus (#229).
//
// Usage, depuis packages/domain :
//   fvm dart run tool/echantillon_quiz.dart [sortie.csv]
//
// Lit `build/corpus.sqlite` (corpus_tools build) et écrit, par défaut,
// `build/echantillon_quiz.csv` : 3 séries de découverte par niveau de
// chaque livre, questions à trous seulement. Les mesures se font ensuite
// sur ce fichier (voir la PR #229).
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../test/support/sqlite3_reader.dart';

const int seriesParNiveau = 3;

void main(List<String> args) async {
  final racine = _racine(Directory.current);
  final base = p.join(racine.path, 'build', 'corpus.sqlite');
  if (!File(base).existsSync()) {
    stderr.writeln('Introuvable : $base (lancer corpus_tools build).');
    exit(1);
  }
  final sortie = args.isNotEmpty
      ? File(args.first)
      : File(p.join(racine.path, 'build', 'echantillon_quiz.csv'));

  final db = sqlite3.open(base, mode: OpenMode.readOnly);
  final corpus = SqlCorpusRepository(
    Sqlite3Reader(db),
    checksum: 'echantillon',
  );
  final gen = DiscoverySeriesGenerator(corpus);
  final lignes = <String>[
    'livre;niveau;ligne;patron;verset;passage;reponse;choix;contexte',
  ];
  try {
    for (final book in await corpus.books()) {
      for (final a in await corpus.levelAllocations(book.id)) {
        if (a.verseCount == 0) continue;
        for (var i = 0; i < seriesParNiveau; i++) {
          final series = await gen.buildSeries(
            SeriesRequest(
              seriesId: 'echantillon-${book.id}-${a.level}-$i',
              profileId: 'echantillon',
              bookId: book.id,
              level: a.level,
              kind: SeriesKind.discovery,
              index: i,
            ),
          );
          if (series == null) continue;
          for (final q in series.questions) {
            if (!q.patternId.hasBlanks) continue;
            lignes.add(_ligne(book.id, a.level, q));
          }
        }
      }
      stdout.writeln('${book.id} : ${lignes.length - 1} questions');
    }
  } finally {
    db.close();
  }
  sortie.writeAsStringSync('\uFEFF${lignes.join('\n')}\n');
  stdout.writeln('${lignes.length - 1} questions écrites dans ${sortie.path}');
}

String _ligne(String livre, int niveau, Question q) {
  final passage = [
    for (final s in q.passage)
      switch (s) {
        TextSegment(:final text) => text,
        BlankSegment() => '____',
      },
  ].join();
  final key = q.answerKey;
  final (reponse, choix) = switch (key) {
    ChoiceAnswerKey(:final choices, :final correctIndex) => (
      choices[correctIndex].label,
      [for (final c in choices) c.label].join(' | '),
    ),
    TypingAnswerKey(:final blanks) => (
      [for (final b in blanks) b.acceptedForms.first].join(' … '),
      '',
    ),
    _ => ('', ''),
  };
  return [
    livre,
    '$niveau',
    '${q.gridRow}',
    q.patternId.name,
    q.passageVerseId ?? '',
    passage,
    reponse,
    choix,
    q.contextVerseIds.join(' '),
  ].map(_csv).join(';');
}

String _csv(String v) => v.contains(';') || v.contains('"') || v.contains('\n')
    ? '"${v.replaceAll('"', '""')}"'
    : v;

Directory _racine(Directory d) {
  var cur = d.absolute;
  while (true) {
    if (File(p.join(cur.path, 'data', 'VERSION')).existsSync()) return cur;
    final parent = cur.parent;
    if (parent.path == cur.path) return d;
    cur = parent;
  }
}
