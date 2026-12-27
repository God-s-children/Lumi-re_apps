/// L'API sur un vrai port, pour le test de bout en bout de l'application
/// (LUM-145) : `apps/mobile/test/sync/sync_bout_en_bout_test.dart`.
///
/// Depuis `apps/server`, base locale démarrée :
/// `dart run test/serveur_essai.dart`
///
/// La clé Google est celle des tests. Ce programme **efface la base** au
/// démarrage ; `ouvrirPostgres` refuse toute base qui n'est pas locale.
library;

import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:serveur/api/api.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/partie/corpus_partie.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'auth/cles.dart';
import 'support.dart';

const portEssai = 8099;

Future<void> main() async {
  final magasin = await magasinMigre(await ouvrirPostgres());
  // Les parties tirent leurs questions du vrai corpus, comme en production.
  final corpus = await CorpusPartie.ouvrir();
  if (corpus == null) throw StateError('Corpus introuvable.');
  final essai = apiDeTest(
    magasin: magasin,
    tirer: corpus.serie,
    versets: corpus.versets,
    validateur: LexicalAnswerValidator(await corpus.lexique()),
    // Huit secondes en production : ici, juste le temps de la lire.
    pauseCloture: const Duration(seconds: 3),
    google: VerificateurGoogle(
      clePubliquePem: clePubliqueTest,
      audience: 'client-web-test',
    ),
    limiteur: _SansLimite(),
    signaler: (erreur) => stderr.writeln('ERREUR $erreur'),
  );
  essai.jeu.demarrerVeille();
  final api = essai.handler;

  /// `/essai/jeton?sub=alice&prenom=Alice` tient lieu de la connexion Google.
  /// `/essai/questions?code=ABCDEF` rend les questions d'une partie avec leurs
  /// réponses, pour que les joueurs simulés sachent répondre (LUM-152).
  Future<Response> handler(Request requete) async {
    if (requete.url.path == 'essai/questions') {
      final salle = await magasin.salleParCode(
        requete.url.queryParameters['code'] ?? '',
      );
      return salle == null
          ? Response.notFound('')
          : Response.ok(
              jsonEncode(await magasin.questionsDe(salle.id)),
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
    }
    if (requete.url.path != 'essai/jeton') return api(requete);
    final sub = requete.url.queryParameters['sub'] ?? 'essai';
    return Response.ok(
      jsonEncode({
        'idToken': idTokenDeTest(
          clePriveePem: clePriveeTest,
          audience: 'client-web-test',
          sub: sub,
          email: '$sub@example.com',
          givenName: requete.url.queryParameters['prenom'],
        ),
      }),
    );
  }

  final serveur = await io.serve(
    handler,
    InternetAddress.loopbackIPv4,
    portEssai,
  );
  stdout.writeln('Serveur d\'essai sur http://127.0.0.1:${serveur.port}');
}

/// Tous les appareils simulés partagent une adresse : la limite par minute
/// ferait échouer un second lancement. Elle a ses propres tests.
class _SansLimite extends LimiteurDebit {
  @override
  bool autoriser(
    String cle, {
    required int maximum,
    required Duration fenetre,
  }) => true;
}
