import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lumiere/sync/client_api.dart';
import 'package:lumiere/sync/service_sync.dart';
import 'package:lumiere/sync/session_compte.dart';

void main() {
  test('un envoi refusé (401) demande un rafraîchissement', () {
    expect(() => lireEnvoi(401, ''), throwsA(isA<SyncNonAutorise>()));
  });

  test(
    'un 409 rend les identifiants refusés, sans le prendre pour une panne',
    () {
      final reponse = lireEnvoi(
        409,
        '{"dernierSeq":4,"idsEnConflit":["a"],"acceptes":1}',
      );
      expect(reponse.dernierSeq, 4);
      expect(reponse.idsEnConflit, ['a']);
    },
  );

  test('un 409 sans liste d\'identifiants reste un échec d\'envoi', () {
    expect(
      () => lireEnvoi(409, '{"dernierSeq":4,"conflits":1}'),
      throwsA(isA<StateError>()),
    );
  });

  test('un lot refusé pour son contenu (400, 413) n\'est pas une panne', () {
    expect(() => lireEnvoi(400, ''), throwsA(isA<SyncLotRefuse>()));
    expect(() => lireEnvoi(413, ''), throwsA(isA<SyncLotRefuse>()));
    expect(() => lireEnvoi(503, ''), throwsA(isA<StateError>()));
  });

  test('un 400 donne les événements que le serveur nomme', () {
    Matcher refuse(List<String> ids) =>
        throwsA(isA<SyncLotRefuse>().having((e) => e.ids, 'ids', ids));
    expect(
      () => lireEnvoi(400, '{"erreur":"evenement","idsRefuses":["a","b"]}'),
      refuse(['a', 'b']),
    );
    expect(() => lireEnvoi(400, '{"idsRefuses":[]}'), refuse([]));
    expect(() => lireEnvoi(413, '<html>'), refuse([]));
  });

  test('une page d\'événements est lue', () {
    final page = lirePage(
      200,
      '{"evenements":[{"event_id":"a"}],"prochainSeq":3,"encore":false,'
      '"base":"b"}',
    );
    expect(page.prochainSeq, 3);
    expect(page.base, 'b');
    expect(page.encore, isFalse);
    expect(page.evenements.single['event_id'], 'a');
  });

  group('suppression du compte', () {
    late SessionCompte session;
    setUp(
      () => session = const SessionCompte(
        compteId: 'compte',
        accessToken: 'expire',
        refreshToken: 'r1',
      ),
    );

    ClientApi client(Future<http.Response> Function(http.Request) serveur) =>
        ClientApi(
          session: () => session,
          enregistrer: (suivante) async => session = suivante,
          httpClient: MockClient(serveur),
          base: 'https://api.exemple',
        );

    test(
      'un jeton d\'accès expiré est rafraîchi, puis le compte part',
      () async {
        final suppression = await client((requete) async {
          if (requete.url.path == '/v1/auth/rafraichir') {
            return http.Response(
              '{"accessToken":"neuf","refreshToken":"r2"}',
              200,
            );
          }
          final valable = requete.headers['authorization'] == 'Bearer neuf';
          return http.Response('{}', valable ? 200 : 401);
        }).supprimerCompte();
        expect(suppression, isTrue);
        expect(session.refreshToken, 'r2');
      },
    );

    test(
      'un refus du serveur n\'est jamais pris pour une suppression',
      () async {
        final api = client((_) async => http.Response('{}', 500));
        expect(await api.supprimerCompte(), isFalse);
      },
    );

    test(
      'déconnecté pendant le rafraîchissement : aucun jeton ne revient',
      () async {
        final api = client((_) async {
          session = SessionCompte.deconnecte;
          return http.Response(
            '{"accessToken":"neuf","refreshToken":"r2"}',
            200,
          );
        });
        expect(await api.rafraichir(), isFalse);
        expect(session.refreshToken, isEmpty);
      },
    );
  });

  // Sur le Web, le jeton est dans un cookie : l'application n'en a aucun.
  test('jeton dans un cookie : la session se rafraîchit et se ferme', () async {
    var session = const SessionCompte(compteId: 'compte', accessToken: 'vieux');
    final appels = <String>[];
    ClientApi client({required bool parCookie}) => ClientApi(
      session: () => session,
      enregistrer: (suivante) async => session = suivante,
      httpClient: MockClient((requete) async {
        appels.add(requete.url.path);
        return http.Response('{"accessToken":"neuf"}', 200);
      }),
      base: 'https://api.exemple',
      parCookie: parCookie,
    );
    expect(await client(parCookie: true).rafraichir(), isTrue);
    expect(session.accessToken, 'neuf');
    await client(parCookie: true).fermerSession('');
    expect(appels, ['/v1/auth/rafraichir', '/v1/auth/deconnexion']);

    // Ailleurs, sans jeton, il n'y a rien à demander au serveur.
    await client(parCookie: false).fermerSession('');
    expect(await client(parCookie: false).rafraichir(), isFalse);
    expect(appels, hasLength(2));
    expect(session.accessToken, isEmpty);
  });

  group('rafraîchissement du jeton', () {
    late SessionCompte session;
    setUp(
      () => session = const SessionCompte(
        compteId: 'compte',
        accessToken: 'expire',
        refreshToken: 'r1',
        dernierSeq: 7,
        synchronises: {'a'},
        indicateur: 'Synchronisé',
      ),
    );

    ClientApi client(Future<http.Response> Function(http.Request) serveur) =>
        ClientApi(
          session: () => session,
          enregistrer: (suivante) async => session = suivante,
          httpClient: MockClient(serveur),
          base: 'https://api.exemple',
        );

    test('refusé par le serveur : déconnecté, sans rien oublier', () async {
      final api = client((_) async => http.Response('{}', 401));
      expect(await api.rafraichir(), isFalse);
      expect(session.connecte, isFalse);
      expect(session.indicateur, 'Non connecté');
      expect(session.compteId, 'compte');
      expect(session.dernierSeq, 7);
      expect(session.synchronises, {'a'});
    });

    test('serveur en panne : la session reste ouverte', () async {
      final api = client((_) async => http.Response('', 503));
      await expectLater(api.rafraichir(), throwsStateError);
      expect(session.connecte, isTrue);
      expect(session.refreshToken, 'r1');
    });

    test('deux demandes en même temps, même de deux clients : un seul appel, '
        'car le serveur révoque un jeton présenté deux fois', () async {
      var appels = 0;
      Future<http.Response> serveur(http.Request requete) async {
        appels++;
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return http.Response('{"accessToken":"neuf","refreshToken":"r2"}', 200);
      }

      expect(
        await Future.wait([
          client(serveur).rafraichir(),
          client(serveur).rafraichir(),
        ]),
        [true, true],
      );
      expect(appels, 1);
      expect(session.refreshToken, 'r2');
      expect(await client(serveur).rafraichir(), isTrue);
      expect(appels, 2, reason: 'une fois fini, on peut recommencer');
    });
  });
}
