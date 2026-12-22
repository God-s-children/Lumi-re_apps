// LUM-113, sur un vrai appareil Android : l'application est tuée sans avoir
// fermé la base, alors que l'horloge a changé entre deux réponses. Au
// lancement suivant, chaque réponse validée est là.
//
// Les autres cas (reprise de la série, import, mise à jour du corpus, deux
// onglets) et la liste à vérifier à la main : docs/qualite/robustesse.md.
//
// Lancer : `flutter test integration_test/robustesse_test.dart` avec un
// téléphone ou un émulateur Android branché.
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumiere/data/open_data_layer_native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

JournalEvent reponse(String id, DateTime date) => JournalEvent.answer(
  eventId: id,
  profileId: 'profil-1',
  deviceId: 'appareil-1',
  occurredAt: date,
  corpusVersion: 'v1',
  generatorVersion: 'fake-1',
  seriesId: 's1',
  seriesKind: SeriesKind.discovery,
  bookId: 'Mark',
  level: 1,
  fingerprint: 'f-$id',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: const ['Mark.4.36'],
  status: AnswerStatus.correct,
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Deux dossiers différents : jamais deux connexions sur le même fichier.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('arrêt brutal et horloge modifiée : aucune réponse perdue', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final racine = Directory(
        p.join((await getTemporaryDirectory()).path, 'lum113'),
      );
      if (racine.existsSync()) racine.deleteSync(recursive: true);
      final avant = Directory(p.join(racine.path, 'avant'))
        ..createSync(recursive: true);
      final apres = Directory(p.join(racine.path, 'apres'))..createSync();

      final couche = await openDataLayer(directory: avant);
      // Heure normale, horloge avancée d'un an, puis remise à l'heure.
      await couche.events.append(reponse('1', DateTime.utc(2026, 12, 22, 10)));
      await couche.events.append(reponse('2', DateTime.utc(2027, 12, 22, 10)));
      await couche.events.append(reponse('3', DateTime.utc(2026, 12, 22, 9)));

      // L'état exact du disque à cet instant, base encore ouverte : ce que
      // retrouve une application tuée ici.
      for (final f in avant.listSync().whereType<File>()) {
        f.copySync(p.join(apres.path, p.basename(f.path)));
      }

      final relue = await openDataLayer(directory: apres);
      final evenements = await relue.events.all();
      // Les trois sont là, avec leur date ; le journal se relit par date.
      expect([for (final e in evenements) e.eventId], ['3', '1', '2']);
      expect(evenements.last.occurredAt, DateTime.utc(2027, 12, 22, 10));
      await relue.close();
      await couche.close();
      racine.deleteSync(recursive: true);
    });
  });
}
