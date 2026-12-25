// LUM-100 : un aller-retour redonne le même pourcentage et les mêmes
// révisions ; un fichier corrompu ou d'une version inconnue est refusé ; un
// import en double est sans effet.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/sauvegarde/sauvegarde.dart';

final _debut = DateTime.utc(2026, 12, 1, 8);

JournalEvent reponse(int n, {AnswerStatus statut = AnswerStatus.correct}) =>
    JournalEvent.answer(
      eventId: 'reponse-$n',
      profileId: 'profil',
      deviceId: 'appareil',
      occurredAt: _debut.add(Duration(minutes: n)),
      corpusVersion: '0.1.1',
      generatorVersion: '3',
      seriesId: 'serie',
      seriesKind: SeriesKind.discovery,
      bookId: 'Mark',
      level: 1,
      fingerprint: 'fp-$n',
      patternId: PatternId.fillBlankChoice,
      supportVerseIds: ['Mark.1.$n'],
      status: statut,
    );

final JournalEvent encouragement = JournalEvent.encouragementShown(
  eventId: 'encouragement',
  profileId: 'profil',
  deviceId: 'appareil',
  occurredAt: _debut.add(const Duration(hours: 1)),
  corpusVersion: '0.1.1',
  generatorVersion: '3',
  messageId: 'message',
  trigger: EncouragementTrigger.questionCorrect,
);

Uint8List exporter(List<JournalEvent> evenements) =>
    exporterSauvegarde(evenements, date: DateTime.utc(2026, 12, 13));

/// Le fichier, une fois son contenu modifié sans refaire l'empreinte.
Uint8List modifier(
  Uint8List fichier,
  void Function(Map<String, dynamic> document) changer,
) {
  final document = jsonDecode(
    utf8.decode(GZipDecoder().decodeBytes(fichier)),
  ) as Map<String, dynamic>;
  changer(document);
  return Uint8List.fromList(
    GZipEncoder().encode(utf8.encode(jsonEncode(document))),
  );
}

Matcher refus(MotifRefus motif) =>
    throwsA(isA<SauvegardeRefusee>().having((r) => r.motif, 'motif', motif));

void main() {
  final journal = [
    for (var n = 1; n <= 12; n++)
      reponse(
        n,
        statut: n % 4 == 0 ? AnswerStatus.incorrect : AnswerStatus.correct,
      ),
    encouragement,
  ];

  test('un aller-retour garde les événements, la progression et les '
      'révisions', () async {
    final arrivee = InMemoryEventStore();
    final ajoutees = await importerSauvegarde(exporter(journal), arrivee);

    expect(ajoutees, 12, reason: 'les réponses seules sont comptées');
    expect(await arrivee.all(), journal);

    final avant = (await LiveJournal.open(InMemoryEventStore(journal))).state;
    final apres = (await LiveJournal.open(arrivee)).state;
    expect(apres.book('Mark'), avant.book('Mark'));
    final plusTard = _debut.add(const Duration(days: 30));
    expect(dueItems(avant.book('Mark'), plusTard), isNotEmpty);
    expect(
      dueItems(apres.book('Mark'), plusTard),
      dueItems(avant.book('Mark'), plusTard),
    );
  });

  test('un second import n\'ajoute rien', () async {
    final arrivee = InMemoryEventStore();
    await importerSauvegarde(exporter(journal), arrivee);
    expect(await importerSauvegarde(exporter(journal), arrivee), 0);
    expect(await arrivee.all(), journal);
  });

  test('l\'import complète ce qui est déjà là, sans rien effacer', () async {
    final arrivee = InMemoryEventStore([reponse(1), reponse(99)]);
    final ajoutees = await importerSauvegarde(
      exporter([reponse(1), reponse(2)]),
      arrivee,
    );
    expect(ajoutees, 1);
    expect(
      {for (final e in await arrivee.all()) e.eventId},
      {'reponse-1', 'reponse-2', 'reponse-99'},
    );
  });

  test('un journal vide s\'exporte et se relit', () {
    expect(lireSauvegarde(exporter([])), isEmpty);
  });

  test('un fichier abîmé ou étranger est refusé, sans rien écrire', () async {
    final bon = exporter(journal);
    final octetChange = Uint8List.fromList(bon);
    octetChange[bon.length ~/ 2] ^= 0x5a;
    final fichiers = {
      'vide': Uint8List(0),
      'texte': Uint8List.fromList(utf8.encode('bonjour')),
      'coupé': Uint8List.sublistView(bon, 0, bon.length ~/ 2),
      'octet changé': octetChange,
      'autre JSON': Uint8List.fromList(GZipEncoder().encode(utf8.encode('{}'))),
      'réponse retouchée': modifier(
        bon,
        (d) => ((d['events'] as List).first as Map)['status'] = 'incorrect',
      ),
      'événement retiré': modifier(
        bon,
        (d) => (d['events'] as List).removeLast(),
      ),
    };
    for (final MapEntry(key: nom, value: octets) in fichiers.entries) {
      final arrivee = InMemoryEventStore();
      await expectLater(
        importerSauvegarde(octets, arrivee),
        refus(MotifRefus.illisible),
        reason: nom,
      );
      expect(await arrivee.all(), isEmpty, reason: nom);
    }
  });

  test('une version inconnue est refusée, et le dit', () {
    final futur = modifier(exporter(journal), (d) => d['format'] = 2);
    expect(() => lireSauvegarde(futur), refus(MotifRefus.versionInconnue));
  });

  test('une sauvegarde intacte avec un patron plus récent demande la mise à '
      'jour, sans rien écrire', () async {
    final evenements = [
      {...reponse(1).toJson(), 'pattern_id': 'verse_ending'},
    ];
    final futur = modifier(exporter([reponse(1)]), (d) {
      d['events'] = evenements;
      d['sha256'] = '${sha256.convert(utf8.encode(jsonEncode(evenements)))}';
    });
    final arrivee = InMemoryEventStore();
    await expectLater(
      importerSauvegarde(futur, arrivee),
      refus(MotifRefus.versionInconnue),
    );
    expect(await arrivee.all(), isEmpty);
  });

  test('le nom du fichier porte la date', () {
    expect(
      nomFichierSauvegarde(DateTime(2026, 3, 7)),
      'lumiere-sauvegarde-2026-03-07.json.gz',
    );
  });
}
