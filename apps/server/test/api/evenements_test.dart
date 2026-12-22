@Tags(['db'])
library;

import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/db/magasin.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../auth/cles.dart';
import '../support.dart';

void main() {
  late MagasinPostgres magasin;
  late Handler handler;
  final signales = <Object>[];

  setUpAll(() async {
    final connexion = await ouvrirPostgres();
    magasin = await magasinMigre(connexion);
    addTearDown(connexion.close);
  });

  setUp(() async {
    await magasin.vider();
    signales.clear();
    handler = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
      signaler: signales.add,
    ).handler;
  });

  Future<String> acces(String sub) async {
    final jeton = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: 'client-web-test',
      sub: sub,
      email: '$sub@example.com',
    );
    final reponse = await appel(
      handler,
      'POST',
      '/v1/auth/google',
      corps: {'idToken': jeton, 'plateforme': 'android'},
    );
    expect(reponse.statusCode, 200);
    return (await corpsDe(reponse))['accessToken'] as String;
  }

  String identifiant(int n) =>
      '00000000-0000-4000-8000-${n.toRadixString(16).padLeft(12, '0')}';

  test('deux envois du même lot ne créent pas de doublon', () async {
    final jeton = await acces('alice');
    final lot = {
      'evenements': [evenementReponse(id: identifiant(1))],
    };
    final entetes = {'authorization': 'Bearer $jeton'};
    final premier = await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: lot,
      entetes: entetes,
    );
    final second = await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: lot,
      entetes: entetes,
    );
    expect((await corpsDe(premier))['acceptes'], 1);
    expect((await corpsDe(second))['ignores'], 1);
    final page = await corpsDe(
      await appel(handler, 'GET', '/v1/evenements?depuis=0', entetes: entetes),
    );
    expect((page['evenements'] as List), hasLength(1));
  });

  test('la pagination de 1 200 événements n\'a ni trou ni doublon', () async {
    final jeton = await acces('alice');
    final entetes = {'authorization': 'Bearer $jeton'};
    final tous = [
      for (var i = 1; i <= 1200; i++) evenementReponse(id: identifiant(i)),
    ];
    for (var debut = 0; debut < tous.length; debut += 500) {
      final fin = debut + 500 > tous.length ? tous.length : debut + 500;
      final reponse = await appel(
        handler,
        'POST',
        '/v1/evenements',
        corps: {'evenements': tous.sublist(debut, fin)},
        entetes: entetes,
      );
      expect(reponse.statusCode, 200);
    }
    final vus = <String>[];
    var depuis = 0;
    var pages = 0;
    while (true) {
      pages++;
      final page = await corpsDe(
        await appel(
          handler,
          'GET',
          '/v1/evenements?depuis=$depuis&limite=500',
          entetes: entetes,
        ),
      );
      final liste = page['evenements'] as List;
      vus.addAll([for (final e in liste) (e as Map)['event_id'] as String]);
      depuis = page['prochainSeq'] as int;
      if (page['encore'] != true) break;
    }
    expect(pages, 3);
    expect(vus, hasLength(1200));
    expect(vus.toSet(), hasLength(1200));
  });

  test('un utilisateur ne lit pas les événements d\'un autre', () async {
    final alice = await acces('alice');
    final bob = await acces('bob');
    await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: {
        'evenements': [evenementReponse(id: identifiant(1))],
      },
      entetes: {'authorization': 'Bearer $alice'},
    );
    final page = await corpsDe(
      await appel(
        handler,
        'GET',
        '/v1/evenements?depuis=0',
        entetes: {'authorization': 'Bearer $bob'},
      ),
    );
    expect(page['evenements'], isEmpty);
  });

  test('un event_id déjà pris par un autre compte est un conflit', () async {
    final alice = await acces('alice');
    final bob = await acces('bob');
    final lot = {
      'evenements': [evenementReponse(id: identifiant(7))],
    };
    await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: lot,
      entetes: {'authorization': 'Bearer $alice'},
    );
    final reponse = await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: lot,
      entetes: {'authorization': 'Bearer $bob'},
    );
    expect(reponse.statusCode, 409);
    final conflit = await corpsDe(reponse);
    expect(conflit['conflits'], 1);
    expect(conflit['acceptes'], 0);
    expect(conflit['idsEnConflit'], [identifiant(7)]);
    expect(signales, isNotEmpty);
  });

  test(
    'un lot mixte enregistre le reste et nomme les identifiants refusés',
    () async {
      final alice = await acces('alice');
      final bob = await acces('bob');
      await appel(
        handler,
        'POST',
        '/v1/evenements',
        corps: {
          'evenements': [evenementReponse(id: identifiant(7))],
        },
        entetes: {'authorization': 'Bearer $alice'},
      );
      final reponse = await appel(
        handler,
        'POST',
        '/v1/evenements',
        corps: {
          'evenements': [
            evenementReponse(id: identifiant(7)),
            evenementReponse(id: identifiant(8)),
          ],
        },
        entetes: {'authorization': 'Bearer $bob'},
      );
      expect(reponse.statusCode, 409);
      final conflit = await corpsDe(reponse);
      expect(conflit['acceptes'], 1);
      expect(conflit['idsEnConflit'], [identifiant(7)]);
      final page = await corpsDe(
        await appel(
          handler,
          'GET',
          '/v1/evenements?depuis=0',
          entetes: {'authorization': 'Bearer $bob'},
        ),
      );
      expect(
        [for (final e in page['evenements'] as List) (e as Map)['event_id']],
        [identifiant(8)],
      );
    },
  );

  test('un lot de plus de 500 événements est refusé', () async {
    final jeton = await acces('alice');
    final reponse = await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: {'evenements': List.filled(501, <String, Object?>{})},
      entetes: {'authorization': 'Bearer $jeton'},
    );
    expect(reponse.statusCode, 413);
  });

  test('une date trop future est refusée', () async {
    final jeton = await acces('alice');
    final reponse = await appel(
      handler,
      'POST',
      '/v1/evenements',
      corps: {
        'evenements': [
          evenementReponse(
            quand: DateTime.now().toUtc().add(const Duration(days: 3)),
          ),
        ],
      },
      entetes: {'authorization': 'Bearer $jeton'},
    );
    expect(reponse.statusCode, 400);
  });
}
