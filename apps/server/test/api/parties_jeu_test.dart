@Tags(['db'])
library;

import 'package:domain/domain.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/db/magasin.dart';
import 'package:shelf/shelf.dart';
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

  Future<String> sallePleine(List<Map<String, Object?>> joueurs) async {
    final creation = await corpsDe(
      await appel(
        handler,
        'POST',
        '/v1/parties',
        corps: {'livre': 'Mark', 'niveau': 1, 'places': joueurs.length},
        entetes: auth(joueurs.first),
      ),
    );
    final code = creation['code'] as String;
    for (final joueur in joueurs.skip(1)) {
      final rejoint = await appel(
        handler,
        'POST',
        '/v1/parties/$code/rejoindre',
        entetes: auth(joueur),
      );
      expect(rejoint.statusCode, 200, reason: await rejoint.readAsString());
    }
    return code;
  }

  Future<Map<String, Object?>> lire(
    Map<String, Object?> session,
    String code,
  ) async {
    final reponse = await appel(
      handler,
      'GET',
      '/v1/parties/$code',
      entetes: auth(session),
    );
    expect(reponse.statusCode, 200);
    return corpsDe(reponse);
  }

  Map<String, Object?> juste(int index) {
    return switch (index % 7) {
      0 => {'mode': 'choice', 'choice_index': 2},
      1 => {
        'mode': 'typing',
        'blanks': ['désert'],
      },
      2 => {'mode': 'choice', 'choice_index': 2},
      3 => {'mode': 'choice', 'choice_index': 1},
      4 => {
        'mode': 'ordering',
        'order': [1, 3, 0, 2],
      },
      5 => {'mode': 'choice', 'choice_index': 1},
      _ => {'mode': 'true_false', 'value': false},
    };
  }

  Map<String, Object?> faux(int index) {
    return switch (index % 7) {
      1 => {
        'mode': 'typing',
        'blanks': ['non'],
      },
      4 => {
        'mode': 'ordering',
        'order': [0, 1, 2, 3],
      },
      6 => {'mode': 'true_false', 'value': true},
      _ => {'mode': 'choice', 'choice_index': 0},
    };
  }

  Future<Map<String, Object?>> repondre(
    Map<String, Object?> session,
    String code,
    int index,
    Map<String, Object?> reponse,
  ) async {
    final brut = await appel(
      handler,
      'POST',
      '/v1/parties/$code/reponse',
      corps: {'index': index, 'reponse': reponse},
      entetes: auth(session),
    );
    final corps = await corpsDe(brut);
    expect(brut.statusCode, 200, reason: '$corps');
    return corps;
  }

  test('deux joueurs reçoivent les mêmes questions, sans la clé', () async {
    final anne = await connecter('a1', 'Anne');
    final paul = await connecter('p1', 'Paul');
    final code = await sallePleine([anne, paul]);
    final vueAnne = await lire(anne, code);
    final vuePaul = await lire(paul, code);
    final jeuAnne = vueAnne['jeu'] as Map;
    final jeuPaul = vuePaul['jeu'] as Map;
    expect(jeuAnne['type'], 'question');
    expect(jeuAnne['question'], jeuPaul['question']);
    expect(clesInterditesPresentes(jeuAnne), isEmpty);
    expect((jeuAnne['question'] as Map).containsKey('answerKey'), isFalse);
  });

  test('quatre joueurs reçoivent la même première question', () async {
    final joueurs = [
      await connecter('a4', 'Anne'),
      await connecter('b4', 'Paul'),
      await connecter('c4', 'Léa'),
      await connecter('d4', 'Marc'),
    ];
    final code = await sallePleine(joueurs);
    final questions = [
      for (final joueur in joueurs) (await lire(joueur, code))['jeu'],
    ];
    for (final jeu in questions.skip(1)) {
      expect((jeu as Map)['question'], (questions.first as Map)['question']);
    }
  });

  test('juste, faux, seconde réponse ignorée, clôture', () async {
    final anne = await connecter('a2', 'Anne');
    final paul = await connecter('p2', 'Paul');
    final code = await sallePleine([anne, paul]);
    await repondre(anne, code, 0, {'mode': 'choice', 'choice_index': 0});
    final seconde = await repondre(anne, code, 0, juste(0));
    expect(seconde['ok'], isTrue);
    final avant = await lire(paul, code);
    expect((avant['jeu'] as Map)['type'], 'question');
    expect(
      ((avant['jeu'] as Map)['question'] as Map).containsKey('correctIndex'),
      isFalse,
    );
    await repondre(paul, code, 0, juste(0));
    final apres = await lire(anne, code);
    final jeu = apres['jeu'] as Map;
    // pause nulle : la clôture est suivie tout de suite de la question 1.
    expect(jeu['index'], 1);
    final scores = ((await lire(anne, code))['jeu'] as Map);
    expect(scores['type'], 'question');
  });

  test('la question dit le temps restant et qui a répondu ; une réponse '
      'renvoyée après la clôture n\'est pas refusée (LUM-169)', () async {
    final anne = await connecter('a11', 'Anne');
    final paul = await connecter('p11', 'Paul');
    final code = await sallePleine([anne, paul]);
    Future<Map<Object?, Object?>> question(Map<String, Object?> jeton) async =>
        (await lire(jeton, code))['jeu']! as Map;
    final avant = await question(anne);
    expect(avant['resteMs'], avant['tempsMs']);
    expect(avant['repondu'], isEmpty);

    maintenant = maintenant.add(const Duration(seconds: 7));
    await repondre(anne, code, 0, juste(0));
    final apres = await question(paul);
    expect(apres['resteMs'], (apres['tempsMs']! as int) - 7000);
    expect(apres['repondu'], hasLength(1));

    maintenant = maintenant.add(const Duration(seconds: 46));
    Future<int> renvoyer(Map<String, Object?> jeton) async => (await appel(
      handler,
      'POST',
      '/v1/parties/$code/reponse',
      corps: {'index': 0, 'reponse': faux(0)},
      entetes: auth(jeton),
    )).statusCode;
    expect(await renvoyer(anne), 200);
    // Paul n'avait rien envoyé.
    expect(await renvoyer(paul), 409);
    final jeu = (await question(anne))['jeu']! as Map;
    expect(
      [for (final ligne in jeu['scores']! as List) (ligne as Map)['score']],
      [1, 0],
    );
  });

  test('le temps écoulé donne zéro', () async {
    final anne = await connecter('a3', 'Anne');
    final paul = await connecter('p3', 'Paul');
    final code = await sallePleine([anne, paul]);
    maintenant = maintenant.add(const Duration(seconds: 46));
    final vue = await lire(anne, code);
    expect((vue['jeu'] as Map)['type'], 'cloture');
    final resultats = (vue['jeu'] as Map)['resultats'] as List;
    expect(resultats.every((ligne) => (ligne as Map)['score'] == 0), isTrue);
  });

  test('un gagnant, puis une égalité', () async {
    final anne = await connecter('a5', 'Anne');
    final paul = await connecter('p5', 'Paul');
    final code = await sallePleine([anne, paul]);
    for (var index = 0; index < questionsParPartie; index++) {
      await repondre(anne, code, index, juste(index));
      await repondre(paul, code, index, faux(index));
    }
    final fin = await lire(anne, code);
    expect(fin['statut'], 'terminee');
    final bilan = ((fin['jeu'] as Map)['bilan'] as Map);
    expect(bilan['libelle'], 'Gagnant');
    expect(bilan['phrase'], 'Gagnant : Anne');

    await magasin.vider();
    final lea = await connecter('l5', 'Léa');
    final marc = await connecter('m5', 'Marc');
    final autre = await sallePleine([lea, marc]);
    for (var index = 0; index < questionsParPartie; index++) {
      await repondre(lea, autre, index, juste(index));
      await repondre(marc, autre, index, juste(index));
    }
    final egalite = await lire(lea, autre);
    expect(((egalite['jeu'] as Map)['bilan'] as Map)['libelle'], 'Égalité');
  });

  test('absent après 60 s, retour avant 60 s', () async {
    final anne = await connecter('a6', 'Anne');
    final paul = await connecter('p6', 'Paul');
    final code = await sallePleine([anne, paul]);
    maintenant = maintenant.add(const Duration(seconds: 10));
    final tot = await appel(
      handler,
      'POST',
      '/v1/parties/$code/reponse',
      corps: {'index': 0, 'reponse': juste(0)},
      entetes: auth(anne),
    );
    expect(tot.statusCode, 200, reason: await tot.readAsString());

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
    final anne2 = await connecter('a6b', 'Anne');
    final paul2 = await connecter('p6b', 'Paul');
    final autre = await sallePleine([anne2, paul2]);
    final encore = await appel(
      handler,
      'POST',
      '/v1/parties/$autre/reponse',
      corps: {'index': 0, 'reponse': juste(0)},
      entetes: auth(paul2),
    );
    expect(encore.statusCode, 200);

    maintenant = maintenant.add(const Duration(seconds: 60));
    await lire(anne2, autre);
    final tard = await appel(
      handler,
      'POST',
      '/v1/parties/$autre/reponse',
      corps: {'index': 0, 'reponse': juste(0)},
      entetes: auth(anne2),
    );
    expect(tard.statusCode, 409);
    expect((await corpsDe(tard))['erreur'], 'absent');
  });

  test('une rafale de messages ne note la présence qu\'une fois en 5 s '
      '(LUM-168)', () async {
    final api = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
      maintenant: () => maintenant,
    );
    handler = api.handler;
    final anne = await connecter('a10', 'Anne');
    final code = await sallePleine([anne, await connecter('p10', 'Paul')]);
    final salle = (await magasin.salleParCode(code))!;
    final [un, deux] = [
      for (final joueur in await magasin.joueursDe(salle.id)) joueur.compteId,
    ];
    Future<JoueurSalle> joueur(String id) async =>
        (await magasin.joueursDe(salle.id)).firstWhere((j) => j.compteId == id);
    final debut = maintenant;
    DateTime apres(int secondes) => debut.add(Duration(seconds: secondes));

    maintenant = apres(10);
    await api.jeu.vu(code, un);
    maintenant = apres(14);
    await api.jeu.vu(code, un);
    await api.jeu.vu(code, deux);
    expect((await joueur(un)).vuLe, apres(10));
    expect((await joueur(deux)).vuLe, apres(14));
    maintenant = apres(15);
    await api.jeu.vu(code, un);
    expect((await joueur(un)).vuLe, apres(15));

    // L'absence reste constatée au premier message d'un joueur revenu tard.
    maintenant = apres(75);
    await api.jeu.vu(code, un);
    expect((await joueur(un)).absent, isTrue);
  });

  test('une partie abîmée ne bloque pas les autres, et se signale une seule '
      'fois', () async {
    final erreurs = <Object>[];
    final api = apiDeTest(
      magasin: magasin,
      google: VerificateurGoogle(
        clePubliquePem: clePubliqueTest,
        audience: 'client-web-test',
      ),
      maintenant: () => maintenant,
      signaler: erreurs.add,
      pauseCloture: const Duration(seconds: 3),
    );
    handler = api.handler;
    for (final n in ['a', 'b']) {
      await sallePleine([
        await connecter('a9$n', 'Anne'),
        await connecter('p9$n', 'Paul'),
      ]);
    }
    final [abimee, saine] = await magasin.codesEnCours();
    final salle = (await magasin.salleParCode(abimee))!;
    // Une question qui n'existe pas.
    await magasin.ouvrirQuestion(
      salle.id,
      index: 99,
      quand: maintenant,
      phase: 'question',
    );
    maintenant = maintenant.add(const Duration(seconds: 46));
    await api.jeu.balayer();
    await api.jeu.balayer();
    expect((await magasin.salleParCode(saine))!.phase, 'cloture');
    expect(erreurs, hasLength(1));
  });

  test('attendre longtemps dans la salle ne rend pas absent', () async {
    final anne = await connecter('a8', 'Anne');
    final paul = await connecter('p8', 'Paul');
    final creation = await corpsDe(
      await appel(
        handler,
        'POST',
        '/v1/parties',
        corps: {'livre': 'Mark', 'niveau': 1, 'places': 2},
        entetes: auth(anne),
      ),
    );
    final code = creation['code'] as String;
    maintenant = maintenant.add(const Duration(minutes: 5));
    await appel(
      handler,
      'POST',
      '/v1/parties/$code/rejoindre',
      entetes: auth(paul),
    );
    final jeu = (await lire(anne, code))['jeu'] as Map;
    final scores = (jeu['jeu'] as Map)['scores'] as List;
    expect(scores.map((ligne) => (ligne as Map)['absent']), [false, false]);
    await repondre(anne, code, 0, juste(0));
  });

  test('la partie n\'écrit aucun événement de journal', () async {
    final anne = await connecter('a7', 'Anne');
    final paul = await connecter('p7', 'Paul');
    final code = await sallePleine([anne, paul]);
    await repondre(anne, code, 0, juste(0));
    await repondre(paul, code, 0, juste(0));
    final export = await corpsDe(
      await appel(handler, 'GET', '/v1/compte/export', entetes: auth(anne)),
    );
    expect(export['evenements'] ?? export['events'], isEmpty);
  });
}
