@Tags(['db'])
library;

import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/db/magasin.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../auth/cles_test.dart';
import '../support.dart';

void main() {
  late MagasinPostgres magasin;
  late Handler handler;

  setUpAll(() async {
    final connexion = await ouvrirPostgres();
    magasin = await magasinMigre(connexion);
    addTearDown(connexion.close);
  });

  setUp(() async {
    await magasin.vider();
    handler = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
    ).handler;
  });

  test(
    'l\'export contient les événements, puis la suppression vide les tables',
    () async {
      final jetonGoogle = idTokenDeTest(
        clePriveePem: clePriveeTest,
        audience: 'client-web-test',
        sub: 'sub-compte',
        email: 'compte@example.com',
      );
      final session = await corpsDe(
        await appel(
          handler,
          'POST',
          '/v1/auth/google',
          corps: {'idToken': jetonGoogle, 'plateforme': 'android'},
        ),
      );
      final acces = session['accessToken'] as String;
      final userId = session['userId'] as String;
      final entetes = {'authorization': 'Bearer $acces'};
      await appel(
        handler,
        'POST',
        '/v1/evenements',
        corps: {
          'evenements': [
            evenementReponse(id: '00000000-0000-4000-8000-000000000009'),
          ],
        },
        entetes: entetes,
      );
      final export = await corpsDe(
        await appel(handler, 'GET', '/v1/compte/export', entetes: entetes),
      );
      expect(export['evenements'], hasLength(1));
      expect((export['utilisateur'] as Map)['email'], 'compte@example.com');

      final suppression = await appel(
        handler,
        'DELETE',
        '/v1/compte',
        entetes: entetes,
      );
      expect(suppression.statusCode, 200);
      expect(await magasin.compterLignes('users', userId), 0);
      expect(await magasin.compterLignes('devices', userId), 0);
      expect(await magasin.compterLignes('refresh_tokens', userId), 0);
      expect(await magasin.compterLignes('events', userId), 0);
    },
  );
}
