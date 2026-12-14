// LUM-091, sur un vrai appareil Android : installer le corpus v1, répondre
// à 3 questions, passer au corpus v2, puis vérifier que les 3 réponses sont
// toujours là.
//
// Lancer : `flutter test integration_test/mise_a_jour_corpus_test.dart`
// avec un téléphone ou un émulateur Android branché.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumiere/data/corpus_installer.dart';
import 'package:lumiere/data/open_data_layer_native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Les assets de l'application, avec le corpus embarqué passé en [version].
class CorpusEnVersion extends CachingAssetBundle {
  CorpusEnVersion(this.corpus, this.version);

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
            // Sans empreinte, le corpus est refusé (SEC-01).
            'sha256': sha256.convert(corpus).toString(),
          }),
        ),
      );
    }
    return rootBundle.load(key);
  }
}

/// Le corpus embarqué de l'application, dont la version devient [version].
Future<Uint8List> corpusEnVersion(Directory dossier, String version) async {
  final data = await rootBundle.load(corpusAsset);
  final f = File(p.join(dossier.path, 'source-$version.sqlite'))
    ..writeAsBytesSync(gunzipCorpus(data.buffer.asUint8List()));
  final db = sqlite3.open(f.path);
  db.execute("UPDATE meta SET value = ? WHERE key = 'corpus_version'", [
    version,
  ]);
  db.close();
  final octets = f.readAsBytesSync();
  f.deleteSync();
  return octets;
}

JournalEvent reponse(int n) => JournalEvent.answer(
  eventId: 'reponse-$n',
  profileId: 'profil-1',
  deviceId: 'appareil-1',
  occurredAt: DateTime.utc(2026, 12, 9, 10, n),
  corpusVersion: 'v1',
  generatorVersion: 'fake-1',
  seriesId: 's1',
  seriesKind: SeriesKind.discovery,
  bookId: 'Mark',
  level: 1,
  fingerprint: 'f$n',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: ['Mark.4.${35 + n}'],
  status: AnswerStatus.correct,
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('le journal survit à la mise à jour du corpus', (tester) async {
    await tester.runAsync(() async {
      final racine = await getTemporaryDirectory();
      final dossier = Directory(p.join(racine.path, 'lum091'));
      if (dossier.existsSync()) dossier.deleteSync(recursive: true);
      dossier.createSync(recursive: true);

      final v1 = await openDataLayer(
        directory: dossier,
        bundle: CorpusEnVersion(await corpusEnVersion(dossier, 'v1'), 'v1'),
      );
      expect((await v1.corpus.manifest()).corpusVersion, 'v1');
      for (var n = 1; n <= 3; n++) {
        await v1.events.append(reponse(n));
      }
      await v1.close();

      final v2 = await openDataLayer(
        directory: dossier,
        bundle: CorpusEnVersion(await corpusEnVersion(dossier, 'v2'), 'v2'),
      );
      expect((await v2.corpus.manifest()).corpusVersion, 'v2');
      expect((await v2.events.all()).map((e) => e.eventId), [
        'reponse-1',
        'reponse-2',
        'reponse-3',
      ]);
      expect((await v2.corpus.book('Mark'))!.shortName, 'Marc');
      await v2.close();
      dossier.deleteSync(recursive: true);
    });
  });
}
