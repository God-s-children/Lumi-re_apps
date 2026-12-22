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

  test('une page d\'événements est lue', () {
    final page = lirePage(
      200,
      '{"evenements":[{"event_id":"a"}],"prochainSeq":3,"encore":false}',
    );
    expect(page.prochainSeq, 3);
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
}
