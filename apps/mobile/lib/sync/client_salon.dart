import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';

import 'client_api.dart';
import 'session_compte.dart';
import 'synchroniseur.dart';

/// Le salon, avec la session, l'adresse et le client HTTP de l'application :
/// sur le Web, lui seul joint le cookie qui rafraîchit la session.
final clientSalonProvider = Provider<ClientSalon>(
  (ref) => ClientSalon(
    session: () => ref.read(sessionCompteProvider),
    enregistrer: (suivante) =>
        ref.read(sessionCompteProvider.notifier).remplacer(suivante),
    httpClient: ref.watch(clientHttpProvider),
    base: ref.watch(adresseApiProvider),
  ),
);

/// Erreur lisible d'un salon (LUM-151).
class ErreurSalon implements Exception {
  ErreurSalon(this.code, this.message);

  final String code;
  final String message;
}

/// Une partie ouverte à tous, telle que la liste la montre (LUM-161).
typedef PartieOuverte = ({
  String code,
  String livre,
  int niveau,
  int places,
  int joueurs,
});

/// Appels du salon. Le courriel n'entre jamais dans ces échanges.
class ClientSalon {
  ClientSalon({
    required this.session,
    this.enregistrer,
    http.Client? httpClient,
    this.base = apiBase,
  }) : _http = httpClient ?? http.Client();

  final SessionCompte Function() session;
  final Future<void> Function(SessionCompte suivante)? enregistrer;
  final http.Client _http;
  final String base;

  Map<String, String> get _entetes => {
    'authorization': 'Bearer ${session().accessToken}',
    'content-type': 'application/json',
  };

  Future<Map<String, Object?>> creer({
    required String livre,
    required int niveau,
    required int places,
    bool libre = false,
  }) => _poster('/v1/parties', {
    'livre': livre,
    'niveau': niveau,
    'places': places,
    'libre': libre,
  });

  Future<List<PartieOuverte>> partiesOuvertes() async {
    final corps = await lire('libres');
    return [
      for (final partie in corps['parties']! as List)
        if (partie case {
          'code': final String code,
          'livre': final String livre,
          'niveau': final int niveau,
          'places': final int places,
          'joueurs': final int joueurs,
        })
          (
            code: code,
            livre: livre,
            niveau: niveau,
            places: places,
            joueurs: joueurs,
          ),
    ];
  }

  Future<Map<String, Object?>> rejoindre(String code) =>
      _poster('/v1/parties/$code/rejoindre', const {});

  Future<Map<String, Object?>> quitter(String code) =>
      _poster('/v1/parties/$code/quitter', const {});

  Future<Map<String, Object?>> places(String code, int places) =>
      _poster('/v1/parties/$code/places', {'places': places});

  Future<Map<String, Object?>> repondre({
    required String code,
    required int index,
    required Map<String, Object?> reponse,
  }) => _poster('/v1/parties/$code/reponse', {
    'index': index,
    'reponse': reponse,
  });

  Future<Map<String, Object?>> lire(String code) async {
    final reponse = await _avecSession(
      () => _http.get(Uri.parse('$base/v1/parties/$code'), headers: _entetes),
    );
    return _lire(reponse);
  }

  /// Présences en direct. Le navigateur ne peut pas poser l'en-tête
  /// Authorization : le jeton part dans le premier message.
  WebSocketChannel direct(String code) {
    final racine = base.replaceFirst(RegExp(r'^http'), 'ws');
    final canal = WebSocketChannel.connect(
      Uri.parse('$racine/v1/parties/$code'),
    );
    // Un échec de connexion arrive aussi par le flux, que l'écran écoute.
    canal.ready.ignore();
    canal.sink.add(
      jsonEncode({'type': 'auth', 'acces': session().accessToken}),
    );
    return canal;
  }

  /// Un appel à l'API avec la session, qui lève [ErreurSalon] sur un refus.
  Future<Map<String, Object?>> appeler(
    String methode,
    String chemin, [
    Map<String, Object?> corps = const {},
  ]) async {
    final adresse = Uri.parse('$base$chemin');
    return _lire(
      await _avecSession(
        () => switch (methode) {
          'GET' => _http.get(adresse, headers: _entetes),
          'DELETE' => _http.delete(adresse, headers: _entetes),
          _ => _http.post(adresse, headers: _entetes, body: jsonEncode(corps)),
        },
      ),
    );
  }

  Future<Map<String, Object?>> _poster(
    String chemin,
    Map<String, Object?> corps,
  ) async {
    final reponse = await _avecSession(
      () => _http.post(
        Uri.parse('$base$chemin'),
        headers: _entetes,
        body: jsonEncode(corps),
      ),
    );
    return _lire(reponse);
  }

  Future<http.Response> _avecSession(
    Future<http.Response> Function() requete,
  ) async {
    final reponse = await requete();
    if (reponse.statusCode != 401 || !await rafraichir()) return reponse;
    return requete();
  }

  Future<bool> rafraichir() async {
    final garder = enregistrer;
    if (garder == null) return false;
    return ClientApi(
      session: session,
      enregistrer: garder,
      httpClient: _http,
      base: base,
    ).rafraichir();
  }

  Map<String, Object?> _lire(http.Response reponse) {
    final json = jsonDecode(reponse.body);
    final carte = json is Map
        ? Map<String, Object?>.from(json)
        : <String, Object?>{};
    if (reponse.statusCode != 200) {
      throw ErreurSalon(
        '${carte['erreur'] ?? 'erreur'}',
        '${carte['message'] ?? ''}',
      );
    }
    return carte;
  }
}
