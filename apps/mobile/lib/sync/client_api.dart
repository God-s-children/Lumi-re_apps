import 'dart:convert';

import 'package:http/http.dart' as http;

import 'service_sync.dart';
import 'session_compte.dart';

/// Adresse de l'API, vide tant que le déploiement n'est pas fait.
/// `--dart-define=API_BASE=https://api.exemple`
const apiBase = String.fromEnvironment('API_BASE');

/// Lit la réponse d'un envoi. 401 devient [SyncNonAutorise].
ReponseEnvoi lireEnvoi(int statut, String corps) {
  if (statut == 401) throw SyncNonAutorise();
  if (statut != 200) throw StateError('envoi $statut');
  final json = jsonDecode(corps) as Map<String, dynamic>;
  return ReponseEnvoi(dernierSeq: json['dernierSeq'] as int);
}

/// Lit une page reçue.
PageRecue lirePage(int statut, String corps) {
  if (statut == 401) throw SyncNonAutorise();
  if (statut != 200) throw StateError('réception $statut');
  final json = jsonDecode(corps) as Map<String, dynamic>;
  return PageRecue(
    evenements: [
      for (final e in json['evenements'] as List)
        Map<String, Object?>.from(e as Map),
    ],
    prochainSeq: json['prochainSeq'] as int,
    encore: json['encore'] == true,
  );
}

/// Client HTTP de l'application (LUM-145). Le jeton de rafraîchissement
/// voyage dans le corps, comme sur Android, et reste dans la session locale.
class ClientApi implements ClientSync {
  ClientApi({
    required this.session,
    required this.enregistrer,
    http.Client? httpClient,
    this.base = apiBase,
  }) : _http = httpClient ?? http.Client();

  final SessionCompte Function() session;
  final Future<void> Function(SessionCompte suivante) enregistrer;
  final http.Client _http;
  final String base;

  Map<String, String> get _entetes => {
    'authorization': 'Bearer ${session().accessToken}',
    'content-type': 'application/json',
  };

  @override
  Future<ReponseEnvoi> envoyer(List<Map<String, Object?>> evenements) async {
    final reponse = await _http.post(
      Uri.parse('$base/v1/evenements'),
      headers: _entetes,
      body: jsonEncode({'evenements': evenements}),
    );
    return lireEnvoi(reponse.statusCode, reponse.body);
  }

  @override
  Future<PageRecue> recevoir(int depuis) async {
    final reponse = await _http.get(
      Uri.parse('$base/v1/evenements?depuis=$depuis&limite=500'),
      headers: _entetes,
    );
    return lirePage(reponse.statusCode, reponse.body);
  }

  @override
  Future<bool> rafraichir() async {
    final jeton = session().refreshToken;
    if (jeton.isEmpty || base.isEmpty) return false;
    final reponse = await _http.post(
      Uri.parse('$base/v1/auth/rafraichir'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'refreshToken': jeton}),
    );
    if (reponse.statusCode != 200) return false;
    final json = jsonDecode(reponse.body) as Map<String, dynamic>;
    final access = json['accessToken'];
    if (access is! String || access.isEmpty) return false;
    final suivant = json['refreshToken'];
    await enregistrer(
      session().copyWith(
        accessToken: access,
        refreshToken: suivant is String && suivant.isNotEmpty
            ? suivant
            : session().refreshToken,
      ),
    );
    return true;
  }
}
