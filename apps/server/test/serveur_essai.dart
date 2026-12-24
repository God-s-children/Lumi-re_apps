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

import 'package:serveur/api/api.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'auth/cles.dart';
import 'support.dart';

const portEssai = 8099;

Future<void> main() async {
  final magasin = await magasinMigre(await ouvrirPostgres());
  final api = apiDeTest(
    magasin: magasin,
    google: VerificateurGoogle(
      clePubliquePem: clePubliqueTest,
      audience: 'client-web-test',
    ),
    limiteur: _SansLimite(),
  ).handler;

  /// `/essai/jeton?sub=alice` tient lieu de la connexion Google.
  Future<Response> handler(Request requete) async {
    if (requete.url.path != 'essai/jeton') return api(requete);
    final sub = requete.url.queryParameters['sub'] ?? 'essai';
    return Response.ok(
      jsonEncode({
        'idToken': idTokenDeTest(
          clePriveePem: clePriveeTest,
          audience: 'client-web-test',
          sub: sub,
          email: '$sub@example.com',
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
