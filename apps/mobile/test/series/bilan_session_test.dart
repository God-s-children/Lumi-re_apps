// LUM-098 : encouragements et bilan dans la session de série. Chaque
// message affiché est inscrit au journal (EncouragementShownEvent) ; les
// paliers franchis le sont aussi (MilestoneEvent), pour qu'un palier ne
// soit célébré qu'une fois.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/series/session_serie.dart';

import 'reponses.dart';

/// Une banque publiée : un message générique par déclencheur.
BankEncouragementEngine banqueComplete() => BankEncouragementEngine.published([
  for (final t in EncouragementTrigger.values)
    EncouragementMessage(
      id: '${t.name}_01',
      trigger: t,
      text: 'Message ${t.name}.',
      active: true,
    ),
]);

/// Un journal qui refuse d'inscrire les encouragements.
class _SansEncouragement extends InMemoryEventStore {
  @override
  Future<bool> append(JournalEvent event) => event is EncouragementShownEvent
      ? throw StateError('journal indisponible')
      : super.append(event);
}

void main() {
  late InMemoryEventStore journal;
  late InMemoryCorpus corpus;
  late DataLayer donnees;
  late AnswerValidator validateur;
  var n = 0;

  setUp(() async {
    journal = InMemoryEventStore();
    corpus = InMemoryCorpus.markSample();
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

  Future<SessionSerie> ouvrir({BankEncouragementEngine? banque}) async =>
      (await SessionSerie.ouvrir(
        donnees: donnees,
        generateur: const FakeSeriesGenerator(),
        validateur: validateur,
        encouragements: banque,
        idLivre: 'Mark',
        niveau: 1,
        nouvelId: () => 'id-${(n++).toString().padLeft(4, '0')}',
        maintenant: () =>
            DateTime.utc(2026, 12, 10, 9).add(Duration(minutes: n)),
      ))!;

  Future<List<EncouragementShownEvent>> affiches() async =>
      (await journal.all()).whereType<EncouragementShownEvent>().toList();

  /// Répond juste à toutes les questions ; [bilan] : passe aussi la
  /// dernière, ce qui termine la série.
  Future<void> toutJuste(SessionSerie s, {bool bilan = true}) async {
    while (!s.toutesRepondues) {
      await s.valider(bonneReponse(s.question));
      if (s.derniere && !bilan) return;
      await s.suivante();
    }
  }

  group('après chaque question', () {
    test('réponse juste : un message, inscrit au journal', () async {
      final s = await ouvrir(banque: banqueComplete());
      await s.valider(bonneReponse(s.question));
      expect(s.encouragement?.trigger, EncouragementTrigger.questionCorrect);
      expect(s.encouragement?.text, 'Message questionCorrect.');
      final inscrit = (await affiches()).single;
      expect(inscrit.messageId, 'questionCorrect_01');
      expect(inscrit.trigger, EncouragementTrigger.questionCorrect);
      // Le message de la question suivante repart de zéro.
      await s.suivante();
      expect(s.encouragement, isNull);
    });

    test('encouragement refusé par le journal : valider de nouveau '
        'n\'inscrit pas deux fois la réponse', () async {
      journal = _SansEncouragement();
      donnees = DataLayer(
        corpus: corpus,
        events: journal,
        series: InMemorySeriesStore(),
        storage: 'mémoire',
        close: () async {},
      );
      final s = await ouvrir(banque: banqueComplete());
      final reponse = bonneReponse(s.question);
      await expectLater(s.valider(reponse), throwsStateError);
      expect((await s.valider(reponse)).status, AnswerStatus.correct);
      expect((await journal.all()).whereType<AnswerEvent>(), hasLength(1));
      expect(s.justes, 1);
    });

    test('réponse fausse : le message des réponses fausses', () async {
      final s = await ouvrir(banque: banqueComplete());
      await s.valider(const UserAnswer.choice(choiceIndex: 0));
      expect(s.encouragement?.trigger, EncouragementTrigger.questionIncorrect);
    });

    test(
      'banque vide (rien de relu) : aucun message, rien au journal',
      () async {
        final s = await ouvrir(banque: BankEncouragementEngine.published([]));
        await s.valider(bonneReponse(s.question));
        expect(s.encouragement, isNull);
        await toutJuste(s);
        expect(s.encouragementsBilan, isEmpty);
        expect(await affiches(), isEmpty);
        // Le bilan, lui, est là.
        expect(s.bilan, isNotNull);
      },
    );
  });

  group('fin de série', () {
    test('bilan : score, seuil, pourcentage avant et après', () async {
      final s = await ouvrir(banque: banqueComplete());
      await toutJuste(s);
      final b = s.bilan!;
      expect(b.score, 7);
      expect(b.total, 7);
      expect(b.thresholdPercent, 60);
      expect(b.passed, isTrue);
      expect(b.percentBefore, 0);
      expect(b.percentAfter, greaterThan(0));
      final fin = (await journal.all()).whereType<SeriesEvent>().last;
      expect(fin.seriesEventType, SeriesEventType.completed);
    });

    test('paliers inscrits, et plus jamais nouveaux ensuite', () async {
      final s = await ouvrir(banque: banqueComplete());
      await toutJuste(s);
      final paliers = (await journal.all()).whereType<MilestoneEvent>();
      expect(s.bilan!.newMilestones, isNotEmpty);
      expect([for (final p in paliers) p.threshold], s.bilan!.newMilestones);

      // Le même calcul, sur le journal tel qu'il est maintenant : plus aucun
      // palier nouveau, donc plus de message de palier.
      final again = seriesReport(
        series: s.serie,
        facts: await loadBookFacts(corpus, 'Mark'),
        journal: await journal.byBook('Mark'),
      );
      expect(again.newMilestones, isEmpty);
      expect(
        seriesEncouragementContexts(again, eventId: 'x').map((c) => c.trigger),
        isNot(contains(EncouragementTrigger.coverageMilestone)),
      );
    });

    test('2 encouragements au plus, palier d\'abord, tous inscrits', () async {
      final s = await ouvrir(banque: banqueComplete());
      await toutJuste(s);
      final bilan = s.encouragementsBilan;
      expect(bilan.length, inInclusiveRange(1, 2));
      expect(bilan.first.trigger, EncouragementTrigger.coverageMilestone);
      final inscrits = (await affiches())
          .where((e) => e.trigger != EncouragementTrigger.questionCorrect)
          .map((e) => e.messageId);
      expect(inscrits, [for (final m in bilan) m.messageId]);
    });

    test('un abandon n\'a pas de bilan', () async {
      final s = await ouvrir(banque: banqueComplete());
      await s.valider(bonneReponse(s.question));
      await s.abandonner();
      expect(s.bilan, isNull);
      expect((await journal.all()).whereType<MilestoneEvent>(), isEmpty);
    });
  });

  group('reprise', () {
    test('le score repris compte les réponses déjà données', () async {
      final s = await ouvrir();
      await s.valider(bonneReponse(s.question));
      await s.suivante();
      await s.valider(bonneReponse(s.question));
      await s.suivante();
      expect(s.justes, 2);
      final reprise = await ouvrir();
      expect(reprise.index, s.index);
      expect(reprise.justes, s.justes);
    });

    test('toutes les réponses données avant la fermeture : le bilan', () async {
      final s = await ouvrir();
      await toutJuste(s, bilan: false);
      expect(s.finie, isFalse);
      final reprise = await ouvrir();
      expect(reprise.finie, isTrue);
      expect(reprise.bilan?.score, 7);
      final fins = (await journal.all()).whereType<SeriesEvent>().where(
        (e) => e.seriesEventType == SeriesEventType.completed,
      );
      expect(fins, hasLength(1));
    });
  });
}
