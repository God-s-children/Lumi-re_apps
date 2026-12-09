// LUM-092, dans Chrome : le corpus se lit, et le journal survit à la
// fermeture et à la réouverture des bases (ce que fait un rechargement de
// la page).
//
// Lancer, avec chromedriver démarré sur le port 4444 :
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/web_persistance_test.dart -d chrome
// Vérifié à la main avec une version compilée et Chrome sans fenêtre : voir
// la section Web du README.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumiere/data/open_data_layer.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('le journal survit à la réouverture des bases', (tester) async {
    await tester.runAsync(() async {
      final premier = await openDataLayer();
      expect((await premier.corpus.book('Mark'))!.shortName, 'Marc');
      final avant = (await premier.events.all()).length;
      await premier.events.append(
        JournalEvent.encouragementShown(
          eventId: newEventId(),
          profileId: 'test',
          deviceId: 'chrome',
          occurredAt: DateTime.now().toUtc(),
          corpusVersion: 'test',
          generatorVersion: 'test',
          messageId: 'test',
          trigger: EncouragementTrigger.questionCorrect,
        ),
      );
      await premier.close();

      final second = await openDataLayer();
      expect(await second.events.all(), hasLength(avant + 1));
      expect(
        (await second.corpus.verse('Mark.4.39'))!.text,
        startsWith('S’étant réveillé'),
      );
      await second.close();
    });
  });
}
