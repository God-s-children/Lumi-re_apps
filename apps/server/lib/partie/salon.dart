import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// Présences branchées sur une salle. Un message part à chaque changement.
class SalonDirect {
  final Map<String, List<_Presence>> _canaux = {};

  void ajouter(String code, String compteId, WebSocketChannel canal) {
    _canaux.putIfAbsent(code, () => []).add(_Presence(compteId, canal));
  }

  void retirer(String code, WebSocketChannel canal) {
    final presents = _canaux[code];
    if (presents == null) return;
    final partis = {
      for (final presence in presents)
        if (identical(presence.canal, canal)) presence.compteId,
    };
    presents.removeWhere((presence) => identical(presence.canal, canal));
    if (presents.isEmpty) _canaux.remove(code);
    for (final compteId in partis) {
      if (!present(code, compteId)) _finirVoix(code, compteId);
    }
  }

  /// Les autres coupent la voix d'un joueur dont le dernier canal s'est
  /// fermé (LUM-154).
  void _finirVoix(String code, String compteId) =>
      diffuser(code, {'type': 'voix_finie', 'compteId': compteId});

  bool present(String code, String compteId) =>
      _canaux[code]?.any((presence) => presence.compteId == compteId) ?? false;

  /// Ferme les canaux d'un joueur qui quitte, pour qu'il ne reçoive plus
  /// la liste des présents.
  void fermerCompte(String code, String compteId) {
    final presents = _canaux[code];
    if (presents == null) return;
    final partis = [
      for (final presence in presents)
        if (presence.compteId == compteId) presence,
    ];
    presents.removeWhere((presence) => presence.compteId == compteId);
    if (presents.isEmpty) _canaux.remove(code);
    for (final presence in partis) {
      presence.canal.sink.close();
    }
    if (partis.isNotEmpty) _finirVoix(code, compteId);
  }

  /// Envoie [message] à un seul joueur de la salle.
  void envoyer(String code, String compteId, Map<String, Object?> message) {
    final texte = jsonEncode(message);
    for (final presence in [...?_canaux[code]]) {
      if (presence.compteId == compteId) presence.canal.sink.add(texte);
    }
  }

  /// Envoie [message] à la salle, [sauf] à ces comptes.
  void diffuser(
    String code,
    Map<String, Object?> message, {
    Set<String> sauf = const {},
  }) {
    final texte = jsonEncode(message);
    final presents = _canaux[code];
    if (presents == null) return;
    for (final presence in [...presents]) {
      if (sauf.contains(presence.compteId)) continue;
      presence.canal.sink.add(texte);
    }
  }
}

class _Presence {
  _Presence(this.compteId, this.canal);

  final String compteId;
  final WebSocketChannel canal;
}
