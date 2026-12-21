@Tags(['db'])
library;

import 'package:serveur/auth/verificateur_google.dart';
import 'package:test/test.dart';

import '../auth/cles_test.dart';
import '../support.dart';

void main() {
  test('GET /v1/sante répond ok quand la base répond', () async {
    final connexion = await ouvrirPostgres();
    addTearDown(connexion.close);
    final magasin = await magasinMigre(connexion);
    final handler = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
    ).handler;
    final reponse = await appel(handler, 'GET', '/v1/sante');
    expect(reponse.statusCode, 200);
    final corps = await corpsDe(reponse);
    expect(corps['ok'], isTrue);
    expect(corps['version'], 'test');
  });
}
