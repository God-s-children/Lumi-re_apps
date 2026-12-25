import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'service_sync.dart';
import 'session_compte.dart';

/// Adresse de l'API, vide tant que le déploiement n'est pas fait.
/// `--dart-define=API_BASE=https://api.exemple`
const apiBase = String.fromEnvironment('API_BASE');

/// Lit la réponse d'un envoi. 401 devient [SyncNonAutorise], 400 et 413
/// (un événement refusé, un corps trop gros) [SyncLotRefuse], avec les
/// identifiants que le serveur nomme dans `idsRefuses`.
/// 409 : le lot a été examiné ; [ReponseEnvoi.idsEnConflit] nomme les refusés.
ReponseEnvoi lireEnvoi(int statut, String corps) {
  if (statut == 401) throw SyncNonAutorise();
  if (statut == 400 || statut == 413) throw SyncLotRefuse(_idsRefuses(corps));
  if (statut != 200 && statut != 409) throw StateError('envoi $statut');
  final json = jsonDecode(corps) as Map<String, dynamic>;
  if (statut == 409) {
    final brut = json['idsEnConflit'];
    if (brut is! List || brut.isEmpty) throw StateError('envoi 409');
    return ReponseEnvoi(
      dernierSeq: json['dernierSeq'] as int,
      idsEnConflit: [for (final id in brut) id as String],
    );
  }
  return ReponseEnvoi(dernierSeq: json['dernierSeq'] as int);
}

/// Un corps illisible (la page d'un relais, un vieux serveur) ne nomme rien.
List<String> _idsRefuses(String corps) {
  try {
    final json = jsonDecode(corps);
    final ids = json is Map ? json['idsRefuses'] : null;
    return [if (ids is List) ...ids.whereType<String>()];
  } on FormatException {
    return const [];
  }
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
    base: json['base'] as String?,
  );
}

/// Une session que le serveur vient d'ouvrir (LUM-146).
class SessionOuverte {
  const SessionOuverte({
    required this.compteId,
    required this.accessToken,
    this.refreshToken = '',
  });

  final String compteId;
  final String accessToken;

  /// Vide sur le Web, où il est dans un cookie.
  final String refreshToken;
}

/// Client HTTP de l'application (LUM-145). Sur Android, le jeton de
/// rafraîchissement voyage dans le corps et reste dans la session locale. Sur
/// le Web ([parCookie]), le navigateur le garde et le joint lui-même.
class ClientApi implements ClientSync {
  ClientApi({
    required this.session,
    required this.enregistrer,
    http.Client? httpClient,
    this.base = apiBase,
    this.parCookie = kIsWeb,
  }) : _http = httpClient ?? http.Client();

  final SessionCompte Function() session;
  final Future<void> Function(SessionCompte suivante) enregistrer;
  final http.Client _http;
  final String base;
  final bool parCookie;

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

  /// Ouvre une session avec le jeton d'identité de Google. Lève une erreur si
  /// le serveur ne répond pas ou refuse.
  Future<SessionOuverte> ouvrirSession(
    String idToken, {
    required String plateforme,
  }) async {
    final reponse = await _http.post(
      Uri.parse('$base/v1/auth/google'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'idToken': idToken, 'plateforme': plateforme}),
    );
    if (reponse.statusCode != 200) {
      throw StateError('connexion ${reponse.statusCode}');
    }
    final json = jsonDecode(reponse.body) as Map<String, dynamic>;
    return SessionOuverte(
      compteId: json['userId'] as String,
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String? ?? '',
    );
  }

  /// Révoque [refreshToken] sur le serveur. Hors ligne, tant pis : l'appareil
  /// l'a déjà oublié.
  Future<void> fermerSession(String refreshToken) async {
    if (base.isEmpty || (refreshToken.isEmpty && !parCookie)) return;
    try {
      await _http.post(
        Uri.parse('$base/v1/auth/deconnexion'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );
    } on Object {
      // Rien à faire de plus.
    }
  }

  /// Toutes les données du compte, en JSON. `null` si le serveur refuse.
  Future<List<int>?> exporterCompte() async {
    final reponse = await _avecSession(
      () => _http.get(Uri.parse('$base/v1/compte/export'), headers: _entetes),
    );
    return reponse.statusCode == 200 ? reponse.bodyBytes : null;
  }

  /// Supprime le compte. Vrai seulement si le serveur l'a confirmé.
  Future<bool> supprimerCompte() async {
    final reponse = await _avecSession(
      () => _http.delete(Uri.parse('$base/v1/compte'), headers: _entetes),
    );
    return reponse.statusCode == 200;
  }

  /// Le jeton d'accès ne vaut que 15 minutes : après un 401, il est rafraîchi
  /// et la requête repart une fois.
  Future<http.Response> _avecSession(
    Future<http.Response> Function() requete,
  ) async {
    final reponse = await requete();
    if (reponse.statusCode != 401 || !await rafraichir()) return reponse;
    return requete();
  }

  /// Le rafraîchissement en cours, commun à tous les clients. Le jeton ne
  /// sert qu'une fois : deux demandes avec le même (la synchronisation et
  /// l'écran Compte), et le serveur, croyant à un vol, révoque la session.
  static Future<bool>? _renouvellement;

  @override
  Future<bool> rafraichir() => _renouvellement ??= _rafraichir().whenComplete(
    () => _renouvellement = null,
  );

  Future<bool> _rafraichir() async {
    final compte = session().compteId;
    final jeton = session().refreshToken;
    if (base.isEmpty || compte == null) return false;
    if (jeton.isEmpty && !parCookie) return _finirSession();
    final reponse = await _http.post(
      Uri.parse('$base/v1/auth/rafraichir'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'refreshToken': jeton}),
    );
    // Déconnecté pendant la requête : ne rien remettre en place.
    if (session().compteId != compte || session().refreshToken != jeton) {
      return false;
    }
    if (reponse.statusCode == 401) return _finirSession();
    if (reponse.statusCode != 200) {
      throw StateError('rafraîchissement ${reponse.statusCode}');
    }
    final json = jsonDecode(reponse.body) as Map<String, dynamic>;
    final access = json['accessToken'];
    if (access is! String || access.isEmpty) {
      throw StateError('rafraîchissement sans jeton');
    }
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

  /// Jeton expiré ou révoqué : on est déconnecté. Le compte et la file
  /// d'envoi restent, pour reprendre à la prochaine connexion (LUM-145).
  Future<bool> _finirSession() async {
    await enregistrer(
      session().copyWith(
        accessToken: '',
        refreshToken: '',
        indicateur: 'Non connecté',
      ),
    );
    return false;
  }
}
