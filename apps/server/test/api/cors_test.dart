@Tags(['db'])
library;

import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/db/magasin.dart';
import 'package:test/test.dart';

import '../auth/cles_test.dart';
import '../support.dart';

void main() {
  late MagasinPostgres magasin;

  setUpAll(() async {
    final connexion = await ouvrirPostgres();
    magasin = await magasinMigre(connexion);
    addTearDown(connexion.close);
  });

  test('seule l\'origine autorisée reçoit les en-têtes CORS', () async {
    final handler = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
    ).handler;
    final autorisee = await appel(
      handler,
      'OPTIONS',
      '/v1/sante',
      entetes: {'origin': 'http://localhost:7357'},
    );
    expect(autorisee.statusCode, 200);
    expect(
      autorisee.headers['access-control-allow-origin'],
      'http://localhost:7357',
    );
    expect(autorisee.headers['access-control-allow-credentials'], 'true');

    final autre = await appel(
      handler,
      'GET',
      '/v1/sante',
      entetes: {'origin': 'https://exemple.invalid'},
    );
    expect(autre.headers.containsKey('access-control-allow-origin'), isFalse);
  });
}
