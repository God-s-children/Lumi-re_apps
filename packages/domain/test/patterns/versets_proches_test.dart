// LUM-110 : deux personnes du même nom dans un verset, et versets presque
// identiques dans deux épisodes.
library;

import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../series/discovery_fixture.dart';

Verse _verse(String id, String text) {
  final parts = id.split('.');
  return Verse(
    id: id,
    bookId: parts[0],
    chapter: int.parse(parts[1]),
    number: int.parse(parts[2]),
    text: text,
    normalizedText: normaliser(text),
  );
}

Mention _mention(String verseId, int start, String form, String entityId) =>
    Mention(
      verseId: verseId,
      start: start,
      end: start + form.length - 1,
      form: form,
      entityId: entityId,
    );

void main() {
  group('un nom, deux personnes dans le même verset', () {
    // « Marie de Magdala et l’autre Marie étaient là » (Matthieu 27:61).
    final magdala = _mention('Matt.27.61', 0, 'Marie', 'PERS:marie-de-magdala');
    final autre = _mention(
      'Matt.27.61',
      27,
      'Marie',
      'PERS:marie-mere-de-jacques',
    );

    test('aucune des deux ne sert de question', () {
      expect(singleReferentMentions([magdala, autre]), isEmpty);
    });

    test('une autre personne du verset sert encore', () {
      final jean = _mention('Matt.27.61', 40, 'Jean', 'PERS:jean-apotre');
      expect(singleReferentMentions([magdala, jean, autre]), [jean]);
    });

    test('le même nom dans un autre verset sert encore', () {
      final seule = _mention('Matt.1.18', 5, 'Marie', 'PERS:marie-mere');
      expect(singleReferentMentions([magdala, autre, seule]), [seule]);
    });

    test('la même personne nommée deux fois sert encore', () {
      final a = _mention('Gen.12.1', 0, 'Abram', 'PERS:abraham');
      final b = _mention('Gen.12.1', 30, 'Abram', 'PERS:abraham');
      expect(singleReferentMentions([a, b]), [a, b]);
    });

    test('dans une série : ni « Qui… ? » ni vrai ou faux', () async {
      Future<int> questions({required bool sameName}) async {
        var n = 0;
        for (final row in [3, 7]) {
          final gen = DiscoverySeriesGenerator(
            discoveryCorpus(
              gridRow: row,
              verseCount: 12,
              sameName: sameName,
              speeches: false,
            ),
          );
          for (var i = 0; i < 100; i++) {
            final s = await gen.buildSeries(
              discoveryRequest(bookId: 'Demo', index: i),
            );
            for (final q in s?.questions ?? const <Question>[]) {
              if (q.prompt.contains('désign')) n++;
            }
          }
        }
        return n;
      }

      expect(await questions(sameName: false), greaterThan(0));
      expect(await questions(sameName: true), 0);
    });
  });

  group('versets presque identiques', () {
    final conserver = _verse(
      'Matt.10.39',
      'Celui qui conservera sa vie la perdra, et celui qui perdra sa vie à '
          'cause de moi la retrouvera.',
    );
    final sauver = _verse(
      'Matt.16.25',
      'Car celui qui voudra sauver sa vie la perdra, mais celui qui la '
          'perdra à cause de moi la trouvera.',
    );
    final pluie = _verse(
      'Matt.7.25',
      'La pluie est tombée, les torrents sont venus, les vents ont soufflé et '
          'se sont jetés contre cette maison.',
    );
    final court = _verse('Matt.8.1', 'Jésus dit:');
    final court2 = _verse('Matt.9.1', 'Jésus dit:');
    final livre = BookVerseChoices(
      verses: [pluie, court, court2, conserver, sauver],
      ineligibleIds: const {},
      sensitiveIds: const {},
    );

    test('reconnus dans les deux sens', () {
      expect(livre.closeTo(conserver), {'Matt.16.25'});
      expect(livre.closeTo(sauver), {'Matt.10.39'});
      expect(livre.closeTo(pluie), isEmpty);
    });

    test('un verset très court ne ressemble à rien de précis', () {
      expect(livre.closeTo(court), isEmpty);
    });

    Pericope episode(String titre, String debut, String fin) => Pericope(
      id: 'PER:$debut',
      bookId: 'Matt',
      title: titre,
      firstVerseId: debut,
      lastVerseId: fin,
    );
    final episodes = [
      episode('La maison', 'Matt.7.24', 'Matt.7.29'),
      episode('Le lépreux', 'Matt.8.1', 'Matt.8.4'),
      episode('L’épée et la croix', 'Matt.10.34', 'Matt.10.39'),
      episode('Les épis', 'Matt.12.1', 'Matt.12.8'),
      episode('Renoncer à soi-même', 'Matt.16.24', 'Matt.16.28'),
      episode('La transfiguration', 'Matt.17.1', 'Matt.17.9'),
    ];

    Set<String> titres({required Set<String> closeVerseIds, int row = 1}) => {
      for (var seed = 0; seed < 60; seed++)
        if (generateEpisode(
              verse: conserver,
              bookPericopes: episodes,
              gridRow: row,
              seed: seed,
              corpusVersion: 't',
              closeVerseIds: closeVerseIds,
            )
            case final q?)
          for (final c in (q.answerKey as ChoiceAnswerKey).choices) c.label,
    };

    test('l’épisode du verset voisin n’est jamais une mauvaise réponse', () {
      expect(titres(closeVerseIds: const {}), contains('Renoncer à soi-même'));
      for (final row in [1, 3, 5]) {
        final proposes = titres(closeVerseIds: {'Matt.16.25'}, row: row);
        expect(proposes, contains('L’épée et la croix'));
        expect(proposes, isNot(contains('Renoncer à soi-même')));
      }
    });

    test('trop peu d’épisodes sûrs : pas de question', () {
      expect(
        generateEpisode(
          verse: conserver,
          bookPericopes: [episodes[2], episodes[4]],
          gridRow: 1,
          seed: 1,
          corpusVersion: 't',
          closeVerseIds: {'Matt.16.25'},
        ),
        isNull,
      );
    });
  });
}
