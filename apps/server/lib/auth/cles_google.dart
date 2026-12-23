import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

/// Les clés de Google n'ont pas pu être lues : on ne peut ni accepter ni
/// refuser un jeton. Ce n'est pas la faute de la personne.
class ClesIndisponibles implements Exception {}

/// Les clés publiques de Google, gardées le temps que Google indique
/// (LUM-140). Il les change régulièrement : aucune n'est écrite en dur.
class ClesGoogle {
  ClesGoogle({Uri? adresse, DateTime Function()? maintenant})
    : adresse = adresse ?? Uri.https('www.googleapis.com', '/oauth2/v3/certs'),
      _maintenant = maintenant ?? DateTime.now;

  final Uri adresse;
  final DateTime Function() _maintenant;

  /// Au plus une lecture par minute, même si l'on nous envoie des jetons aux
  /// clés inventées ou si Google ne répond pas.
  static const _entreDeuxLectures = Duration(minutes: 1);
  static const _delai = Duration(seconds: 5);

  Map<String, JWTKey> _cles = const {};
  DateTime? _valablesJusqua;
  DateTime? _derniereLecture;
  Future<void>? _lecture;

  /// La clé [kid], ou `null` si Google ne la publie pas.
  Future<JWTKey?> cle(String kid) async {
    final fin = _valablesJusqua;
    final perimees = fin == null || !_maintenant().isBefore(fin);
    if (perimees || !_cles.containsKey(kid)) {
      await (_lecture ??= _lire().whenComplete(() => _lecture = null));
    }
    // Google injoignable : les clés déjà lues servent encore.
    if (_cles.isEmpty) throw ClesIndisponibles();
    return _cles[kid];
  }

  Future<void> _lire() async {
    final maintenant = _maintenant();
    final derniere = _derniereLecture;
    if (derniere != null &&
        maintenant.difference(derniere) < _entreDeuxLectures) {
      return;
    }
    _derniereLecture = maintenant;
    final client = HttpClient()..connectionTimeout = _delai;
    try {
      final (corps, duree) = await _telecharger(client).timeout(_delai);
      final lues = {
        for (final cle in (jsonDecode(corps) as Map)['keys'] as List)
          if (cle case {'kid': final String kid, 'kty': 'RSA'})
            kid: JWTKey.fromJWK(Map<String, dynamic>.from(cle)),
      };
      if (lues.isEmpty) return;
      _cles = lues;
      _valablesJusqua = maintenant.add(duree);
    } on Object {
      // On garde ce qu'on a, et on réessaiera dans une minute.
    } finally {
      client.close(force: true);
    }
  }

  Future<(String, Duration)> _telecharger(HttpClient client) async {
    final reponse = await (await client.getUrl(adresse)).close();
    if (reponse.statusCode != 200) {
      throw HttpException('clés Google : ${reponse.statusCode}');
    }
    final cache = reponse.headers.value(HttpHeaders.cacheControlHeader) ?? '';
    final duree = RegExp(r'max-age=(\d+)').firstMatch(cache)?.group(1);
    final age = reponse.headers.value(HttpHeaders.ageHeader) ?? '';
    final secondes =
        (int.tryParse(duree ?? '') ?? 3600) - (int.tryParse(age) ?? 0);
    return (
      await utf8.decodeStream(reponse),
      Duration(seconds: secondes.clamp(60, 24 * 3600)),
    );
  }
}
