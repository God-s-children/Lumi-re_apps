import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'package:serveur/api/api.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/config.dart';
import 'package:serveur/db/magasin.dart';
import 'package:serveur/db/migrer.dart';

/// Démarre l'API. Les secrets viennent de l'environnement (LUM-143).
Future<void> main(List<String> arguments) async {
  final config = ConfigServeur.depuisEnvironnement(Platform.environment);
  final connexion = await Connection.open(
    _point(config.databaseUrl),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );
  final dossier = Directory('migrations');
  await migrer(connexion, dossier);
  // La clé publique Google est lue dans GOOGLE_CERTS_PEM le temps que le
  // cache JWKS de production soit branché (LUM-140). Sans elle, le
  // vérificateur refuse tout jeton.
  final pem = Platform.environment['GOOGLE_CERTS_PEM'] ?? '';
  final api = ApiLumiere(
    config: config,
    magasin: MagasinPostgres(connexion),
    google: VerificateurGoogle(
      clePubliquePem: pem,
      audience: config.googleWebClientId,
    ),
    // Le type seulement : le message d'une erreur PostgreSQL peut citer une
    // valeur, comme une adresse électronique (LUM-143).
    signalerErreur: (erreur) => stderr.writeln('ERREUR ${erreur.runtimeType}'),
  );
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final serveur = await io.serve(api.handler, InternetAddress.anyIPv4, port);
  stdout.writeln('Lumière API sur le port ${serveur.port}');
}

Endpoint _point(String url) {
  final uri = Uri.parse(url);
  return Endpoint(
    host: uri.host,
    port: uri.port == 0 ? 5432 : uri.port,
    database: uri.pathSegments.isEmpty ? 'lumiere' : uri.pathSegments.first,
    username: uri.userInfo.split(':').first,
    password: uri.userInfo.split(':').skip(1).join(':'),
  );
}
