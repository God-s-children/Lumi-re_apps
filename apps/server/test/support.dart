import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:domain/testing/fake_series_generator.dart';
import 'package:serveur/partie/jeu.dart';
import 'package:postgres/postgres.dart';
import 'package:serveur/api/api.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:serveur/config.dart';
import 'package:serveur/db/magasin.dart';
import 'package:serveur/db/migrer.dart';
import 'package:serveur/db/point.dart';
import 'package:shelf/shelf.dart';

const urlLocale = 'postgres://lumiere:lumiere@localhost:54329/lumiere';

/// La base de test, ou une [base] voisine sur le même serveur.
Future<Connection> ouvrirPostgres({String? base}) async {
  var uri = Uri.parse(Platform.environment['DATABASE_URL'] ?? urlLocale);
  if (base != null) uri = uri.replace(path: '/$base');
  // Les tests vident la base et suppriment son schéma. DATABASE_URL est aussi
  // le nom de la variable de production : on refuse tout ce qui n'est pas local.
  if (uri.host != 'localhost' && uri.host != '127.0.0.1') {
    throw StateError('Les tests effacent la base : ${uri.host} est refusé.');
  }
  return Connection.open(
    pointDepuisUrl(uri.toString()),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );
}

Future<MagasinPostgres> magasinMigre(Connection connexion) async {
  await migrer(connexion, Directory('migrations'));
  final magasin = MagasinPostgres(connexion);
  await magasin.vider();
  return magasin;
}

ConfigServeur configTest({String dossierSuppressions = ''}) => ConfigServeur(
  databaseUrl: urlLocale,
  googleWebClientId: 'client-web-test',
  jwtSecret: 'secret-de-test-uniquement',
  origineAutorisee: 'http://localhost:7357',
  dsnSentry: '',
  version: 'test',
  secretComptes: 'secret-des-comptes-de-test',
  dossierSuppressions: dossierSuppressions,
);

Future<Response> appel(
  Handler handler,
  String methode,
  String chemin, {
  Object? corps,
  Map<String, String> entetes = const {},
}) async {
  return handler(
    Request(
      methode,
      Uri.parse('http://localhost$chemin'),
      body: corps == null ? null : jsonEncode(corps),
      headers: {
        if (corps != null) 'content-type': 'application/json',
        ...entetes,
      },
    ),
  );
}

Future<Map<String, Object?>> corpsDe(Response reponse) async =>
    Map<String, Object?>.from(jsonDecode(await reponse.readAsString()) as Map);

Map<String, Object?> evenementReponse({String? id, DateTime? quand}) {
  final evenement = JournalEvent.answer(
    eventId: id ?? '11111111-1111-4111-8111-111111111111',
    profileId: 'profil',
    deviceId: 'appareil',
    occurredAt: quand ?? DateTime.utc(2026, 12, 13),
    corpusVersion: '0.1.3',
    generatorVersion: '1',
    seriesId: 'serie',
    seriesKind: SeriesKind.discovery,
    bookId: 'Mark',
    level: 1,
    fingerprint: 'fp',
    patternId: PatternId.fillBlankChoice,
    supportVerseIds: const ['Mark.1.1'],
    status: AnswerStatus.correct,
  );
  return evenement.toJson();
}

ApiLumiere apiDeTest({
  required MagasinPostgres magasin,
  required VerificateurGoogle google,
  JournalApi? journal,
  LimiteurDebit? limiteur,
  void Function(Object erreur)? signaler,
  DateTime Function()? maintenant,
  TirerSerie? tirer,
  VersetsDe? versets,
  AnswerValidator? validateur,
  Duration pauseCloture = Duration.zero,
  String dossierSuppressions = '',
}) => ApiLumiere(
  config: configTest(dossierSuppressions: dossierSuppressions),
  magasin: magasin,
  google: google,
  journal: journal,
  limiteur: limiteur,
  signalerErreur: signaler,
  maintenant: maintenant,
  tirer: tirer ?? serieDeTest,
  versets: versets,
  validateur: validateur,
  pauseCloture: pauseCloture,
);

/// Dix questions stables, pour que le salon puisse passer `enCours`.
Future<List<Question>?> serieDeTest({
  required String livre,
  required int niveau,
  required int graine,
}) async {
  final modeles = FakeSeriesGenerator.sampleQuestions();
  return [
    for (var i = 0; i < questionsParPartie; i++) modeles[i % modeles.length],
  ];
}
