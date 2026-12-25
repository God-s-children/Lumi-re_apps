// LUM-145 : ce qui part de l'appareil, et ce qui arrive du compte.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/sync/journal_a_envoyer.dart';

JournalEvent reponse(String id) => JournalEvent.answer(
  eventId: id,
  profileId: 'profil',
  deviceId: 'appareil',
  occurredAt: DateTime.utc(2026, 12, 1),
  corpusVersion: '0.2.1',
  generatorVersion: '4',
  seriesId: 'serie',
  seriesKind: SeriesKind.discovery,
  bookId: 'Mark',
  level: 1,
  fingerprint: 'fp-$id',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: const ['Mark.1.1'],
  status: AnswerStatus.correct,
);

void main() {
  late JournalAEnvoyer journal;
  setUp(
    () => journal = JournalAEnvoyer(
      locaux: [reponse('a'), reponse('b'), reponse('c')],
      synchronises: {'a'},
      refuses: {'b'},
      dernierSeqRecu: 4,
    ),
  );

  test('ni les envoyés ni les refusés ne repartent', () {
    expect(journal.nonSynchronises().map((e) => e['event_id']), ['c']);
  });

  test(
    'un événement reçu deux fois, ou déjà là, ne s\'ajoute qu\'une fois',
    () {
      final d = reponse('d').toJson();
      journal
        ..ajouterRecus([d, reponse('c').toJson()], 6)
        ..ajouterRecus([d], 7);
      expect(journal.recus.map((e) => e.eventId), ['d']);
      expect(journal.nonSynchronises(), isEmpty, reason: 'c est sur le compte');
      expect(journal.seqAGarder, 7);
    },
  );

  for (final (quoi, champ) in [
    ('un événement', {'type': 'type_futur'}),
    ('une réponse à un patron', {'pattern_id': 'verse_ending'}),
  ]) {
    test('$quoi d\'une version plus récente ne bloque pas les autres, et '
        'sera redemandé', () {
      final inconnu = {...reponse('x').toJson(), ...champ};
      journal
        ..ajouterRecus([reponse('d').toJson()], 5)
        ..ajouterRecus([inconnu, reponse('e').toJson()], 7)
        ..ajouterRecus([reponse('f').toJson()], 8);
      expect(journal.recus.map((e) => e.eventId), ['d', 'e', 'f']);
      expect(journal.dernierSeqRecu, 8, reason: 'la réception va au bout');
      expect(journal.seqAGarder, 5, reason: 'on repartira avant l\'inconnu');
    });
  }
}
