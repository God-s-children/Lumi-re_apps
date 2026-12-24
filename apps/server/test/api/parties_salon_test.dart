@Tags(['db'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/db/magasin.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:test/test.dart';

import '../auth/cles.dart';
import '../support.dart';

void main() {
  late MagasinPostgres magasin;
  late Handler handler;
  var maintenant = DateTime.utc(2026, 12, 22, 12);

  setUpAll(() async {
    final connexion = await ouvrirPostgres();
    magasin = await magasinMigre(connexion);
    addTearDown(connexion.close);
  });

  setUp(() async {
    await magasin.vider();
    maintenant = DateTime.utc(2026, 12, 22, 12);
    handler = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
      maintenant: () => maintenant,
    ).handler;
  });

  Future<Map<String, Object?>> connecter(String sub, String prenom) async {
    final jeton = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: 'client-web-test',
      sub: sub,
      email: '$sub@example.com',
      givenName: prenom,
    );
    final reponse = await appel(
      handler,
      'POST',
      '/v1/auth/google',
      corps: {'idToken': jeton, 'plateforme': 'android'},
    );
    expect(reponse.statusCode, 200);
    return corpsDe(reponse);
  }

  Map<String, String> auth(Map<String, Object?> session) => {
    'authorization': 'Bearer ${session['accessToken']}',
  };

  Future<Map<String, Object?>> creer(
    Map<String, Object?> session, {
    int places = 2,
    String livre = 'Mark',
    int niveau = 1,
  }) async {
    final reponse = await appel(
      handler,
      'POST',
      '/v1/parties',
      corps: {'livre': livre, 'niveau': niveau, 'places': places},
      entetes: auth(session),
    );
    final corps = await corpsDe(reponse);
    expect(reponse.statusCode, 200, reason: '$corps');
    return corps;
  }

  test(
    'crée une salle à 2, 3 et 4 places avec un code de l\'alphabet',
    () async {
      for (final places in [2, 3, 4]) {
        final hote = await connecter('hote-$places', 'Anne');
        final creee = await creer(hote, places: places);
        final code = creee['code'] as String;
        expect(code, hasLength(6));
        expect(creee['places'], places);
        for (final lettre in code.split('')) {
          expect(alphabetCode.contains(lettre), isTrue, reason: lettre);
        }
        expect('$creee', isNot(contains('@')));
      }
    },
  );

  test('refuse 1 et 5 places, et un livre trop court', () async {
    final hote = await connecter('refus', 'Paul');
    for (final places in [1, 5]) {
      final reponse = await appel(
        handler,
        'POST',
        '/v1/parties',
        corps: {'livre': 'Mark', 'niveau': 1, 'places': places},
        entetes: auth(hote),
      );
      expect(reponse.statusCode, 400);
      expect((await corpsDe(reponse))['erreur'], 'places');
    }
    final court = await appel(
      handler,
      'POST',
      '/v1/parties',
      corps: {'livre': 'Obad', 'niveau': 2, 'places': 2},
      entetes: auth(hote),
    );
    expect(court.statusCode, 400);
    expect((await corpsDe(court))['erreur'], 'livre_insuffisant');
    final encore = await magasin.codesOuverts();
    expect(encore, isEmpty);
  });

  test(
    'la salle attend, puis passe en cours quand elle est complète',
    () async {
      final hote = await connecter('h1', 'Anne');
      final invite = await connecter('i1', 'Paul');
      final creee = await creer(hote);
      final code = creee['code'] as String;

      final attente = await corpsDe(
        await appel(handler, 'GET', '/v1/parties/$code', entetes: auth(hote)),
      );
      expect(attente['statut'], 'attente');
      expect(attente['presents'], hasLength(1));
      expect((attente['presents'] as List).first, containsPair('nom', 'Anne'));
      expect('$attente', isNot(contains('example.com')));

      final rejoint = await corpsDe(
        await appel(
          handler,
          'POST',
          '/v1/parties/$code/rejoindre',
          entetes: auth(invite),
        ),
      );
      expect(rejoint['statut'], 'enCours');
      expect(rejoint['presents'], hasLength(2));
      expect('$rejoint', isNot(contains('@')));
    },
  );

  test('rejoindre deux fois ne crée pas deux places', () async {
    final hote = await connecter('h2', 'Anne');
    final invite = await connecter('i2', 'Paul');
    final code = (await creer(hote, places: 3))['code'] as String;
    final premier = await appel(
      handler,
      'POST',
      '/v1/parties/$code/rejoindre',
      entetes: auth(invite),
    );
    expect(premier.statusCode, 200);
    final second = await corpsDe(
      await appel(
        handler,
        'POST',
        '/v1/parties/$code/rejoindre',
        entetes: auth(invite),
      ),
    );
    expect(second['presents'], hasLength(2));
    expect(second['statut'], 'attente');
  });

  test(
    'une salle pleine, un code expiré et une salle annulée sont refusés',
    () async {
      final hote = await connecter('h3', 'Anne');
      final a = await connecter('a3', 'Paul');
      final b = await connecter('b3', 'Léa');
      final code = (await creer(hote))['code'] as String;
      expect(
        (await appel(
          handler,
          'POST',
          '/v1/parties/$code/rejoindre',
          entetes: auth(a),
        )).statusCode,
        200,
      );
      final pleine = await appel(
        handler,
        'POST',
        '/v1/parties/$code/rejoindre',
        entetes: auth(b),
      );
      expect(pleine.statusCode, 409);

      final autre = await connecter('h4', 'Marc');
      final codeExpire = (await creer(autre))['code'] as String;
      maintenant = maintenant.add(const Duration(minutes: 31));
      final expire = await appel(
        handler,
        'POST',
        '/v1/parties/$codeExpire/rejoindre',
        entetes: auth(b),
      );
      expect(expire.statusCode, 410);
      expect((await corpsDe(expire))['erreur'], 'expiree');

      maintenant = DateTime.utc(2026, 12, 22, 12);
      final hoteAnnule = await connecter('h5', 'Noé');
      final invite = await connecter('i5', 'Ruth');
      final codeAnnule = (await creer(hoteAnnule, places: 3))['code'] as String;
      await appel(
        handler,
        'POST',
        '/v1/parties/$codeAnnule/rejoindre',
        entetes: auth(invite),
      );
      final annule = await appel(
        handler,
        'POST',
        '/v1/parties/$codeAnnule/quitter',
        entetes: auth(hoteAnnule),
      );
      expect(annule.statusCode, 200);
      final vu = await corpsDe(
        await appel(
          handler,
          'GET',
          '/v1/parties/$codeAnnule',
          entetes: auth(invite),
        ),
      );
      expect(vu['statut'], 'annulee');
      final tard = await connecter('t5', 'Job');
      final refus = await appel(
        handler,
        'POST',
        '/v1/parties/$codeAnnule/rejoindre',
        entetes: auth(tard),
      );
      expect(refus.statusCode, 409);
      expect((await corpsDe(refus))['erreur'], 'annulee');
    },
  );

  test('l\'hôte baisse les places jusqu\'aux présents', () async {
    final hote = await connecter('h6', 'Anne');
    final invite = await connecter('i6', 'Paul');
    final code = (await creer(hote, places: 4))['code'] as String;
    await appel(
      handler,
      'POST',
      '/v1/parties/$code/rejoindre',
      entetes: auth(invite),
    );
    final tropBas = await appel(
      handler,
      'POST',
      '/v1/parties/$code/places',
      corps: {'places': 1},
      entetes: auth(hote),
    );
    expect(tropBas.statusCode, 400);
    final baisse = await corpsDe(
      await appel(
        handler,
        'POST',
        '/v1/parties/$code/places',
        corps: {'places': 2},
        entetes: auth(hote),
      ),
    );
    expect(baisse['places'], 2);
    expect(baisse['statut'], 'enCours');
  });

  test('un compte ne lit pas une salle dont il n\'est pas membre', () async {
    final hote = await connecter('h7', 'Anne');
    final autre = await connecter('x7', 'Paul');
    final code = (await creer(hote, places: 3))['code'] as String;
    final lecture = await appel(
      handler,
      'GET',
      '/v1/parties/$code',
      entetes: auth(autre),
    );
    expect(lecture.statusCode, 403);
    final inconnu = await appel(
      handler,
      'POST',
      '/v1/parties/ZZZZZZ/rejoindre',
      entetes: auth(autre),
    );
    expect(inconnu.statusCode, 404);
  });

  Future<void> attendre(bool Function() pret) async {
    final fin = DateTime.now().add(const Duration(seconds: 5));
    while (!pret()) {
      if (DateTime.now().isAfter(fin)) {
        fail('Le message du salon n\'est pas arrivé.');
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  test('le direct envoie la liste des présents', () async {
    final hote = await connecter('h8', 'Anne');
    final invite = await connecter('i8', 'Paul');
    final code = (await creer(hote, places: 3))['code'] as String;
    final serveur = await io.serve(handler, InternetAddress.loopbackIPv4, 0);
    addTearDown(() => serveur.close(force: true));
    final socket = await WebSocket.connect(
      'ws://127.0.0.1:${serveur.port}/v1/parties/$code',
      headers: {'authorization': 'Bearer ${hote['accessToken']}'},
    );
    addTearDown(socket.close);
    final messages = <Map<String, Object?>>[];
    final assez = Completer<void>();
    final abonnement = socket.listen((brut) {
      messages.add(
        Map<String, Object?>.from(jsonDecode(brut as String) as Map),
      );
      if (messages.length >= 2 && !assez.isCompleted) assez.complete();
    });
    addTearDown(abonnement.cancel);
    await attendre(() => messages.isNotEmpty);
    expect(messages.first['type'], 'salle');
    expect((messages.first['salle'] as Map)['presents'], hasLength(1));

    await appel(
      handler,
      'POST',
      '/v1/parties/$code/rejoindre',
      entetes: auth(invite),
    );
    await assez.future.timeout(const Duration(seconds: 5));
    expect((messages[1]['salle'] as Map)['presents'], hasLength(2));
    expect('$messages', isNot(contains('example.com')));
  });

  test('une partie ouverte à tous se trouve et se rejoint sans code', () async {
    final hote = await connecter('h11', 'Anne');
    final paul = await connecter('p11', 'Paul');
    final lea = await connecter('l11', 'Léa');
    Future<Response> ouvrir(Object? libre) => appel(
      handler,
      'POST',
      '/v1/parties',
      corps: {'livre': 'Mark', 'niveau': 2, 'places': 3, 'libre': libre},
      entetes: auth(hote),
    );
    Future<List<Object?>> liste({Map<String, Object?>? pour}) async {
      final reponse = await appel(
        handler,
        'GET',
        '/v1/parties/libres',
        entetes: auth(pour ?? paul),
      );
      expect(reponse.statusCode, 200);
      return (await corpsDe(reponse))['parties']! as List;
    }

    expect((await ouvrir('oui')).statusCode, 400);
    final privee = (await creer(hote, places: 3))['code'] as String;
    final code = (await corpsDe(await ouvrir(true)))['code'] as String;
    expect(await liste(), isEmpty, reason: 'l\'hôte n\'est pas là');

    final serveur = await io.serve(handler, InternetAddress.loopbackIPv4, 0);
    addTearDown(() => serveur.close(force: true));
    Future<WebSocket> entrer(String salle) async {
      final socket = await WebSocket.connect(
        'ws://127.0.0.1:${serveur.port}/v1/parties/$salle',
        headers: {'authorization': 'Bearer ${hote['accessToken']}'},
      );
      addTearDown(socket.close);
      var entre = false;
      socket.listen((_) => entre = true);
      await attendre(() => entre);
      return socket;
    }

    await entrer(privee);
    final socket = await entrer(code);
    // Seule la partie ouverte est montrée, et sans aucun prénom.
    expect(await liste(), [
      {'code': code, 'livre': 'Mark', 'niveau': 2, 'places': 3, 'joueurs': 1},
    ]);

    // Un blocage, dans un sens ou dans l'autre, cache la partie (LUM-155).
    for (final (qui, autre) in [(hote, lea), (lea, hote)]) {
      final corps = {'compte': autre['userId']};
      await appel(
        handler,
        'POST',
        '/v1/blocages',
        corps: corps,
        entetes: auth(qui),
      );
      expect(await liste(pour: lea), isEmpty);
      expect(await liste(), hasLength(1));
      await appel(
        handler,
        'DELETE',
        '/v1/blocages/${autre['userId']}',
        entetes: auth(qui),
      );
      expect(await liste(pour: lea), hasLength(1));
    }

    final rejoint = await corpsDe(
      await appel(
        handler,
        'POST',
        '/v1/parties/$code/rejoindre',
        entetes: auth(paul),
      ),
    );
    expect(rejoint['libre'], isTrue);
    expect((await liste()).single, containsPair('joueurs', 2));

    final heure = maintenant;
    maintenant = heure.add(const Duration(minutes: 31));
    expect(await liste(), isEmpty, reason: 'la salle a expiré');
    maintenant = heure;

    // L'hôte s'en va : la salle disparaît, puis revient avec lui.
    await socket.close();
    for (var essai = 0; essai < 25 && (await liste()).isNotEmpty; essai++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(await liste(), isEmpty);
    await entrer(code);
    expect(await liste(), hasLength(1));

    await appel(
      handler,
      'POST',
      '/v1/parties/$code/rejoindre',
      entetes: auth(lea),
    );
    expect(await liste(), isEmpty, reason: 'la salle est pleine');
  });

  test('la liste des parties ouvertes demande un compte', () async {
    final reponse = await appel(handler, 'GET', '/v1/parties/libres');
    expect(reponse.statusCode, 401);
  });

  test('deux arrivées simultanées ne dépassent pas les places', () async {
    final hote = await connecter('h9', 'Anne');
    final paul = await connecter('p9', 'Paul');
    final lea = await connecter('l9', 'Léa');
    final code = (await creer(hote, places: 2))['code'] as String;
    final reponses = await Future.wait([
      appel(
        handler,
        'POST',
        '/v1/parties/$code/rejoindre',
        entetes: auth(paul),
      ),
      appel(handler, 'POST', '/v1/parties/$code/rejoindre', entetes: auth(lea)),
    ]);
    final codes = reponses.map((reponse) => reponse.statusCode).toList()
      ..sort();
    expect(codes, [200, 409]);
    final salle = await appel(
      handler,
      'GET',
      '/v1/parties/$code',
      entetes: auth(hote),
    );
    expect((await corpsDe(salle))['presents'], hasLength(2));
  });

  test('le direct accepte le jeton dans le premier message', () async {
    final hote = await connecter('h10', 'Anne');
    final code = (await creer(hote))['code'] as String;
    final serveur = await io.serve(handler, InternetAddress.loopbackIPv4, 0);
    addTearDown(() => serveur.close(force: true));
    final socket = await WebSocket.connect(
      'ws://127.0.0.1:${serveur.port}/v1/parties/$code',
    );
    addTearDown(socket.close);
    final messages = <Map<String, Object?>>[];
    final abonnement = socket.listen((brut) {
      messages.add(
        Map<String, Object?>.from(jsonDecode(brut as String) as Map),
      );
    });
    addTearDown(abonnement.cancel);
    socket.add(jsonEncode({'type': 'auth', 'acces': hote['accessToken']}));
    await attendre(() => messages.isNotEmpty);
    expect(messages.first['type'], 'salle');
    expect('$messages', isNot(contains(hote['accessToken'])));
  });
}
