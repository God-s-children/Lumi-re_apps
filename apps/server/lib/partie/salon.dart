import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// Présences branchées sur une salle. Un message part à chaque changement.
class SalonDirect {
  final Map<String, Set<WebSocketChannel>> _canaux = {};

  void ajouter(String code, WebSocketChannel canal) {
    _canaux.putIfAbsent(code, () => {}).add(canal);
  }

  void retirer(String code, WebSocketChannel canal) {
    final presents = _canaux[code];
    if (presents == null) return;
    presents.remove(canal);
    if (presents.isEmpty) _canaux.remove(code);
  }

  void diffuser(String code, Map<String, Object?> message) {
    final texte = jsonEncode(message);
    final presents = _canaux[code];
    if (presents == null) return;
    for (final canal in [...presents]) {
      canal.sink.add(texte);
    }
  }
}
