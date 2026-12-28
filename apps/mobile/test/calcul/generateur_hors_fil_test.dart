// LUM-093 : le générateur hors du fil d'interface construit la même série
// que le générateur appelé directement sur le corpus (GEN-01), dans un
// autre isolat comme par étapes.
import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/calcul/generateur_hors_fil.dart';

import 'support.dart';

/// L'exécuteur du Web, rejoué sur la VM : même fil, par étapes.
class ExecuteurParEtapes implements Executeur {
  @override
  Future<R> executer<Q, R>(Calcul<Q, R> calcul, Q argument) async {
    await rendreLaMain();
    return calcul(argument);
  }

  @override
  bool get partageLeFil => true;
}

GenerateurHorsFil horsFil(CorpusRepository corpus, Executeur executeur) =>
    GenerateurHorsFil(
      corpus: () async => corpus,
      fabrique: vraiGenerateur,
      executeur: executeur,
      version: generatorVersion,
    );

/// Une demande de révision sur les versets d'une série de découverte dont
/// toutes les réponses étaient fausses, cinq jours plus tard.
Future<SeriesRequest> revision(SeriesGenerator direct) async {
  final serie = (await direct.buildSeries(decouverte(0)))!;
  final quand = DateTime.utc(2026, 12);
  final journal = <JournalEvent>[
    for (final (i, q) in serie.questions.indexed)
      JournalEvent.answer(
        eventId: 'r$i',
        profileId: 'profil',
        deviceId: 'appareil',
        occurredAt: quand.add(Duration(minutes: i)),
        corpusVersion: 'v',
        generatorVersion: generatorVersion,
        seriesId: serie.id,
        seriesKind: SeriesKind.discovery,
        bookId: 'Mark',
        level: 1,
        fingerprint: q.fingerprint,
        patternId: q.patternId,
        supportVerseIds: q.supportVerseIds,
        status: AnswerStatus.incorrect,
      ),
  ];
  final etat = projectJournal(journal).book('Mark');
  final dus = dueItems(etat, quand.add(const Duration(days: 5)));
  expect(dus.length, greaterThanOrEqualTo(reviewMinDueItems));
  return SeriesRequest(
    seriesId: 'revision-0',
    profileId: 'profil',
    bookId: 'Mark',
    level: 1,
    kind: SeriesKind.review,
    index: 0,
    dueItems: dus,
    servedFingerprints: [for (final q in serie.questions) q.fingerprint],
  );
}

void main() {
  // Génération Mark complète (direct + hors-fil) : au-delà des 30 s par défaut.
  for (final (nom, executeur) in [
    ('dans un autre isolat (Android)', executeurDeLaPlateforme()),
    ('par étapes dans le même fil (Web)', ExecuteurParEtapes()),
  ]) {
    group(nom, () {
      test(
        'découverte : la même série que le générateur direct',
        () async {
          final corpus = (await ouvrirDonnees()).corpus;
          final direct = DiscoverySeriesGenerator(corpus);
          final generateur = horsFil(corpus, executeur);
          var series = 0;
          for (final niveau in [1, 2]) {
            for (var index = 0; index < 4; index++) {
              final attendue = await direct.buildSeries(
                decouverte(index, niveau: niveau),
              );
              final obtenue = await generateur.buildSeries(
                decouverte(index, niveau: niveau),
              );
              expect(obtenue, attendue, reason: 'niveau $niveau, série $index');
              if (attendue != null) series++;
            }
          }
          // Le test compare de vraies séries, pas des absences de série.
          expect(series, greaterThanOrEqualTo(4));
        },
        timeout: const Timeout(Duration(minutes: 2)),
      );

      test(
        'révision : la même série que le générateur direct',
        () async {
          final corpus = (await ouvrirDonnees()).corpus;
          final direct = DiscoverySeriesGenerator(corpus);
          final demande = await revision(direct);
          final attendue = await direct.buildSeries(demande);
          expect(attendue, isNotNull);
          expect(
            await horsFil(corpus, executeur).buildSeries(demande),
            attendue,
          );
        },
        timeout: const Timeout(Duration(minutes: 2)),
      );

      test('niveau épuisé : pas de série, comme en direct', () async {
        final corpus = (await ouvrirDonnees()).corpus;
        final tousVus = [
          for (final c in await corpus.chapters('Mark'))
            for (final v in await corpus.chapterVerses('Mark', c.number)) v.id,
        ];
        final demande = decouverte(0).copyWith(seenVerseIds: tousVus);
        expect(
          await DiscoverySeriesGenerator(corpus).buildSeries(demande),
          isNull,
        );
        expect(await horsFil(corpus, executeur).buildSeries(demande), isNull);
      });
    });
  }

  test('le livre n\'est lu qu\'une fois : les séries suivantes ne font '
      'plus aucune requête', () async {
    final corpus = CorpusCompte((await ouvrirDonnees()).corpus);
    final generateur = horsFil(corpus, executeurDeLaPlateforme());
    await generateur.buildSeries(decouverte(0));
    final apresLaPremiere = corpus.lectures;
    expect(apresLaPremiere, greaterThan(0));
    await generateur.buildSeries(decouverte(1));
    await generateur.buildSeries(decouverte(2));
    expect(corpus.lectures, apresLaPremiere);
  });

  test('deux demandes en même temps : une seule lecture du livre', () async {
    final seul = CorpusCompte((await ouvrirDonnees()).corpus);
    await horsFil(seul, const ExecuteurDirect()).buildSeries(decouverte(0));

    final corpus = CorpusCompte((await ouvrirDonnees()).corpus);
    final generateur = horsFil(corpus, const ExecuteurDirect());
    await Future.wait([
      generateur.buildSeries(decouverte(0)),
      generateur.buildSeries(decouverte(1)),
    ]);
    expect(corpus.lectures, seul.lectures);
  });

  test('une lecture en échec n\'est pas gardée : la demande suivante '
      'relit le livre', () async {
    final corpus = CorpusCompte((await ouvrirDonnees()).corpus)..panne = true;
    final generateur = horsFil(corpus, const ExecuteurDirect());
    await expectLater(generateur.buildSeries(decouverte(0)), throwsStateError);
    expect(await generateur.buildSeries(decouverte(0)), isNotNull);
  });

  test('par étapes : le générateur rend la main entre deux questions, et '
      'la série ne change pas', () async {
    final corpus = (await ouvrirDonnees()).corpus;
    final attendue = (await DiscoverySeriesGenerator(corpus)
        .buildSeries(decouverte(0)))!;
    var pauses = 0;
    final obtenue = await DiscoverySeriesGenerator(
      corpus,
      pause: () async => pauses++,
    ).buildSeries(decouverte(0));
    expect(obtenue, attendue);
    expect(pauses, attendue.questions.length - 1);
  });

  test('la version annoncée est celle du générateur', () async {
    final corpus = (await ouvrirDonnees()).corpus;
    expect(
      horsFil(corpus, const ExecuteurDirect()).version,
      DiscoverySeriesGenerator(corpus).version,
    );
  });
}
