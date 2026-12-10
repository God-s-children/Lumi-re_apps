// LUM-074 : les cas limites de la section 11 de la feuille de route
// (PROG-10 à 12) : arrêt brutal, abandon, livre à un seul niveau épuisé,
// rejeu sans pool, révision d'un livre couvert, mise à jour du corpus
// pendant une série, import d'une sauvegarde, horloge modifiée ; plus la
// double confirmation de la remise à zéro.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

import '../support/journal_builder.dart';

var _n = 0;

/// Les champs communs d'un événement, à la date [when].
EventStamp stamp(DateTime when) => (
  eventId: 'evt-${(_n++).toString().padLeft(4, '0')}',
  profileId: 'profil-1',
  deviceId: 'appareil-1',
  occurredAt: when,
  corpusVersion: markSampleCorpusVersion,
  generatorVersion: FakeSeriesGenerator.generatorVersion,
);

/// La réponse à [q], dans [series].
AnswerEvent repondre(
  Series series,
  Question q,
  DateTime when, {
  bool correct = true,
}) => JournalEvent.answer(
  eventId: 'evt-${(_n++).toString().padLeft(4, '0')}',
  profileId: 'profil-1',
  deviceId: 'appareil-1',
  occurredAt: when,
  corpusVersion: q.corpusVersion,
  generatorVersion: q.generatorVersion,
  seriesId: series.id,
  seriesKind: series.kind,
  bookId: series.bookId,
  level: series.level,
  fingerprint: q.fingerprint,
  patternId: q.patternId,
  supportVerseIds: q.supportVerseIds,
  status: correct ? AnswerStatus.correct : AnswerStatus.incorrect,
) as AnswerEvent;

/// Les faits du livre d'après le corpus d'exemple : niveau 1 = les 7
/// versets de Marc 4, niveau 2 = Marc 1.1–3.
BookFacts faitsMarc({
  int levelCount = 2,
  List<String> sansEligibilite = const [],
}) {
  bool garde(String id) => !sansEligibilite.contains(id);
  return BookFacts(
    bookId: 'Mark',
    levelCount: levelCount,
    gridRowByLevel: {for (var l = 1; l <= levelCount; l++) l: l},
    eligibleVerseIdsByLevel: {
      1: [
        for (var v = 35; v <= 41; v++)
          if (garde('Mark.4.$v')) 'Mark.4.$v',
      ],
      if (levelCount > 1)
        2: [
          for (var v = 1; v <= 3; v++)
            if (garde('Mark.1.$v')) 'Mark.1.$v',
        ],
    },
  );
}

