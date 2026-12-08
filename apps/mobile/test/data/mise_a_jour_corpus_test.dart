// LUM-091, critère d'acceptation : mettre à jour l'application avec un
// nouveau corpus conserve tout le journal. Corpus v1, 3 réponses, passage au
// corpus v2, puis vérification que les 3 réponses sont toujours là.
//
// Même scénario que integration_test/mise_a_jour_corpus_test.dart, ici sur
// la VM, avec la vraie couche de données (Drift, SQLite natif).
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/corpus_installer.dart';
import 'package:lumiere/data/open_data_layer_native.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Des assets en mémoire : le corpus et son manifeste.
class CorpusBundle extends CachingAssetBundle {
  CorpusBundle(this.corpus, this.version);

  final Uint8List corpus;
  final String version;

  @override
  Future<ByteData> load(String key) async {
    if (key == corpusAsset) return ByteData.sublistView(corpus);
    if (key == corpusManifestAsset) {
      return ByteData.sublistView(
        utf8.encode(
          jsonEncode({
            'corpus_version': version,
            'sha256': sha256.convert(corpus).toString(),
          }),
        ),
      );
    }
    throw StateError('asset inconnu : $key');
  }
}

/// Une copie du mini-corpus dont la version est [version].
Uint8List corpusEnVersion(String version) {
  final dossier = Directory.systemTemp.createTempSync('corpus');
  try {
    final f = File(p.join('assets', 'corpus', 'corpus.sqlite'))
        .copySync(p.join(dossier.path, 'c.sqlite'));
    final db = sqlite3.open(f.path);
    db.execute("UPDATE meta SET value = ? WHERE key = 'corpus_version'", [
      version,
    ]);
    db.close();
    return f.readAsBytesSync();
  } finally {
    dossier.deleteSync(recursive: true);
  }
}

JournalEvent reponse(int n, String verset) => JournalEvent.answer(
  eventId: 'reponse-$n',
  profileId: 'profil-1',
  deviceId: 'appareil-1',
  occurredAt: DateTime.utc(2026, 12, 9, 10, n),
  corpusVersion: 'mini-provisoire-1',
  generatorVersion: 'fake-1',
  seriesId: 's1',
  seriesKind: SeriesKind.discovery,
  bookId: 'Mark',
  level: 1,
  fingerprint: 'f$n',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: [verset],
  status: AnswerStatus.correct,
);

void main() {
  late Directory dossier;
  setUp(() => dossier = Directory.systemTemp.createTempSync('lumiere'));
  tearDown(() => dossier.deleteSync(recursive: true));

  test('le journal survit au passage du corpus v1 au corpus v2', () async {
    // Corpus v1 : l'utilisateur répond à 3 questions.
    final v1 = await openDataLayer(
      directory: dossier,
      bundle: CorpusBundle(corpusEnVersion('v1'), 'v1'),
    );
    expect((await v1.corpus.manifest()).corpusVersion, 'v1');
    for (var n = 1; n <= 3; n++) {
      await v1.events.append(reponse(n, 'Mark.4.${35 + n}'));
    }
    await v1.close();

    // Mise à jour de l'application : corpus v2.
    final v2 = await openDataLayer(
      directory: dossier,
      bundle: CorpusBundle(corpusEnVersion('v2'), 'v2'),
    );
    addTearDown(v2.close);
    expect((await v2.corpus.manifest()).corpusVersion, 'v2');
    final journal = await v2.events.all();
    expect(journal.map((e) => e.eventId), [
      'reponse-1',
      'reponse-2',
      'reponse-3',
    ]);
    // Les versets vus le restent (PROG-11).
    expect(projectJournal(journal).book('Mark').seen, hasLength(3));
    // Un seul corpus sur le disque, le nouveau.
    expect(
      Directory(p.join(dossier.path, 'corpus'))
          .listSync()
          .map((f) => p.basename(f.path)),
      ['corpus-v2.sqlite'],
    );
  });

  test('le corpus se lit par CorpusRepository, en lecture seule', () async {
    final donnees = await openDataLayer(
      directory: dossier,
      bundle: CorpusBundle(corpusEnVersion('v1'), 'v1'),
    );
    addTearDown(donnees.close);
    final marc = (await donnees.corpus.book('Mark'))!;
    expect(marc.shortName, 'Marc');
    expect(
      (await donnees.corpus.verse('Mark.4.39'))!.text,
      startsWith('S’étant réveillé, il menaça le vent'),
    );
    expect(await donnees.corpus.levelAnnotations('Mark', 1), isNotEmpty);
  });

  test('toute écriture dans le corpus est refusée', () async {
    final copie = File(p.join(dossier.path, 'corpus.sqlite'))
      ..writeAsBytesSync(corpusEnVersion('v1'));
    final corpus = openCorpusDatabase(copie);
    addTearDown(corpus.close);
    expect(
      await corpus.customSelect('SELECT COUNT(*) AS n FROM verses').getSingle(),
      isA<Object>(),
    );
    await expectLater(
      corpus.customStatement('DELETE FROM verses'),
      throwsA(anything),
    );
    final n = await corpus
        .customSelect('SELECT COUNT(*) AS n FROM verses')
        .getSingle();
    expect(n.data['n'], 149);
  });
}
