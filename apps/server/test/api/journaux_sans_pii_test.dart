@Tags(['db'])
library;

import 'package:serveur/api/api.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:test/test.dart';

import '../auth/cles_test.dart';
import '../support.dart';

void main() {
  test('ni le jeton ni le courriel n\'apparaissent dans le journal', () async {
    final connexion = await ouvrirPostgres();
    addTearDown(connexion.close);
    final journal = JournalApi();
    final handler = apiDeTest(
      magasin: await magasinMigre(connexion),
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
      journal: journal,
    ).handler;
    const courriel = 'secret-personne@example.com';
    final jeton = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: 'client-web-test',
      sub: 'sub-journal',
      email: courriel,
    );
    final reponse = await appel(
      handler,
      'POST',
      '/v1/auth/google',
      corps: {'idToken': jeton, 'plateforme': 'android'},
    );
    final acces = (await corpsDe(reponse))['accessToken'] as String;
    await appel(
      handler,
      'GET',
      '/v1/evenements',
      entetes: {'authorization': 'Bearer $acces'},
    );
    final texte = journal.lignes.join('\n');
    expect(texte, isNot(contains(courriel)));
    expect(texte, isNot(contains(jeton)));
    expect(texte, isNot(contains(acces)));
  });
}