void main() {
  const generateur = FakeSeriesGenerator();
  late Series serie;
  late InMemorySeriesStore stockage;
  late InMemoryEventStore journal;

  setUp(() async {
    stockage = InMemorySeriesStore();
    journal = InMemoryEventStore();
    serie = (await generateur.buildSeries(
      const SeriesRequest(
        seriesId: 'serie-1',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 0,
      ),
    ))!;
    // Démarrage : la série entière est enregistrée avec son événement.
    await stockage.save(serie);
    await journal.append(seriesStarted(serie, stamp(at(0))));
  });

  Future<BookState> etat() async =>
      projectJournal(await journal.all()).book('Mark');

  test('arrêt brutal pendant une question : reprise au même point', () async {
    for (var i = 0; i < 3; i++) {
      await journal.append(repondre(serie, serie.questions[i], at(0, i + 1)));
    }
    // L'application est tuée pendant la 4e question, puis relancée : on
    // relit la série enregistrée et le journal.
    final relue = (await stockage.load('serie-1'))!;
    expect(relue, serie); // mêmes questions, mêmes empreintes
    final e = await etat();
    expect(resumeIndex(relue, e), 3);
    expect(unansweredQuestions(relue, e), serie.questions.sublist(3));
    expect(discoverySeriesInProgress(e, 1)?.seriesId, 'serie-1');
    // La question interrompue n'a marqué aucun verset.
    expect(
      e.seen.containsKey(serie.questions[3].supportVerseIds.first),
      isFalse,
    );
  });

  test('toutes les questions répondues : la série peut se terminer', () async {
    for (final (i, q) in serie.questions.indexed) {
      await journal.append(repondre(serie, q, at(0, i + 1)));
    }
    expect(resumeIndex(serie, await etat()), isNull);
    await journal.append(seriesCompleted(serie, stamp(at(0, 30))));
    await persistSeries(stockage, serie.copyWith(state: SeriesState.passed));
    expect(await stockage.load('serie-1'), isNull);
    final e = await etat();
    expect(
      seriesStateOf(
        e.series['serie-1']!,
        gridRow: 3,
        questionCount: serie.questions.length,
      ),
      SeriesState.passed,
    );
  });

  test(
    'abandon : non validée, seules les questions répondues comptent',
    () async {
      await journal.append(repondre(serie, serie.questions[0], at(0, 1)));
      await journal.append(repondre(serie, serie.questions[1], at(0, 2)));
      await journal.append(seriesAbandoned(serie, stamp(at(0, 3))));
      final e = await etat();
      final record = e.series['serie-1']!;
      expect(
        seriesStateOf(record, gridRow: 3, questionCount: 7),
        SeriesState.abandoned,
      );
      expect(e.seen.keys.toSet(), {
        ...serie.questions[0].supportVerseIds,
        ...serie.questions[1].supportVerseIds,
      });
      expect(passedDiscoverySeries(e, faitsMarc(), 1), 0);
      // Plus aucune série en cours : une nouvelle série de découverte peut
      // commencer (sur un niveau assez grand pour ne pas être épuisé).
      expect(discoverySeriesInProgress(e, 1), isNull);
      expect(canStartDiscoverySeries(e, facts(perLevel: 100), 1), isTrue);
    },
  );

  test('livre à un seul niveau épuisé dès la première série', () async {
    final unNiveau = faitsMarc(levelCount: 1);
    // Les versets de Marc 4 de la série : il en reste moins de 5 non vus.
    for (final (i, q) in serie.questions.indexed) {
      if (q.supportVerseIds.first.startsWith('Mark.4.')) {
        await journal.append(repondre(serie, q, at(0, i + 1)));
      }
    }
    final e = await etat();
    expect(isExhausted(e, unNiveau, 1), isTrue);
    expect(levelStates(e, unNiveau), {1: LevelState.completed});
    expect(canStartDiscoverySeries(e, unNiveau, 1), isFalse);
  });

  test('rejeu demandé alors que le pool est insuffisant', () async {
    final tous = [for (final q in serie.questions) ...q.supportVerseIds];
    final rejeu = await generateur.buildSeries(
      SeriesRequest(
        seriesId: 'serie-2',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 1,
        seenVerseIds: tous,
      ),
    );
    expect(rejeu, isNull); // niveau épuisé : pas de série, pas d'erreur
  });

  test('révision sur un livre déjà couvert', () async {
    // Toutes les questions répondues, la première fausse.
    for (final (i, q) in serie.questions.indexed) {
      await journal.append(repondre(serie, q, at(0, i + 1), correct: i > 0));
    }
    final faits = BookFacts(
      bookId: 'Mark',
      levelCount: 1,
      gridRowByLevel: const {1: 3},
      eligibleVerseIdsByLevel: {
        1: [for (final q in serie.questions) ...q.supportVerseIds],
      },
    );
    final avant = await etat();
    expect(bookProgress(avant, faits).state, BookProgressState.covered);
    final dus = dueItems(avant, at(2));
    expect(dus, hasLength(1));
    // La révision du verset raté ne change rien à la couverture.
    final revision = serie.copyWith(id: 'rev-1', kind: SeriesKind.review);
    await journal.append(repondre(revision, serie.questions.first, at(2)));
    final apres = await etat();
    expect(bookProgress(apres, faits), bookProgress(avant, faits));
    expect(apres.revision[dus.single.verseId]!.box, 2);
  });

  test('mise à jour du corpus pendant une série', () async {
    await journal.append(repondre(serie, serie.questions[0], at(0, 1)));
    final v1 = faitsMarc();
    final vuAvant = coverageProgress(await etat(), v1).seenEligibleCount;
    expect(vuAvant, greaterThan(0));
    // Corpus v2 : le verset vu devient non éligible.
    final vu = serie.questions[0].supportVerseIds.first;
    final v2 = faitsMarc(sansEligibilite: [vu]);
    final e = await etat();
    expect(e.seen.containsKey(vu), isTrue); // vu, et le reste
    expect(coverageProgress(e, v2).seenEligibleCount, vuAvant - 1);
    expect(coverageProgress(e, v2).eligibleCount, 9);
    // La série en cours se termine avec ses questions déjà générées.
    final relue = (await stockage.load('serie-1'))!;
    expect(relue.questions, serie.questions);
    expect(resumeIndex(relue, e), 1);
  });

  test('import d\'une sauvegarde par-dessus un profil existant', () async {
    await journal.append(repondre(serie, serie.questions[0], at(0, 1)));
    // Sur un autre appareil, une sauvegarde avec d'autres réponses, et un
    // événement en commun.
    final sauvegarde = [
      ...await journal.all(),
      repondre(serie, serie.questions[1], at(0, 2)),
    ];
    final ajoutes = await journal.appendAll(sauvegarde);
    expect(ajoutes, 1);
    expect(await journal.appendAll(sauvegarde), 0); // réimporter : rien
    expect(projectJournal(await journal.all()), projectJournal(sauvegarde));
  });

  test('horloge de l\'appareil modifiée : rien n\'est bloqué', () async {
    // Une réponse datée dans le futur (horloge avancée), puis une autre
    // datée normalement (horloge remise à l'heure).
    await journal.append(
      repondre(serie, serie.questions[0], at(30), correct: false),
    );
    await journal.append(
      repondre(serie, serie.questions[1], at(0, 5), correct: false),
    );
    final e = await etat();
    expect(e.seen, hasLength(2));
    // Les échéances partent de occurredAt : l'une est due, l'autre attend.
    expect(dueItems(e, at(2)), hasLength(1));
    expect(dueItems(e, at(31)), hasLength(2));
    // L'ordre d'arrivée ne change rien.
    expect(
      projectJournal((await journal.all()).reversed),
      projectJournal(await journal.all()),
    );
  });

  group('remise à zéro (PROG-12)', () {
    test('deux confirmations du même livre sont nécessaires', () {
      var c = const ResetConfirmation.none();
      c = c.confirm('Mark');
      expect(c.isConfirmed, isFalse);
      c = c.confirm('Mark');
      expect(c.isConfirmed, isTrue);
      // Changer de livre ou annuler désarme la demande.
      expect(
        const ResetConfirmation.none()
            .confirm('Mark')
            .confirm('Gen')
            .isConfirmed,
        isFalse,
      );
      expect(
        const ResetConfirmation.none().confirm('Mark').cancel().isConfirmed,
        isFalse,
      );
    });

    test('le livre repart de zéro, le journal est gardé', () async {
      await journal.append(repondre(serie, serie.questions[0], at(0, 1)));
      await journal.append(bookReset('Mark', stamp(at(1))));
      final e = await etat();
      expect(e.seen, isEmpty);
      expect(e.series, isEmpty);
      expect(await journal.all(), hasLength(3));
    });
  });
}
