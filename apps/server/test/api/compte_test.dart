@Tags(['db'])
library;

import 'dart:io';

import 'package:serveur/auth/jetons.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/db/magasin.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../auth/cles.dart';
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

  Future<Map<String, Object?>> connecter(Handler api) async => corpsDe(
    await appel(
      api,
      'POST',
      '/v1/auth/google',
      corps: {
        'idToken': idTokenDeTest(
          clePriveePem: clePriveeTest,
          audience: 'client-web-test',
          sub: 'sub-compte',
          email: 'compte@example.com',
        ),
        'plateforme': 'android',
      },
    ),
  );
  Map<String, String> auth(Map<String, Object?> session) => {
    'authorization': 'Bearer ${session['accessToken']}',
  };

  test('l\'identifiant d\'un compte se recalcule, et dépend du secret '
      '(LUM-167)', () {
    final id = identifiantCompte('sub', 'secret');
    expect(id, identifiantCompte('sub', 'secret'));
    expect(id, isNot(identifiantCompte('autre', 'secret')));
    expect(id, isNot(identifiantCompte('sub', 'autre')));
    expect(
      id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-8[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });

  test('un compte perdu avec la base retrouve son identifiant ; ses appareils '
      'voient que tout est à renvoyer', () async {
    Future<Object?> base(Map<String, Object?> session) async => (await corpsDe(
      await appel(
        handler,
        'GET',
        '/v1/evenements?depuis=0',
        entetes: auth(session),
      ),
    ))['base'];
    final avant = await connecter(handler);
    final baseAvant = await base(avant);
    await magasin.supprimerCompte(avant['userId']! as String);
    final apres = await connecter(handler);
    expect(apres['userId'], avant['userId']);
    expect(await base(apres), isNot(baseAvant));
  });

  test('un appareil encore connecté à un compte supprimé est refusé, et '
      'doit se reconnecter (LUM-149)', () async {
    final session = await connecter(handler);
    await magasin.supprimerCompte(session['userId']! as String);
    final envoi = await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: {
        'evenements': [evenementReponse()],
      },
      entetes: auth(session),
    );
    expect(envoi.statusCode, 401);
    final reception = await appel(
      handler,
      'GET',
      '/v1/evenements?depuis=0',
      entetes: auth(session),
    );
    expect(reception.statusCode, 401);
  });

  test(
    'une suppression est notée hors de la base, sinon elle n\'a pas lieu',
    () async {
      final dossier = await Directory.systemTemp.createTemp('suppressions');
      addTearDown(() => dossier.delete(recursive: true));
      Handler api(String chemin) => apiDeTest(
        magasin: magasin,
        google: VerificateurGoogle(
          clePubliquePem: clePubliqueTest,
          audience: 'client-web-test',
        ),
        maintenant: () => DateTime.utc(2026, 12, 25, 10),
        dossierSuppressions: chemin,
      ).handler;
      final session = await connecter(handler);
      final id = session['userId']! as String;

      final refusee = await appel(
        api('${dossier.path}/absent'),
        'DELETE',
        '/v1/compte',
        entetes: auth(session),
      );
      expect(refusee.statusCode, 500);
      expect(await magasin.compterLignes('users', id), 1);

      final faite = await appel(
        api(dossier.path),
        'DELETE',
        '/v1/compte',
        entetes: auth(session),
      );
      expect(faite.statusCode, 200);
      expect(await magasin.compterLignes('users', id), 0);
      final fichier = dossier.listSync().single as File;
      expect(fichier.path, endsWith('lumiere-suppressions-2026-12-25.txt'));
      expect(fichier.readAsStringSync(), '$id 2026-12-25T10:00:00.000Z\n');
    },
  );
}
