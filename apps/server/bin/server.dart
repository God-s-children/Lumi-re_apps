import 'dart:async';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:sentry/sentry.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'package:serveur/api/api.dart';
import 'package:serveur/auth/cles_google.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/config.dart';
import 'package:serveur/db/magasin.dart';
import 'package:serveur/db/migrer.dart';
import 'package:serveur/db/point.dart';
import 'package:serveur/partie/corpus_partie.dart';
import 'package:serveur/rapports.dart';
import 'package:domain/domain.dart';

/// Démarre l'API. Les secrets viennent de l'environnement (LUM-143).
Future<void> main(List<String> arguments) async {
  final config = ConfigServeur.depuisEnvironnement(Platform.environment);
  if (config.dsnSentry.isNotEmpty) {
    await Sentry.init((options) => reglerSentry(options, config.dsnSentry));
  }
  final connexion = await Connection.open(
    pointDepuisUrl(config.databaseUrl),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );
  // La connexion ne se rouvre pas seule. Sans elle l'API ne sert plus à rien :
  // on s'arrête, et Docker relance le tout.
  unawaited(
    connexion.closed.then((_) {
      stderr.writeln('Connexion à PostgreSQL perdue : arrêt.');
      exit(1);
    }),
  );
  if (config.dossierSuppressions.isEmpty) {
    stderr.writeln(
      'DOSSIER_SUPPRESSIONS absent : les comptes supprimés ne sont pas notés.',
    );
  }
  final dossier = Directory('migrations');
  await migrer(connexion, dossier);
  final corpus = await CorpusPartie.ouvrir();
  if (corpus == null) {
    stderr.writeln(
      'Corpus introuvable : les parties ne pourront pas commencer.',
    );
  }
  final lexique = corpus == null
      ? ProperNameLexicon(const [])
      : await corpus.lexique();
  // Le type seulement : le message d'une erreur PostgreSQL peut citer une
  // valeur, comme une adresse électronique (LUM-143). `reglerSentry` le retire
  // aussi des rapports.
  void signaler(Object erreur) {
    stderr.writeln('ERREUR ${erreur.runtimeType}');
    if (config.dsnSentry.isNotEmpty) Sentry.captureException(erreur);
  }

  final api = ApiLumiere(
    config: config,
    magasin: MagasinPostgres(connexion),
    tirer: corpus?.serie,
    versets: corpus?.versets,
    validateur: LexicalAnswerValidator(lexique),
    google: VerificateurGoogle.enLigne(
      cles: ClesGoogle(signaler: signaler),
      audience: config.googleWebClientId,
    ),
    signalerErreur: signaler,
  );
  api.jeu.demarrerVeille();
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final serveur = await io.serve(api.handler, InternetAddress.anyIPv4, port);
  stdout.writeln('Lumière API sur le port ${serveur.port}');
}
