import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Jeton d'accès HS256, valable 15 minutes (LUM-143).
class JetonAcces {
  const JetonAcces({required this.userId, required this.deviceId});

  final String userId;
  final String deviceId;
}

String emettreAcces({
  required String userId,
  required String deviceId,
  required String secret,
  DateTime? maintenant,
  Duration duree = const Duration(minutes: 15),
}) {
  final emis = maintenant ?? DateTime.now().toUtc();
  final exp = emis.add(duree).millisecondsSinceEpoch ~/ 1000;
  final entete = _b64(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
  final corps = _b64(
    utf8.encode(jsonEncode({'sub': userId, 'dev': deviceId, 'exp': exp})),
  );
  final signature = _signer('$entete.$corps', secret);
  return '$entete.$corps.$signature';
}

JetonAcces? lireAcces(String jeton, String secret, {DateTime? maintenant}) {
  final morceaux = jeton.split('.');
  if (morceaux.length != 3) return null;
  final attendu = _signer('${morceaux[0]}.${morceaux[1]}', secret);
  if (!_egal(attendu, morceaux[2])) return null;
  final Map<String, Object?> charge;
  try {
    charge = Map<String, Object?>.from(
      jsonDecode(utf8.decode(_b64Inverse(morceaux[1]))) as Map,
    );
  } on Object {
    return null;
  }
  final exp = charge['exp'];
  final instant = maintenant ?? DateTime.now().toUtc();
  if (exp is! int) return null;
  if (instant.millisecondsSinceEpoch ~/ 1000 >= exp) return null;
  final sub = charge['sub'];
  final dev = charge['dev'];
  if (sub is! String || dev is! String) return null;
  return JetonAcces(userId: sub, deviceId: dev);
}

/// 256 bits aléatoires, encodés pour le transport. Seul le SHA-256 est stocké.
String jetonAleatoire() {
  final octets = Uint8List.fromList(
    List<int>.generate(32, (_) => Random.secure().nextInt(256)),
  );
  return base64Url.encode(octets).replaceAll('=', '');
}

Uint8List hacherJeton(String jeton) =>
    Uint8List.fromList(sha256.convert(utf8.encode(jeton)).bytes);

String uuidV4() {
  final octets = List<int>.generate(16, (_) => Random.secure().nextInt(256));
  return _uuid(octets, version: 0x40);
}

String _uuid(List<int> source, {required int version}) {
  final octets = source.sublist(0, 16);
  octets[6] = (octets[6] & 0x0f) | version;
  octets[8] = (octets[8] & 0x3f) | 0x80;
  final hex = octets.map((o) => o.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// L'identifiant d'un nouveau compte (LUM-167). Calculé, il est le même si le
/// compte doit être recréé après une panne : ses appareils le reconnaissent.
/// Le secret empêche de le retrouver depuis un identifiant Google connu,
/// puisque les autres joueurs le voient.
String identifiantCompte(String googleSub, String secret) => _uuid(
  Hmac(sha256, utf8.encode(secret)).convert(utf8.encode(googleSub)).bytes,
  // Version 8 : un UUID dont le contenu nous appartient.
  version: 0x80,
);

String _signer(String contenu, String secret) {
  final mac = Hmac(sha256, utf8.encode(secret));
  return _b64(mac.convert(utf8.encode(contenu)).bytes);
}

String _b64(List<int> octets) => base64Url.encode(octets).replaceAll('=', '');

List<int> _b64Inverse(String valeur) {
  final reste = valeur.length % 4;
  final complete = reste == 0 ? valeur : valeur + ('=' * (4 - reste));
  return base64Url.decode(complete);
}

bool _egal(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}
