@Tags(['db'])
library;

import 'package:serveur/auth/verificateur_google.dart';
import 'package:test/test.dart';

import '../auth/cles_test.dart';
import '../support.dart';

void main() {
  test('la 61e requête d\'une même adresse est refusée', () async {
    final connexion = await ouvrirPostgres();
    addTearDown(connexion.close);
    final handler = apiDeTest(
      magasin: await magasinMigre(connexion),
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
    ).handler;
    for (var i = 0; i < 60; i++) {
      final reponse = await appel(
        handler,
        'GET',
        '/v1/sante',
        entetes: {'x-forwarded-for': '203.0.113.9'},
      );
      expect(reponse.statusCode, 200, reason: 'requête $i');
    }
    final depassee = await appel(
      handler,
      'GET',
      '/v1/sante',
      entetes: {'x-forwarded-for': '203.0.113.9'},
    );
    expect(depassee.statusCode, 429);
  });
}
