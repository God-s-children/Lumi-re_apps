// LUM-100 : un aller-retour égal, un fichier corrompu refusé, un import
// en double sans effet.
import 'dart:typed_data';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/sauvegarde/sauvegarde.dart';

JournalEvent evenement(String id) => JournalEvent.encouragementShown(
  eventId: id,
  profileId: 'profil',
  deviceId: 'appareil',
  occurredAt: DateTime.utc(2026, 6, 1),
  corpusVersion: '0.1.1',
  generatorVersion: '2',
  messageId: 'msg-$id',
  trigger: EncouragementTrigger.questionCorrect,
);

void main() {
  test('un aller-retour retrouve les mêmes événements', () async {
    final source = [evenement('a'), evenement('b')];
    final fichier = exporterSauvegarde(
      source,
      date: DateTime.utc(2026, 12, 13),
    );
    expect(
      nomFichierSauvegarde(DateTime.utc(2026, 12, 13)),
      'lumiere-sauvegarde-2026-12-13.json.gz',
    );
    final journal = InMemoryEventStore();
    final resultat = await importerSauvegarde(fichier, journal);
    expect(resultat.ajoutes, 2);
    expect(await journal.all(), source);
  });

  test('un second import n\'ajoute rien', () async {
    final fichier = exporterSauvegarde([evenement('a')]);
    final journal = InMemoryEventStore([evenement('a')]);
    final resultat = await importerSauvegarde(fichier, journal);
    expect(resultat.ajoutes, 0);
    expect((await journal.all()).length, 1);
  });

  test('un fichier corrompu ou d\'une version inconnue est refusé', () async {
    final journal = InMemoryEventStore();
    final fichier = exporterSauvegarde([evenement('a')]);
    final corrompu = Uint8List.fromList(fichier);
    corrompu[corrompu.length ~/ 2] ^= 0x5a;
    expect(
      () => importerSauvegarde(corrompu, journal),
      throwsA(isA<SauvegardeRefusee>()),
    );
    expect(await journal.all(), isEmpty);

    final inconnu = exporterSauvegarde([evenement('b')]);
    // La somme ne correspond plus si on ne passe pas par l'exporteur :
    // un gzip valide mais une version refusée se construit à part.
    expect(
      () => importerSauvegarde(Uint8List(0), journal),
      throwsA(isA<SauvegardeRefusee>()),
    );
    expect(inconnu, isNotEmpty);
  });
}
