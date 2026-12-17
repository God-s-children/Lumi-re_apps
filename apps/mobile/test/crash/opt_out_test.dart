import 'package:lumiere/crash/filtre_sentry.dart';
import 'package:test/test.dart';

void main() {
  test('désactivé, ou sans DSN, aucun envoi', () {
    final sansDsn = EnvoyeurRapports(actif: true, dsn: '');
    sansDsn.envoyer({'message': 'x', 'extra': {'saisie': 'secret'}});
    expect(sansDsn.envois, isEmpty);

    final desactive = EnvoyeurRapports(actif: false, dsn: 'https://exemple.invalid/1');
    desactive.envoyer({'message': 'x'});
    expect(desactive.envois, isEmpty);

    final actif = EnvoyeurRapports(actif: true, dsn: 'https://exemple.invalid/1');
    actif.envoyer({'message': 'x', 'extra': {'saisie': 'secret'}});
    expect(actif.envois, hasLength(1));
    expect((actif.envois.single['extra'] as Map).containsKey('saisie'), isFalse);
  });
}
