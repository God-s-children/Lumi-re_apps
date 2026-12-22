import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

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
/// [clePubliquePem] est une clé de test, ou une clé publiée par Google
/// (`https://www.googleapis.com/oauth2/v3/certs`). Le serveur de production
/// injecte les clés mises en cache ; les tests injectent une clé locale.
class VerificateurGoogle {
  VerificateurGoogle({required this.clePubliquePem, required this.audience});

  final String clePubliquePem;
  final String audience;

  static const emetteurs = {
    'accounts.google.com',
    'https://accounts.google.com',
  };

  IdentiteGoogle verifier(String idToken, {DateTime? maintenant}) {
    final JWT jwt;
    try {
      jwt = JWT.verify(
        idToken,
        RSAPublicKey(clePubliquePem.trim()),
        audience: Audience([audience]),
      );
    } on JWTException {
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
  });
  return jwt.sign(
    RSAPrivateKey(clePriveePem.trim()),
    algorithm: JWTAlgorithm.RS256,
  );
}
