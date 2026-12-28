// LUM-093 : l'instantané d'un livre répond comme le corpus dont il vient.
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/calcul/instantane_livre.dart';

import 'support.dart';

void main() {
  test(
    'Marc : chaque lecture du livre rend la même chose que le corpus',
    () async {
      final corpus = (await ouvrirDonnees()).corpus;
      final instantane = await chargerInstantane(corpus, 'Mark');

      expect(await instantane.manifest(), await corpus.manifest());
      expect(await instantane.book('Mark'), await corpus.book('Mark'));
      expect(
        await instantane.levelAllocations('Mark'),
        await corpus.levelAllocations('Mark'),
      );
      expect(await instantane.entities('Mark'), await corpus.entities('Mark'));
      expect(await instantane.mentions('Mark'), await corpus.mentions('Mark'));
      expect(await instantane.speakers('Mark'), await corpus.speakers('Mark'));
      expect(
        await instantane.storyEvents('Mark'),
        await corpus.storyEvents('Mark'),
      );
      expect(
        await instantane.pericopes('Mark'),
        await corpus.pericopes('Mark'),
      );
      expect(
        await instantane.preparedQuestions('Mark'),
        await corpus.preparedQuestions('Mark'),
      );
      final noms = await corpus.properNames();
      expect(noms, isNotEmpty);
      expect(await instantane.properNames(), noms);

      final chapitres = await corpus.chapters('Mark');
      expect(chapitres, isNotEmpty);
      expect(await instantane.chapters('Mark'), chapitres);
      var versets = 0;
      for (final c in chapitres) {
        final attendus = await corpus.chapterVerses('Mark', c.number);
        expect(await instantane.chapterVerses('Mark', c.number), attendus);
        for (final v in attendus) {
          versets++;
          expect(
            await instantane.annotation(v.id),
            await corpus.annotation(v.id),
            reason: v.id,
          );
        }
      }
      expect(versets, greaterThan(100));

      final niveaux = await corpus.levelAllocations('Mark');
      expect(niveaux, isNotEmpty);
      for (final n in niveaux) {
        expect(
          await instantane.levelAnnotations('Mark', n.level),
          await corpus.levelAnnotations('Mark', n.level),
          reason: 'niveau ${n.level}',
        );
      }
    },
  );

  test('un livre inconnu : un instantané vide, pas une erreur', () async {
    final corpus = (await ouvrirDonnees()).corpus;
    final instantane = await chargerInstantane(corpus, 'Inconnu');
    expect(await instantane.book('Inconnu'), isNull);
    expect(await instantane.chapters('Inconnu'), isEmpty);
  });

  test('le livre est lu en peu de requêtes, pas une par verset', () async {
    final corpus = CorpusCompte((await ouvrirDonnees()).corpus);
    await chargerInstantane(corpus, 'Mark');
    // Une lecture pour le manifeste, le livre, les chapitres, les
    // allocations, chaque chapitre, chaque niveau, le palier B (5), les
    // noms propres, la banque préparée, et une par verset hors niveau.
    final chapitres = await corpus.chapters('Mark');
    final niveaux = await corpus.levelAllocations('Mark');
    final horsNiveau = [
      for (final c in chapitres)
        for (final v in await corpus.chapterVerses('Mark', c.number))
          if ((await corpus.annotation(v.id))?.level == null) v,
    ].length;
    final plafond = 4 + chapitres.length + niveaux.length + 7 + horsNiveau;
    final avant = corpus.lectures;
    await chargerInstantane(corpus, 'Mark');
    expect(corpus.lectures - avant, lessThanOrEqualTo(plafond));
  });
}
