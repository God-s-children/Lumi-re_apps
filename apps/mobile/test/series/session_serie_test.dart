// LUM-097, critère : la réponse est enregistrée dans le journal au moment
// où on la valide. Et la série se reprend au même point (PROG-10).
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/series/session_serie.dart';

import 'reponses.dart';

void main() {
  late InMemoryEventStore journal;
  late DataLayer donnees;
  late AnswerValidator validateur;
  var n = 0;

  setUp(() async {
    journal = InMemoryEventStore();
    final corpus = InMemoryCorpus.markSample();
    donnees = DataLayer(
      corpus: corpus,
      events: journal,
      series: InMemorySeriesStore(),
      storage: 'mémoire',
      close: () async {},
    );
    validateur = LexicalAnswerValidator(
      ProperNameLexicon(await corpus.properNames()),
    );
  });

  Future<SessionSerie?> ouvrir() => SessionSerie.ouvrir(
    donnees: donnees,
    generateur: const FakeSeriesGenerator(),
    validateur: validateur,
    idLivre: 'Mark',
    niveau: 1,
    nouvelId: () => 'id-${n++}',
    maintenant: () => DateTime.utc(2026, 12, 10, 9).add(Duration(minutes: n)),
  );

  test('une série en cours dont le texte a disparu est abandonnée', () async {
    final premiere = (await ouvrir())!;
    await donnees.series.delete(premiere.serie.id);
    final suite = (await ouvrir())!;
    expect(suite.serie.id, isNot(premiere.serie.id));
    final types = [
      for (final e in await journal.all())
        if (e is SeriesEvent && e.seriesId == premiere.serie.id)
          e.seriesEventType,
    ];
    expect(types, [SeriesEventType.started, SeriesEventType.abandoned]);
  });

  test('le démarrage inscrit la série, avec son nombre de questions', () async {
    final s = (await ouvrir())!;
    final debut = (await journal.all()).single as SeriesEvent;
    expect(debut.seriesEventType, SeriesEventType.started);
    expect(
      debut.questionCount,
      FakeSeriesGenerator.sampleQuestions().length,
    );
    expect(s.index, 0);
    expect(s.versets.keys, containsAll(s.question.supportVerseIds));
  });

  test('la réponse est dans le journal dès sa validation', () async {
    final s = (await ouvrir())!;
    final r = await s.valider(bonneReponse(s.question));
    expect(r.status, AnswerStatus.correct);
    final reponse = (await journal.all()).whereType<AnswerEvent>().single;
    expect(reponse.fingerprint, s.question.fingerprint);
    expect(reponse.status, AnswerStatus.correct);
    expect(reponse.supportVerseIds, s.question.supportVerseIds);
    // Valider deux fois la même question n'ajoute rien.
    await s.valider(bonneReponse(s.question));
    expect((await journal.all()).whereType<AnswerEvent>(), hasLength(1));
  });

  test('une réponse fausse est inscrite aussi, comme fausse', () async {
    final s = (await ouvrir())!;
    // Le faux générateur commence par TROU_CHOIX : un mauvais choix.
    final r = await s.valider(const UserAnswer.choice(choiceIndex: 0));
    expect(r.status, AnswerStatus.incorrect);
    expect(
      (await journal.all()).whereType<AnswerEvent>().single.status,
      AnswerStatus.incorrect,
    );
  });

  test('après un arrêt, la série reprend à la question suivante', () async {
    final premiere = (await ouvrir())!;
    await premiere.valider(bonneReponse(premiere.question));
    await premiere.suivante();
    await premiere.valider(bonneReponse(premiere.question));
    // L'application est fermée ici, puis relancée.
    final reprise = (await ouvrir())!;
    expect(reprise.serie.id, premiere.serie.id);
    expect(reprise.index, 2);
    expect(reprise.question, premiere.serie.questions[2]);
  });

  test(
    'toutes les questions répondues : la série est terminée et validée',
    () async {
      final s = (await ouvrir())!;
      while (!s.toutesRepondues) {
        await s.valider(bonneReponse(s.question));
        await s.suivante();
      }
      expect(s.finie, isTrue);
      expect(s.justes, FakeSeriesGenerator.sampleQuestions().length);
      final etat = projectJournal(await journal.all()).book('Mark');
      expect(
        seriesStateOf(
          etat.series[s.serie.id]!,
          gridRow: 3,
          questionCount: s.serie.questions.length,
        ),
        SeriesState.passed,
      );
      // Tous les versets du faux générateur sont vus : plus de série.
      expect(await ouvrir(), isNull);
    },
  );

  test('abandon : la série n\'est pas validée', () async {
    final s = (await ouvrir())!;
    await s.valider(bonneReponse(s.question));
    await s.abandonner();
    final etat = projectJournal(await journal.all()).book('Mark');
    expect(etat.series[s.serie.id]!.outcome, SeriesEventType.abandoned);
    // Une nouvelle série commence ensuite (sans les versets vus).
    final suivante = (await ouvrir())!;
    expect(suivante.serie.id, isNot(s.serie.id));
    expect(
      suivante.serie.questions.any(
        (q) => q.supportVerseIds.any(s.question.supportVerseIds.contains),
      ),
      isFalse,
    );
  });
}
