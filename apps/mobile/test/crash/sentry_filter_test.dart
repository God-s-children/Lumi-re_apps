import 'package:lumiere/crash/filtre_sentry.dart';
import 'package:test/test.dart';

void main() {
  test('beforeSend retire la saisie, le profil et l\'adresse IP', () {
    final filtre = filtrerAvantEnvoi({
      'message': 'erreur',
      'user': {'id': 'profil-1', 'ip_address': '203.0.113.8', 'email': 'a@b.c'},
      'request': {'data': 'réponse saisie'},
      'extra': {'profileId': 'profil-1', 'saisie': 'Abraham', 'journal': '…'},
    });
    expect(filtre!['message'], 'erreur');
    expect((filtre['user'] as Map).containsKey('id'), isFalse);
    expect((filtre['user'] as Map).containsKey('ip_address'), isFalse);
    expect((filtre['user'] as Map).containsKey('email'), isFalse);
    expect(filtre.containsKey('request'), isFalse);
    final extra = filtre['extra'] as Map;
    expect(extra.containsKey('profileId'), isFalse);
    expect(extra.containsKey('saisie'), isFalse);
    expect(extra.containsKey('journal'), isFalse);
  });
}
