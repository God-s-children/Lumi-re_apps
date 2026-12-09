// LUM-099 : la série de révision dans la session. Elle ne s'ouvre qu'avec
// 5 versets dus au moins (PROG-09), porte sur ces versets, ne repose pas
// une question déjà posée (GEN-09), et son bilan compte les boîtes.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/series/session_serie.dart';

import 'reponses.dart';
import 'revision_support.dart';

void main() {
  late InMemoryEventStore journal;
  late DataLayer donnees;
  late AnswerValidator validateur;
  late GenerateurRevision generateur;
  var n = 0;

  final jour0 = DateTime.utc(2026, 12, 10, 9);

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
    generateur = GenerateurRevision();
  });

  /// Ouvre la révision [jours] jours après les réponses fausses.
  Future<SessionSerie?> ouvrir({
    int jours = 2,
    BankEncouragementEngine? banque,
  }) => SessionSerie.ouvrirRevision(
    donnees: donnees,
    generateur: generateur,
    validateur: validateur,
    encouragements: banque,
    idLivre: 'Mark',
    nouvelId: () => 'id-${(n++).toString().padLeft(4, '0')}',
    maintenant: () => jour0.add(Duration(days: jours, minutes: n)),
  );

  Future<void> manquer(Iterable<String> versets) =>
      journal.appendAll([for (final v in versets) reponseFausse(v, jour0)]);

  group('ouverture (PROG-09)', () {
    test('4 versets dus : pas de révision, rien au journal', () async {
      await manquer(cinqVersets.take(4));
      expect(await ouvrir(), isNull);
      expect(generateur.derniereDemande, isNull);
      expect((await journal.all()).whereType<SeriesEvent>(), isEmpty);
    });

    test('5 versets manqués le jour même : pas encore dus', () async {
      await manquer(cinqVersets);
      expect(await ouvrir(jours: 0), isNull);
    });

    test('5 versets dus : une série de révision sur ces versets', () async {
      await manquer(cinqVersets);
      final s = (await ouvrir())!;
      expect(s.serie.kind, SeriesKind.review);
      expect(s.serie.questions, hasLength(5));
      expect({
        for (final q in s.serie.questions) ...q.supportVerseIds,
      }, cinqVersets.toSet());
      final debut = (await journal.all()).whereType<SeriesEvent>().single;
      expect(debut.seriesKind, SeriesKind.review);
      expect(debut.seriesEventType, SeriesEventType.started);
      expect(debut.questionCount, 5);
    });

    test(
      'la demande donne les versets dus et les questions déjà posées',
      () async {
        await manquer(cinqVersets);
        await ouvrir();
        final demande = generateur.derniereDemande!;
        expect(demande.kind, SeriesKind.review);
        expect(demande.index, 0);
        expect({
          for (final i in demande.dueItems) i.verseId,
        }, cinqVersets.toSet());
        expect(demande.servedFingerprints.toSet(), {
          for (final v in cinqVersets) 'ancienne-$v',
        });
      },
    );
  });

  group('bilan de révision', () {
    test('tout juste : 5 versets avancent d\'une boîte', () async {
      await manquer(cinqVersets);
      final s = (await ouvrir())!;
      while (!s.toutesRepondues) {
        await s.valider(bonneReponse(s.question));
        await s.suivante();
      }
      final b = s.bilan!;
      expect(b.kind, SeriesKind.review);
      expect(b.score, 5);
      expect(b.advancedVerses, 5);
      expect(b.backToFirstBoxVerses, 0);
      // Une révision ne change pas la couverture, ne franchit aucun palier.
      expect(b.percentBefore, b.percentAfter);
      expect((await journal.all()).whereType<MilestoneEvent>(), isEmpty);
      // Les réponses sont bien des réponses de révision (Leitner).
      final reponses = (await journal.all()).whereType<AnswerEvent>().where(
        (e) => e.seriesId == s.serie.id,
      );
      expect(reponses, hasLength(5));
      expect(reponses.every((e) => e.seriesKind == SeriesKind.review), isTrue);
    });

    test('une réponse fausse : le verset repart en boîte 1', () async {
      await manquer(cinqVersets);
      final s = (await ouvrir())!;
      var premiere = true;
      while (!s.toutesRepondues) {
        // La première question de l'extrait est à choix : 0 est faux.
        await s.valider(
          premiere
              ? const UserAnswer.choice(choiceIndex: 0)
              : bonneReponse(s.question),
        );
        premiere = false;
        await s.suivante();
      }
      expect(s.bilan!.score, 4);
      expect(s.bilan!.advancedVerses, 4);
      expect(s.bilan!.backToFirstBoxVerses, 1);
    });

    test('l\'encouragement est celui d\'une révision terminée', () async {
      await manquer(cinqVersets);
      final banque = BankEncouragementEngine.published([
        for (final t in EncouragementTrigger.values)
          EncouragementMessage(
            id: '${t.name}_01',
            trigger: t,
            text: 'Message ${t.name}.',
            active: true,
          ),
      ]);
      final s = (await ouvrir(banque: banque))!;
      while (!s.toutesRepondues) {
        await s.valider(bonneReponse(s.question));
        await s.suivante();
      }
      expect(
        [for (final m in s.encouragementsBilan) m.trigger],
        [EncouragementTrigger.reviewCompleted],
      );
    });

    test('une fois revus, les versets ne sont plus dus', () async {
      await manquer(cinqVersets);
      final s = (await ouvrir())!;
      while (!s.toutesRepondues) {
        await s.valider(bonneReponse(s.question));
        await s.suivante();
      }
      expect(await ouvrir(), isNull);
    });
  });

  test(
    'reprise : la révision commencée reprend à la question suivante',
    () async {
      await manquer(cinqVersets);
      final s = (await ouvrir())!;
      await s.valider(bonneReponse(s.question));
      await s.suivante();
      await s.valider(bonneReponse(s.question));
      await s.suivante();
      final reprise = (await ouvrir())!;
      expect(reprise.serie.id, s.serie.id);
      expect(reprise.index, 2);
      expect(reprise.justes, 2);
      // Une seule série commencée dans le journal.
      expect(
        (await journal.all()).whereType<SeriesEvent>().where(
          (e) => e.seriesEventType == SeriesEventType.started,
        ),
        hasLength(1),
      );
    },
  );
}
