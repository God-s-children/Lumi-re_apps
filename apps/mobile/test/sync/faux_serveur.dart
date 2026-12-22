import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// L'API en mémoire, pour les parcours du compte (LUM-146). Le jeton Google
/// est ici le nom du compte. Les mêmes parcours passent contre la vraie API.
class FauxServeur {
  final comptes = <String, List<Map<String, Object?>>>{};
  final requetes = <String>[];
  final sessionsFermees = <String>[];
  var enPanne = false;

  /// Retient la prochaine réponse d'envoi jusqu'à ce qu'il soit complété.
  Completer<void>? retenue;

  late final http.Client client = MockClient(_repondre);

  Future<http.Response> _repondre(http.Request requete) async {
    requetes.add('${requete.method} ${requete.url.path}');
    if (enPanne) throw http.ClientException('réseau coupé');
    final corps = requete.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(requete.body) as Map<String, dynamic>;
    final compte = requete.headers['authorization']?.substring(7);
    switch ('${requete.method} ${requete.url.path}') {
      case 'POST /v1/auth/google':
        final sub = corps['idToken'] as String;
        comptes.putIfAbsent('id-$sub', () => []);
        return _json({
          'userId': 'id-$sub',
          'accessToken': 'id-$sub',
          'refreshToken': 'r-$sub',
        });
      case 'POST /v1/auth/deconnexion':
        sessionsFermees.add(corps['refreshToken'] as String);
        return _json({'ok': true});
      case 'POST /v1/evenements':
        final journal = comptes[compte]!;
        final connus = {for (final e in journal) e['event_id']};
        for (final e in corps['evenements'] as List) {
          final evenement = Map<String, Object?>.from(e as Map);
          if (connus.add(evenement['event_id'])) journal.add(evenement);
        }
        await retenue?.future;
        return _json({'dernierSeq': journal.length});
      case 'GET /v1/evenements':
        final journal = comptes[compte]!;
        final depuis = int.parse(requete.url.queryParameters['depuis']!);
        return _json({
          'evenements': journal.sublist(depuis),
          'prochainSeq': journal.length,
          'encore': false,
        });
      case 'DELETE /v1/compte':
        comptes.remove(compte);
        return _json({'ok': true});
    }
    return http.Response('', 404);
  }

  http.Response _json(Object corps) =>
      http.Response.bytes(utf8.encode(jsonEncode(corps)), 200);
}
