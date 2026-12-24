@Tags(['db'])
library;

import 'package:serveur/auth/cles_google.dart';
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

  Future<Map<String, Object?>> connecter({
    String plateforme = 'android',
  }) async {
    final jeton = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: 'client-web-test',
      sub: 'sub-1',
      email: 'personne@example.com',
    );
    final reponse = await appel(
      handler,
      'POST',
      '/v1/auth/google',
      corps: {'idToken': jeton, 'plateforme': plateforme},
    );
    expect(reponse.statusCode, 200);
    return corpsDe(reponse);
  }

  test('clés de Google illisibles : 503, pas un refus', () async {
    final reponse = await appel(
      apiDeTest(
        magasin: magasin,
        google: VerificateurGoogle.enLigne(
          cles: ClesGoogle(adresse: Uri.parse('http://127.0.0.1:1/certs')),
          audience: 'client-web-test',
        ),
      ).handler,
      'POST',
      '/v1/auth/google',
      corps: {
        'idToken': idTokenDeTest(
          clePriveePem: clePriveeTest,
          audience: 'client-web-test',
          sub: 'sub-1',
          email: 'personne@example.com',
          kid: 'a',
        ),
        'plateforme': 'android',
      },
    );
    expect(reponse.statusCode, 503);
  });

  test(
    'connexion, appel authentifié, rafraîchissement et déconnexion',
    () async {
      final session = await connecter();
      final acces = session['accessToken'] as String;
      final refresh = session['refreshToken'] as String;
      final sante = await appel(
        handler,
        'GET',
        '/v1/evenements?depuis=0',
        entetes: {'authorization': 'Bearer $acces'},
      );
      expect(sante.statusCode, 200);

      final tourne = await appel(
        handler,
        'POST',
        '/v1/auth/rafraichir',
        corps: {'refreshToken': refresh},
      );
      expect(tourne.statusCode, 200);
      final suivant = await corpsDe(tourne);
      expect(suivant['refreshToken'], isNot(refresh));

      final sortie = await appel(
        handler,
        'POST',
        '/v1/auth/deconnexion',
        corps: {'refreshToken': suivant['refreshToken']},
      );
      expect(sortie.statusCode, 200);
      final encore = await appel(
        handler,
        'POST',
        '/v1/auth/rafraichir',
        corps: {'refreshToken': suivant['refreshToken']},
      );
      expect(encore.statusCode, 401);
    },
  );

  test('réutiliser un jeton révoqué révoque la chaîne', () async {
    final session = await connecter();
    final refresh = session['refreshToken'] as String;
    final tourne = await appel(
      handler,
      'POST',
      '/v1/auth/rafraichir',
      corps: {'refreshToken': refresh},
    );
    final suivant = (await corpsDe(tourne))['refreshToken'] as String;
    final rejeu = await appel(
      handler,
      'POST',
      '/v1/auth/rafraichir',
      corps: {'refreshToken': refresh},
    );
    expect(rejeu.statusCode, 401);
    final apres = await appel(
      handler,
      'POST',
      '/v1/auth/rafraichir',
      corps: {'refreshToken': suivant},
    );
    expect(apres.statusCode, 401);
  });

  test('deux rafraîchissements simultanés : un seul réussit', () async {
    final refresh = (await connecter())['refreshToken'] as String;
    final reponses = await Future.wait([
      for (var i = 0; i < 2; i++)
        Future(
          () => appel(
            handler,
            'POST',
            '/v1/auth/rafraichir',
            corps: {'refreshToken': refresh},
          ),
        ),
    ]);
    expect([for (final r in reponses) r.statusCode]..sort(), [200, 401]);
  });

  test('un corps trop gros sans content-length est refusé en route', () async {
    var blocsLus = 0;
    Stream<List<int>> corps() async* {
      for (var i = 0; i < 100; i++) {
        blocsLus++;
        yield List.filled(64 * 1024, 32);
      }
    }

    final reponse = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/v1/auth/google'),
        body: corps(),
      ),
    );
    expect(reponse.statusCode, 413);
    expect(blocsLus, lessThan(20));
  });

  test('un jeton d\'accès expiré est refusé', () async {
    final session = await connecter();
    final device = session['deviceId'] as String;
    final user = session['userId'] as String;
    final expire = emettreAcces(
      userId: user,
      deviceId: device,
      secret: 'secret-de-test-uniquement',
      duree: const Duration(seconds: -5),
    );
    final reponse = await appel(
      handler,
      'GET',
      '/v1/evenements',
      entetes: {'authorization': 'Bearer $expire'},
    );
    expect(reponse.statusCode, 401);
  });

  test('sur le Web le rafraîchissement est un cookie HttpOnly', () async {
    final jeton = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: 'client-web-test',
      sub: 'sub-web',
      email: 'web@example.com',
    );
    final reponse = await appel(
      handler,
      'POST',
      '/v1/auth/google',
      corps: {'idToken': jeton, 'plateforme': 'web'},
    );
    expect(reponse.statusCode, 200);
    final cookie = reponse.headers['set-cookie']!;
    expect(cookie, contains('HttpOnly'));
    expect(cookie, contains('Secure'));
    expect(cookie, contains('SameSite=Strict'));
    final corps = await corpsDe(reponse);
    expect(corps.containsKey('refreshToken'), isFalse);
    final valeur = cookie.split(';').first.split('=').last;
    final tourne = await appel(
      handler,
      'POST',
      '/v1/auth/rafraichir',
      entetes: {'cookie': 'refresh=$valeur'},
    );
    expect(tourne.statusCode, 200);
    expect(tourne.headers['set-cookie'], contains('HttpOnly'));

    final sortie = await appel(
      handler,
      'POST',
      '/v1/auth/deconnexion',
      entetes: {'cookie': 'refresh=$valeur'},
    );
    expect(sortie.statusCode, 200);
    expect(sortie.headers['set-cookie'], contains('Max-Age=0'));
  });

  test('un jeton Google sans adresse vérifiée est refusé', () async {
    final jeton = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: 'client-web-test',
      sub: 'sub-non-verifie',
      email: 'non@example.com',
      emailVerifie: false,
    );
    final reponse = await appel(
      handler,
      'POST',
      '/v1/auth/google',
      corps: {'idToken': jeton, 'plateforme': 'android'},
    );
    expect(reponse.statusCode, 401);
  });

  test(
    'deux premières connexions simultanées du même compte réussissent',
    () async {
      final jeton = idTokenDeTest(
        clePriveePem: clePriveeTest,
        audience: 'client-web-test',
        sub: 'sub-course',
        email: 'course@example.com',
      );
      final reponses = await Future.wait([
        for (var i = 0; i < 2; i++)
          appel(
            handler,
            'POST',
            '/v1/auth/google',
            corps: {'idToken': jeton, 'plateforme': 'android'},
          ),
      ]);
      expect([for (final r in reponses) r.statusCode], [200, 200]);
      final ids = [
        for (final r in reponses) (await corpsDe(r))['userId'] as String,
      ];
      expect(ids.toSet(), hasLength(1));
    },
  );
}
