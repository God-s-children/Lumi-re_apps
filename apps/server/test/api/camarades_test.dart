@Tags(['db'])
library;

import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/db/magasin.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../auth/cles.dart';
import '../support.dart';

typedef _Joueur = ({String id, Map<String, String> entetes});

void main() {
  late MagasinPostgres magasin;
  late Handler handler;
  var maintenant = DateTime.utc(2026, 12, 24, 12);
  late _Joueur anne;
  late _Joueur paul;

  setUpAll(() async {
    final connexion = await ouvrirPostgres();
    magasin = await magasinMigre(connexion);
    addTearDown(connexion.close);
  });

  Future<_Joueur> connecter(String prenom) async {
    final session = await corpsDe(
      await appel(
        handler,
        'POST',
        '/v1/auth/google',
        corps: {
          'idToken': idTokenDeTest(
            clePriveePem: clePriveeTest,
            audience: 'client-web-test',
            sub: prenom,
            email: '$prenom@example.com',
            givenName: prenom,
          ),
          'plateforme': 'android',
        },
      ),
    );
    return (
      id: session['userId']! as String,
      entetes: {'authorization': 'Bearer ${session['accessToken']}'},
    );
  }

  setUp(() async {
    await magasin.vider();
    maintenant = DateTime.utc(2026, 12, 24, 12);
    handler = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
      maintenant: () => maintenant,
    ).handler;
    anne = await connecter('Anne');
    paul = await connecter('Paul');
  });

  /// Le statut et le corps d'un appel fait par [qui].
  Future<(int, Map<String, Object?>)> faire(
    _Joueur qui,
    String methode,
    String chemin, [
    Object? corps,
  ]) async {
    final reponse = await appel(
      handler,
      methode,
      chemin,
      corps: corps,
      entetes: qui.entetes,
    );
    return (reponse.statusCode, await corpsDe(reponse));
  }

  Future<(int, Map<String, Object?>)> demander(_Joueur de, _Joueur a) =>
      faire(de, 'POST', '/v1/camarades', {'compte': a.id});

  Future<List<Object?>> liste(_Joueur qui, String nom) async {
    final (statut, corps) = await faire(qui, 'GET', '/v1/camarades');
    expect(statut, 200);
    expect('$corps', isNot(contains('@')), reason: 'aucun courriel');
    return corps[nom]! as List;
  }

  Future<String> creer(_Joueur hote) async {
    final (statut, corps) = await faire(hote, 'POST', '/v1/parties', {
      'livre': 'Mark',
      'niveau': 1,
      'places': 3,
    });
    expect(statut, 200, reason: '$corps');
    return corps['code']! as String;
  }

  Future<void> devenirCamarades() async {
    await demander(anne, paul);
    expect((await demander(paul, anne)).$2['statut'], 'accepte');
  }

  test('il faut l\'accord des deux pour devenir camarades', () async {
    expect((await demander(anne, paul)).$2['statut'], 'demande');
    expect((await demander(anne, paul)).$2['statut'], 'demande');
    expect(await liste(anne, 'camarades'), isEmpty);
    expect(await liste(anne, 'envoyees'), hasLength(1));
    expect(await liste(paul, 'recues'), [
      {'compteId': anne.id, 'nom': 'Anne'},
    ]);

    // Celui qui demande ne peut pas accepter à la place de l'autre.
    expect(
      (await faire(anne, 'POST', '/v1/camarades/${paul.id}/accepter')).$1,
      404,
    );
    expect(
      (await faire(paul, 'POST', '/v1/camarades/${anne.id}/accepter')).$1,
      200,
    );
    expect(await liste(anne, 'camarades'), [
      {'compteId': paul.id, 'nom': 'Paul'},
    ]);
    expect(await liste(paul, 'camarades'), hasLength(1));
    // Redemander ne défait rien.
    expect((await demander(anne, paul)).$2['statut'], 'accepte');

    await faire(anne, 'DELETE', '/v1/camarades/${paul.id}');
    expect(await liste(paul, 'camarades'), isEmpty);
  });

  test('deux demandes croisées valent un accord', devenirCamarades);

  test('refuser efface la demande, mais pas un camarade', () async {
    final refus = '/v1/camarades/${anne.id}/refuser';
    await demander(anne, paul);
    expect((await faire(paul, 'POST', refus)).$1, 200);
    expect(await liste(anne, 'envoyees'), isEmpty);
    expect((await faire(paul, 'POST', refus)).$1, 404);

    await devenirCamarades();
    expect((await faire(paul, 'POST', refus)).$1, 404);
    expect(await liste(paul, 'camarades'), hasLength(1));
  });

  test('refuse soi-même, un inconnu et un identifiant illisible', () async {
    final (soi, corps) = await demander(anne, anne);
    expect((soi, corps['erreur']), (400, 'soi_meme'));
    expect(
      (await faire(anne, 'POST', '/v1/camarades', {
        'compte': '00000000-0000-4000-8000-000000000000',
      })).$1,
      404,
    );
    expect(
      (await faire(anne, 'POST', '/v1/blocages', {'compte': 'paul'})).$1,
      400,
    );
    expect((await appel(handler, 'GET', '/v1/camarades')).statusCode, 401);
  });

  test('bloquer sépare les deux comptes, dans les deux sens', () async {
    await devenirCamarades();
    final avant = await creer(anne);
    await faire(anne, 'POST', '/v1/parties/$avant/inviter', {
      'compte': paul.id,
    });
    await faire(paul, 'POST', '/v1/blocages', {'compte': anne.id});

    expect(await liste(anne, 'camarades'), isEmpty);
    expect(await liste(paul, 'bloques'), [
      {'compteId': anne.id, 'nom': 'Anne'},
    ]);
    expect(await liste(anne, 'bloques'), isEmpty);
    expect(
      (await faire(paul, 'GET', '/v1/invitations')).$2['invitations'],
      isEmpty,
    );
    for (final (de, a) in [(anne, paul), (paul, anne)]) {
      final (statut, corps) = await demander(de, a);
      expect((statut, corps['erreur']), (409, 'bloque'));
      final (salle, refus) = await faire(
        a,
        'POST',
        '/v1/parties/${await creer(de)}/rejoindre',
      );
      expect((salle, refus['erreur']), (409, 'bloque'));
    }

    // Anne ne peut pas lever le blocage de Paul.
    await faire(anne, 'DELETE', '/v1/blocages/${paul.id}');
    expect((await demander(anne, paul)).$1, 409);
    await faire(paul, 'DELETE', '/v1/blocages/${anne.id}');
    expect(await liste(paul, 'camarades'), isEmpty);
    expect((await demander(anne, paul)).$2['statut'], 'demande');
  });

  test('une invitation mène à la salle tant qu\'elle attend', () async {
    final code = await creer(anne);
    final inviter = '/v1/parties/$code/inviter';
    Future<Object?> invitations() async =>
        (await faire(paul, 'GET', '/v1/invitations')).$2['invitations'];

    // Seulement un camarade, et seulement depuis la salle.
    expect((await faire(anne, 'POST', inviter, {'compte': paul.id})).$1, 403);
    await devenirCamarades();
    expect((await faire(paul, 'POST', inviter, {'compte': anne.id})).$1, 403);
    for (var fois = 0; fois < 2; fois++) {
      expect((await faire(anne, 'POST', inviter, {'compte': paul.id})).$1, 200);
    }
    expect(await invitations(), [
      {'code': code, 'livre': 'Mark', 'niveau': 1, 'de': 'Anne'},
    ]);

    final heure = maintenant;
    maintenant = heure.add(const Duration(minutes: 31));
    expect(await invitations(), isEmpty, reason: 'le code a expiré');
    maintenant = heure;
    expect((await faire(paul, 'POST', '/v1/parties/$code/rejoindre')).$1, 200);
    await faire(anne, 'POST', '/v1/parties/$code/quitter');
    expect(await invitations(), isEmpty, reason: 'la salle est annulée');
  });

  test(
    'l\'export donne les prénoms, la suppression efface les liens',
    () async {
      await devenirCamarades();
      final (_, export) = await faire(anne, 'GET', '/v1/compte/export');
      expect(export['camarades'], ['Paul']);

      final marc = await connecter('Marc');
      await faire(paul, 'POST', '/v1/blocages', {'compte': marc.id});
      await faire(paul, 'DELETE', '/v1/compte');
      expect(await liste(anne, 'camarades'), isEmpty);
    },
  );
}
