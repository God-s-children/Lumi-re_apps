// LUM-040 : InMemoryCorpus répond comme le futur corpus SQLite, et ses
// positions pointent sur le texte exact.
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  final corpus = InMemoryCorpus.markSample();

  test('livre, chapitres et versets de Marc', () async {
    final marc = (await corpus.book('Mark'))!;
    expect(marc.shortName, 'Marc');
    expect(marc.hasTierB, isTrue);
    expect(await corpus.book('Xyz'), isNull);
    expect((await corpus.chapterVerses('Mark', 4)).map((v) => v.number), [
      35,
      36,
      37,
      38,
      39,
      40,
      41,
    ]);
    final demandes = await corpus.verses(['Mark.4.39', 'Mark.1.1', 'Inconnu']);
    expect(demandes.map((v) => v.id), ['Mark.1.1', 'Mark.4.39']);
  });

  test('budget d\'un niveau : versets éligibles de ce niveau', () async {
    final niveau1 = await corpus.levelAnnotations('Mark', 1);
    expect(niveau1, hasLength(7));
    expect(niveau1.every((a) => a.eligible && a.level == 1), isTrue);
    expect(await corpus.levelAnnotations('Mark', 3), isEmpty);
  });

  test('les positions désignent le texte exact', () async {
    final textes = {for (final v in corpus.allVerses) v.id: v.text};
    String extrait(String id, int debut, int fin) =>
        textes[id]!.substring(debut, fin + 1);
    final a = (await corpus.annotation('Mark.4.40'))!;
    expect(
      extrait(
        'Mark.4.40',
        a.maskableWords.single.start,
        a.maskableWords.single.end,
      ),
      'foi',
    );
    for (final m in await corpus.mentions('Mark')) {
      expect(extrait(m.verseId, m.start, m.end), m.form);
    }
    final paroles = await corpus.speakers('Mark');
    expect(
      paroles.map((s) => extrait(s.verseId, s.start, s.end)),
      contains('Silence! Tais-toi!'),
    );
    for (final e in await corpus.storyEvents('Mark')) {
      expect(textes[e.keyVerseId], contains(e.label));
    }
  });

  test('palier B : entités citées dans le livre, épisodes', () async {
    final entites = await corpus.entities('Mark');
    expect(entites.map((e) => e.displayName), contains('Les disciples'));
    expect(await corpus.entities('Gen'), isEmpty);
    expect(
      (await corpus.pericopes('Mark')).map((p) => p.title),
      contains('La tempête apaisée'),
    );
  });
}
