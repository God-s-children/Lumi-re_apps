// LUM-154 : la mise en relation des voix. Le serveur ne reçoit jamais de son.
@Tags(['db'])
library;

import 'dart:convert';
import 'dart:io';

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

  void relier(String type, Object? a, [Object? donnees = const {'sdp': 'x'}]) =>
      socket.add(jsonEncode({'type': type, 'a': a, 'donnees': donnees}));

  List<Map<Object?, Object?>> de(String type) => [
    for (final m in recus)
      if (m['type'] == type) m,
  ];
  List<Object?> get refus => [
    for (final m in recus)
      if (m['type'] == 'voix_refus') m['erreur'],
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

  test(
    'offre, réponse et candidat vont au joueur visé, et à lui seul',
    () async {
      final anne = await connecter('Anne');
      final paul = await connecter('Paul');
      final lea = await connecter('Léa');
      final max = await connecter('Max');
      final code = await creer(anne, 4);
      await poster(paul, '/v1/parties/$code/rejoindre');
      await poster(lea, '/v1/parties/$code/rejoindre');
      final autre = await creer(max, 2);
      final chezAnne = await brancher(anne, code);
      final chezPaul = await brancher(paul, code);
      final chezLea = await brancher(lea, code);
      final chezMax = await brancher(max, autre);

      // Une vraie description fait plus que la limite d'un message écrit.
      final longue = {'sdp': 'v=0 ${'a' * 6000}'};
      chezAnne.relier('offre', paul['userId'], longue);
      await attendre(() => chezPaul.de('offre').isNotEmpty, 'l\'offre');
      expect(chezPaul.de('offre').single, {
        'type': 'offre',
        'de': anne['userId'],
        'donnees': longue,
      });
      chezPaul
        ..relier('reponse', anne['userId'])
        ..relier('candidat', anne['userId'], {'candidate': 'c'});
      await attendre(() => chezAnne.de('candidat').isNotEmpty, 'le candidat');
      expect(chezAnne.de('reponse').single['de'], paul['userId']);

      // Ni la voisine de salle, ni l'autre salle.
      chezMax.relier('offre', anne['userId']);
      await attendre(() => chezMax.refus.isNotEmpty, 'le refus');
      expect(chezMax.refus, ['absent']);
      for (final type in ['offre', 'reponse', 'candidat']) {
        expect(chezLea.de(type), isEmpty);
        expect(chezMax.de(type), isEmpty);
      }
      expect(chezAnne.de('offre'), isEmpty);
    },
  );

  test('le départ et le canal perdu coupent la voix chez les autres', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final lea = await connecter('Léa');
    final code = await creer(anne, 4);
    await poster(paul, '/v1/parties/$code/rejoindre');
    await poster(lea, '/v1/parties/$code/rejoindre');
    final chezAnne = await brancher(anne, code);
    await brancher(paul, code);
    final lea1 = await brancher(lea, code);
    final lea2 = await brancher(lea, code);

    await poster(paul, '/v1/parties/$code/quitter');
    await attendre(() => chezAnne.de('voix_finie').isNotEmpty, 'le départ');
    expect(chezAnne.de('voix_finie').single['compteId'], paul['userId']);

    // Léa est branchée deux fois : seule la dernière fermeture compte.
    await lea1.socket.close();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(chezAnne.de('voix_finie'), hasLength(1));
    await lea2.socket.close();
    await attendre(() => chezAnne.de('voix_finie').length == 2, 'la coupure');
    expect(chezAnne.de('voix_finie').last['compteId'], lea['userId']);
  });

  test('pendant une question : pas de nouvelle offre, mais une liaison '
      'commencée finit de s\'établir', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final code = await creer(anne, 2);
    await poster(paul, '/v1/parties/$code/rejoindre');
    final chezAnne = await brancher(anne, code);
    final chezPaul = await brancher(paul, code);

    chezAnne.relier('offre', paul['userId']);
    await attendre(() => chezAnne.refus.isNotEmpty, 'le refus');
    expect(chezAnne.refus, ['question_en_cours']);
    chezAnne.relier('candidat', paul['userId']);
    await attendre(() => chezPaul.de('candidat').isNotEmpty, 'le candidat');
    expect(chezPaul.de('offre'), isEmpty);
  });

  test('jamais entre inconnus, ni avec un joueur bloqué', () async {
    final anne = await connecter('Anne');
    final paul = await connecter('Paul');
    final ouverte = await creer(anne, 3, libre: true);
    await poster(paul, '/v1/parties/$ouverte/rejoindre');
    final chezAnne = await brancher(anne, ouverte);
    final chezPaul = await brancher(paul, ouverte);
    chezAnne.relier('offre', paul['userId']);
    await attendre(() => chezAnne.refus.isNotEmpty, 'le refus');
    expect(chezAnne.refus, ['fermee']);
    expect(chezPaul.de('offre'), isEmpty);

    final privee = await creer(anne, 3);
    await poster(paul, '/v1/parties/$privee/rejoindre');
    final anne2 = await brancher(anne, privee);
    final paul2 = await brancher(paul, privee);
    await poster(anne, '/v1/blocages', {'compte': paul['userId']});
    paul2.relier('offre', anne['userId']);
    anne2.relier('candidat', paul['userId']);
    await attendre(() => paul2.refus.isNotEmpty, 'le refus');
    await attendre(() => anne2.refus.isNotEmpty, 'le refus');
    expect(paul2.refus, ['absent'], reason: 'le blocage ne se voit pas');
    expect(anne2.de('offre'), isEmpty);
    expect(paul2.de('candidat'), isEmpty);
  });

  test(
    'demande incomplète, à soi-même ou trop grosse : rien ne passe',
    () async {
      final anne = await connecter('Anne');
      final paul = await connecter('Paul');
      final code = await creer(anne, 3);
      await poster(paul, '/v1/parties/$code/rejoindre');
      final chezAnne = await brancher(anne, code);
      final chezPaul = await brancher(paul, code);
      chezAnne
        ..relier('offre', paul['userId'], 'a' * 20000)
        ..relier('offre', null)
        ..relier('offre', anne['userId'])
        ..relier('offre', paul['userId'], 'texte');
      await attendre(() => chezAnne.refus.length == 3, 'les refus');
      expect(chezAnne.refus.toSet(), {'requete'});
      expect(chezPaul.de('offre'), isEmpty);
    },
  );

  test(
    'rien n\'est écrit en base, et aucune table ne peut garder de son',
    () async {
      final anne = await connecter('Anne');
      final paul = await connecter('Paul');
      final code = await creer(anne, 3);
      await poster(paul, '/v1/parties/$code/rejoindre');
      final chezAnne = await brancher(anne, code);
      final chezPaul = await brancher(paul, code);
      chezAnne.relier('offre', paul['userId'], {'sdp': 'marque-voix-unique'});
      await attendre(() => chezPaul.de('offre').isNotEmpty, 'l\'offre');

      final connexion = await ouvrirPostgres();
      addTearDown(connexion.close);
      final colonnes = [
        for (final l in await connexion.execute(
          'SELECT table_name, column_name, data_type '
          "FROM information_schema.columns WHERE table_schema = 'public'",
        ))
          l.toColumnMap(),
      ];
      expect(colonnes, isNotEmpty);
      for (final c in colonnes) {
        // La seule colonne binaire : l'empreinte des jetons de connexion.
        if (c['column_name'] == 'token_hash') continue;
        expect(c['data_type'], isNot('bytea'), reason: '$c');
        expect(
          '${c['column_name']}',
          isNot(matches(RegExp('audio|voix|son_|message'))),
          reason: '$c',
        );
      }
      for (final table in {for (final c in colonnes) '${c['table_name']}'}) {
        final trouve = await connexion.execute(
          'SELECT count(*) AS n FROM "$table" t '
          "WHERE t::text LIKE '%marque-voix-unique%'",
        );
        expect(trouve.first.toColumnMap()['n'], 0, reason: table);
      }
      expect(journal, isEmpty);
    },
  );
}
