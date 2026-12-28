// LUM-053 : GEN-10 sur les plus grands livres du corpus embarqué.
//
// Le livre d'essai de `generateur_perf_test.dart` a 40 versets : il ne montre
// pas une lenteur qui grandit avec le livre.
@TestOn('vm')
@Tags(['perf'])
library;

import 'dart:io';

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/sqlite3_reader.dart';
import '../support/vitesse_machine.dart';

void main() {
  late Directory dossier;
  late Database db;
  late SqlCorpusRepository corpus;

  setUpAll(() {
    dossier = Directory.systemTemp.createTempSync('lumiere-perf');
    final base = File(p.join(dossier.path, 'corpus.sqlite'));
    final archive = File(
      p.joinAll([
        ...['..', '..', 'apps', 'mobile'],
        ...['assets', 'corpus', 'corpus.sqlite.gz'],
      ]),
    );
    base.writeAsBytesSync(gzip.decode(archive.readAsBytesSync()));
    db = sqlite3.open(base.path, mode: OpenMode.readOnly);
    corpus = SqlCorpusRepository(Sqlite3Reader(db));
  });

  tearDownAll(() {
    db.close();
    dossier.deleteSync(recursive: true);
  });

  // Marc est le livre annoté : lui seul a les questions « qui » et
  // « vrai ou faux ».
  for (final livre in ['Mark', 'Gen', 'Ps', 'Jer', 'Isa', 'Ezek']) {
    test('$livre : série < 300 ms, question < 50 ms (moyenne)', () async {
      final instantane = await _instantane(corpus, livre);
      final temoins = <int>[];
      var pireSerie = 0;
      var pireQuestion = 0.0;
      for (final niveau in await instantane.levelAllocations(livre)) {
        // Comme dans l'application, un générateur neuf à chaque série. On
        // garde le meilleur de trois passages : le ramasse-miettes et les
        // autres programmes ne comptent pas.
        SeriesPerfSample? meilleur;
        for (var essai = 0; essai < 3; essai++) {
          temoins.add(mesurerTemoin());
          final mesure = await measureSeriesGeneration(
            DiscoverySeriesGenerator(instantane),
            SeriesRequest(
              seriesId: 'perf',
              profileId: 'perf',
              bookId: livre,
              level: niveau.level,
              kind: SeriesKind.discovery,
              index: 0,
            ),
          );
          expect(mesure, isNotNull, reason: 'niveau ${niveau.level}');
          if (meilleur == null ||
              mesure!.elapsedMicros < meilleur.elapsedMicros) {
            meilleur = mesure;
          }
        }
        if (meilleur!.elapsedMicros > pireSerie) {
          pireSerie = meilleur.elapsedMicros;
        }
        if (meilleur.perQuestionMicros > pireQuestion) {
          pireQuestion = meilleur.perQuestionMicros;
        }
      }
      // Un ordinateur ralenti (fréquence basse, autres programmes) allonge
      // aussi le calcul témoin : la limite suit. Dans la CI, elle est fixe.
      final temoin = mediane(temoins);
      final lenteur = lenteurMachine(temoin);
      // ignore: avoid_print
      print(
        'perf $livre : pire série=${(pireSerie / 1000).toStringAsFixed(1)} ms, '
        'pire moy/question=${(pireQuestion / 1000).toStringAsFixed(2)} ms, '
        'témoin=${(temoin / 1000).toStringAsFixed(1)} ms, '
        'limites x${lenteur.toStringAsFixed(1)}',
      );
      expect(pireSerie, lessThanOrEqualTo(maxSeriesGenerationMicros * lenteur));
      expect(
        pireQuestion,
        lessThanOrEqualTo(maxQuestionGenerationMicros * lenteur),
      );
    });
  }
}

/// Le livre en mémoire, comme l'application le donne au générateur.
Future<InMemoryCorpus> _instantane(CorpusRepository c, String livre) async {
  final chapters = await c.chapters(livre);
  final verses = [
    for (final ch in chapters) ...await c.chapterVerses(livre, ch.number),
  ];
  return InMemoryCorpus(
    manifest: await c.manifest(),
    books: [(await c.book(livre))!],
    chapters: chapters,
    verses: verses,
    annotations: [for (final v in verses) ?await c.annotation(v.id)],
    levelAllocations: await c.levelAllocations(livre),
    entities: await c.entities(livre),
    mentions: await c.mentions(livre),
    speakers: await c.speakers(livre),
    storyEvents: await c.storyEvents(livre),
    pericopes: await c.pericopes(livre),
    properNames: await c.properNames(),
    preparedQuestions: await c.preparedQuestions(livre),
  );
}
