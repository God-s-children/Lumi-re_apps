import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

import 'cles_google.dart';

/// Identité lue dans un ID token Google (LUM-140).
class IdentiteGoogle {
  const IdentiteGoogle({
    required this.sub,
    required this.email,
    this.givenName,
    this.name,
  });

  final String sub;
  final String email;
  final String? givenName;
  final String? name;
}

/// Vérifie la signature RS256, l'émetteur, l'audience et l'expiration.
///
/// En production, la clé est celle que Google publie et que le jeton nomme
/// ([VerificateurGoogle.enLigne]). Les tests donnent une clé locale.
class VerificateurGoogle {
  VerificateurGoogle({required String clePubliquePem, required String audience})
    : this._((_) async => RSAPublicKey(clePubliquePem.trim()), audience);

  VerificateurGoogle.enLigne({
    required ClesGoogle cles,
    required String audience,
  }) : this._((kid) async => kid == null ? null : cles.cle(kid), audience);

  VerificateurGoogle._(this._cle, this.audience);

  final Future<JWTKey?> Function(String? kid) _cle;
  final String audience;

  static const emetteurs = {
    'accounts.google.com',
    'https://accounts.google.com',
  };

  /// Lève une [JWTException] si le jeton est refusé, [ClesIndisponibles] si
  /// les clés de Google ne peuvent pas être lues.
  Future<IdentiteGoogle> verifier(
    String idToken, {
    DateTime? maintenant,
  }) async {
    final JWT jwt;
    try {
      final entete = JWT.decode(idToken).header;
      if (entete?['alg'] != 'RS256') throw JWTException('algorithme refusé');
      final kid = entete?['kid'];
      final cle = await _cle(kid is String ? kid : null);
      if (cle == null) throw JWTException('clé inconnue');
      jwt = JWT.verify(idToken, cle, audience: Audience([audience]));
    } on JWTException {
      rethrow;
    } on ClesIndisponibles {
      rethrow;
    } on Object catch (erreur) {
      throw JWTException('$erreur');
    }
    final emetteur = jwt.payload['iss'];
    if (emetteur is! String || !emetteurs.contains(emetteur)) {
      throw JWTException('émetteur refusé');
    }
    final exp = jwt.payload['exp'];
    final instant =
        (maintenant ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    if (exp is! int || instant >= exp) {
      throw JWTExpiredException();
    }
    final sub = jwt.payload['sub'];
    final email = jwt.payload['email'];
    if (sub is! String || sub.isEmpty || email is! String || email.isEmpty) {
      throw JWTException('jeton incomplet');
    }
    final verifie = jwt.payload['email_verified'];
    if (verifie != true && verifie != 'true') {
      throw JWTException('adresse non vérifiée');
    }
    final given = jwt.payload['given_name'];
    final nom = jwt.payload['name'];
    return IdentiteGoogle(
      sub: sub,
      email: email,
      givenName: given is String ? given : null,
      name: nom is String ? nom : null,
    );
  }
}

/// Émet un ID token de test, signé par [clePriveePem].
String idTokenDeTest({
  required String clePriveePem,
  required String audience,
  required String sub,
  required String email,
  String? givenName,
  String issuer = 'accounts.google.com',
  Duration validite = const Duration(minutes: 5),
  DateTime? maintenant,
  bool emailVerifie = true,
  String? kid,
}) {
  final emis = maintenant ?? DateTime.now().toUtc();
  final jwt = JWT({
    'sub': sub,
    'email': email,
    'email_verified': emailVerifie,
    'given_name': ?givenName,
    'aud': audience,
    'iss': issuer,
    'exp': emis.add(validite).millisecondsSinceEpoch ~/ 1000,
    'iat': emis.millisecondsSinceEpoch ~/ 1000,
  }, header: kid == null ? null : {'kid': kid});
  return jwt.sign(
    RSAPrivateKey(clePriveePem.trim()),
    algorithm: JWTAlgorithm.RS256,
  );
}
