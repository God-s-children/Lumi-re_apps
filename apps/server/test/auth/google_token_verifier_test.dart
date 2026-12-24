import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:test/test.dart';

import 'cles.dart';

void main() {
  const audience = 'client-web-test';
  final verificateur = VerificateurGoogle(
    clePubliquePem: clePubliqueTest,
    audience: audience,
  );

  String jeton({
    String aud = audience,
    String iss = 'accounts.google.com',
    Duration validite = const Duration(minutes: 5),
    String? alt,
  }) {
    final emis = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: aud,
      sub: 'google-sub-1',
      email: 'personne@example.com',
      issuer: iss,
      validite: validite,
    );
    if (alt == null) return emis;
    final morceaux = emis.split('.');
    return '${morceaux[0]}.${morceaux[1]}.$alt';
  }

  test('un jeton signé par la clé de test est accepté', () async {
    final identite = await verificateur.verifier(jeton());
    expect(identite.sub, 'google-sub-1');
    expect(identite.email, 'personne@example.com');
  });

  test('un jeton expiré est refusé', () {
    expect(
      () =>
          verificateur.verifier(jeton(validite: const Duration(seconds: -30))),
      throwsA(isA<JWTException>()),
    );
  });

  test('une audience ou un émetteur incorrects sont refusés', () {
    expect(
      () => verificateur.verifier(jeton(aud: 'autre-client')),
      throwsA(isA<JWTException>()),
    );
    expect(
      () => verificateur.verifier(jeton(iss: 'https://exemple.invalid')),
      throwsA(isA<JWTException>()),
    );
  });

  test('une adresse non vérifiée est refusée', () {
    final brut = idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: audience,
      sub: 'google-sub-1',
      email: 'personne@example.com',
      emailVerifie: false,
    );
    expect(() => verificateur.verifier(brut), throwsA(isA<JWTException>()));
  });

  test('une signature altérée est refusée', () {
    expect(
      () => verificateur.verifier(jeton(alt: 'signature-fausse')),
      throwsA(isA<JWTException>()),
    );
  });
}
