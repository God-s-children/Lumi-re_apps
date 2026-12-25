// LUM-153 : la discussion écrite d'une salle.
@Tags(['db'])
library;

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

/// Un joueur branché sur le direct, et tout ce qu'il a reçu.
class _Ligne {
  _Ligne(this.socket) {
    socket.listen(
      (brut) => recus.add(jsonDecode(brut as String) as Map),
      onDone: () => fermee = true,
    );
  }

  final WebSocket socket;
  final recus = <Map<Object?, Object?>>[];
  var fermee = false;

  void ecrire(Object? texte) =>
      socket.add(jsonEncode({'type': 'message', 'texte': texte}));

  List<Object?> get messages => [
    for (final m in recus)
      if (m['type'] == 'message') m['texte'],
  ];
  List<Object?> get refus => [
    for (final m in recus)
      if (m['type'] == 'refus') m['erreur'],
  ];
}

void main() {
  late MagasinPostgres magasin;
  late Handler handler;
  late HttpServer serveur;
  final journal = <String>[];

  setUpAll(() async {
    final connexion = await ouvrirPostgres();
    magasin = await magasinMigre(connexion);
    addTearDown(connexion.close);
  });

  setUp(() async {
    await magasin.vider();
    journal.clear();
    handler = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
      signaler: (erreur) => journal.add('$erreur'),
      pauseCloture: const Duration(seconds: 3),
    ).handler;
    serveur = await io.serve(handler, InternetAddress.loopbackIPv4, 0);
  });

  tearDown(() => serveur.close(force: true));

  Future<void> attendre(bool Function() pret, String quoi) async {
    final fin = DateTime.now().add(const Duration(seconds: 5));
    while (!pret()) {
      if (DateTime.now().isAfter(fin)) fail('Jamais arrivé : $quoi');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  Future<Map<String, Object?>> connecter(String prenom) async => corpsDe(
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

  Map<String, String> auth(Map<String, Object?> session) => {
    'authorization': 'Bearer ${session['accessToken']}',
  };

  Future<String> creer(
    Map<String, Object?> hote,
    int places, {
    bool libre = false,
  }) async {
    final reponse = await appel(
      handler,
      'POST',
      '/v1/parties',
      corps: {'livre': 'Mark', 'niveau': 1, 'places': places, 'libre': libre},
      entetes: auth(hote),
    );
    return (await corpsDe(reponse))['code'] as String;
  }

  Future<void> poster(
    Map<String, Object?> session,
    String chemin, [
    Object? corps,
  ]) async {
    final reponse = await appel(
      handler,
      'POST',
      chemin,
      corps: corps,
      entetes: auth(session),
    );
    expect(reponse.statusCode, 200, reason: await reponse.readAsString());
  }

  Future<_Ligne> brancher(Map<String, Object?> session, String code) async {
    final ligne = _Ligne(
      await WebSocket.connect(
        'ws://127.0.0.1:${serveur.port}/v1/parties/$code',
        headers: {...auth(session)},
      ),
    );
    addTearDown(ligne.socket.close);
    await attendre(() => ligne.recus.isNotEmpty, 'la salle');
    return ligne;
  }

  test('lu par les joueurs de la salle, et par personne d\'autre', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final lea = await connecter('Léa');
    final code = await creer(anne, 3);
    await poster(paul, '/v1/parties/$code/rejoindre');
    final autre = await creer(lea, 2);

    final chezAnne = await brancher(anne, code);
    final chezPaul = await brancher(paul, code);
    final chezLea = await brancher(lea, autre);
    chezAnne.ecrire('  Bonjour\nà tous !  ');
    await attendre(() => chezPaul.messages.isNotEmpty, 'le message');
    await attendre(() => chezAnne.messages.isNotEmpty, 'son propre message');

    expect(chezPaul.messages, ['Bonjour à tous !']);
    final recu = chezPaul.recus.last;
    expect(recu, {
      'type': 'message',
      'compteId': anne['userId'],
      'nom': 'Anne',
      'texte': 'Bonjour à tous !',
    });
    expect(chezLea.messages, isEmpty);
    expect('${chezPaul.recus}', isNot(contains('example.com')));

    // Quelqu'un qui n'est pas de la salle ne peut pas y écrire.
    final intruse = _Ligne(
      await WebSocket.connect(
        'ws://127.0.0.1:${serveur.port}/v1/parties/$code',
        headers: {...auth(lea)},
      ),
    )..ecrire('Coucou');
    await attendre(() => intruse.fermee, 'la fermeture');
    expect(chezAnne.messages, hasLength(1));
  });

  test('un joueur parti ne reçoit plus rien', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final code = await creer(anne, 3);
    await poster(paul, '/v1/parties/$code/rejoindre');
    final chezAnne = await brancher(anne, code);
    final chezPaul = await brancher(paul, code);
    await poster(paul, '/v1/parties/$code/quitter');
    await attendre(() => chezPaul.fermee, 'la fermeture');
    chezAnne.ecrire('Il est parti ?');
    await attendre(() => chezAnne.messages.isNotEmpty, 'le message');
    expect(chezPaul.messages, isEmpty);
  });

  test('vide, trop long, onzième dans la minute : refusés', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final code = await creer(anne, 3);
    await poster(paul, '/v1/parties/$code/rejoindre');
    final chezAnne = await brancher(anne, code);
    final chezPaul = await brancher(paul, code);

    for (final (texte, erreur) in [
      ('', 'vide'),
      (' \n\u200b ', 'vide'),
      (null, 'vide'),
      ('é' * (longueurMaxMessage + 1), 'trop_long'),
      ('a' * 5000, 'trop_long'),
    ]) {
      final avant = chezAnne.refus.length;
      chezAnne.ecrire(texte);
      await attendre(() => chezAnne.refus.length > avant, 'le refus');
      expect(chezAnne.refus.last, erreur);
    }
    chezAnne.ecrire('é' * longueurMaxMessage);
    for (var i = 2; i <= 11; i++) {
      chezAnne.ecrire('message $i');
    }
    await attendre(() => chezAnne.refus.contains('debit'), 'le refus');
    await attendre(() => chezPaul.messages.length == 10, 'les dix messages');
    expect(chezAnne.refus.where((e) => e == 'debit'), hasLength(1));
    // Le refus ne regarde que celui qui écrit, et l'autre peut répondre.
    expect(chezPaul.refus, isEmpty);
    chezPaul.ecrire('Et moi');
    await attendre(() => chezAnne.messages.contains('Et moi'), 'la réponse');
  });

  test('fermée pendant la question, ouverte après la correction, jamais '
      'gardée', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final code = await creer(anne, 2);
    await poster(paul, '/v1/parties/$code/rejoindre');
    final chezAnne = await brancher(anne, code);
    final chezPaul = await brancher(paul, code);

    chezAnne.ecrire('C\'est la réponse C');
    await attendre(() => chezAnne.refus.isNotEmpty, 'le refus');
    expect(chezAnne.refus, ['question_en_cours']);

    for (final joueur in [anne, paul]) {
      await poster(joueur, '/v1/parties/$code/reponse', {
        'index': 0,
        'reponse': {'mode': 'choice', 'choice_index': 2},
      });
    }
    chezAnne.ecrire('Bien joué');
    await attendre(() => chezPaul.messages.isNotEmpty, 'le message');
    expect(chezPaul.messages, ['Bien joué']);

    // Après la fin, on se parle encore, mais rien ne reste.
    final salle = (await magasin.salleParCode(code))!;
    await magasin.changerStatut(salle.id, 'terminee');
    chezPaul.ecrire('Merci pour la partie');
    await attendre(() => chezAnne.messages.length == 2, 'le message de fin');
    final retour = await brancher(anne, code);
    expect(retour.messages, isEmpty);
    for (final chemin in ['/v1/parties/$code', '/v1/compte/export']) {
      final lu = await appel(handler, 'GET', chemin, entetes: auth(anne));
      expect(lu.statusCode, 200);
      final corps = await lu.readAsString();
      expect(corps, isNot(contains('Bien joué')));
      expect(corps, isNot(contains('Merci')));
    }
    expect(journal, isEmpty);
  });

  test('une salle annulée ne relaie plus rien', () async {
    final anne = await connecter('Anne');
    final code = await creer(anne, 2);
    final chezAnne = await brancher(anne, code);
    await poster(anne, '/v1/parties/$code/quitter');
    chezAnne.ecrire('Encore là ?');
    await attendre(() => chezAnne.refus.isNotEmpty, 'le refus');
    expect(chezAnne.refus, ['annulee']);
    expect(chezAnne.messages, isEmpty);
  });

  test('pas de discussion dans une partie ouverte à tous', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final code = await creer(anne, 3, libre: true);
    await poster(paul, '/v1/parties/$code/rejoindre');
    final chezAnne = await brancher(anne, code);
    final chezPaul = await brancher(paul, code);

    chezAnne.ecrire('Bonjour');
    await attendre(() => chezAnne.refus.isNotEmpty, 'le refus');
    expect(chezAnne.refus, ['fermee']);
    expect(chezPaul.messages, isEmpty);
  });

  test(
    'une rafale de messages refusés s\'arrête avant la base (LUM-170)',
    () async {
      final anne = await connecter('Anne');
      final code = await creer(anne, 3, libre: true);
      final chezAnne = await brancher(anne, code);
      for (var i = 0; i < 70; i++) {
        chezAnne.ecrire('message $i');
      }
      await attendre(() => chezAnne.refus.length == 70, 'les refus');
      // `fermee` demande de lire la salle, `debit` non.
      expect(chezAnne.refus.where((e) => e == 'fermee'), hasLength(60));
      expect(chezAnne.refus.where((e) => e == 'debit'), hasLength(10));
    },
  );

  test('un blocage en cours de partie coupe les messages entre les deux, '
      'pas ceux des autres', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final lea = await connecter('Léa');
    final code = await creer(anne, 4);
    await poster(paul, '/v1/parties/$code/rejoindre');
    await poster(lea, '/v1/parties/$code/rejoindre');
    final chezAnne = await brancher(anne, code);
    final chezPaul = await brancher(paul, code);
    final chezLea = await brancher(lea, code);
    await poster(anne, '/v1/blocages', {'compte': paul['userId']});

    chezPaul.ecrire('de Paul');
    await attendre(() => chezLea.messages.length == 1, 'chez Léa');
    chezAnne.ecrire('d\'Anne');
    await attendre(() => chezLea.messages.length == 2, 'chez Léa');
    chezLea.ecrire('de Léa');
    await attendre(() => chezAnne.messages.contains('de Léa'), 'chez Anne');
    await attendre(() => chezPaul.messages.contains('de Léa'), 'chez Paul');
    expect(chezAnne.messages, ['d\'Anne', 'de Léa']);
    expect(chezPaul.messages, ['de Paul', 'de Léa']);
    expect(chezPaul.refus, isEmpty, reason: 'le blocage ne se voit pas');
  });
}
