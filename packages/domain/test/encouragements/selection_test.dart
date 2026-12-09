// LUM-083 : non-répétition, déterminisme, repli, conditions (score_min,
// category, milestone).
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

/// Un message relu et actif.
EncouragementMessage message(
  String id,
  EncouragementTrigger trigger, {
  EncouragementConditions conditions = const EncouragementConditions(),
  String? text,
}) => EncouragementMessage(
  id: id,
  trigger: trigger,
  conditions: conditions,
  text: text ?? 'Message $id.',
  reviewedBy: 'Relecteur',
  reviewedOn: '2026-12-07',
  active: true,
);

/// Un affichage enregistré dans le journal.
EncouragementShownEvent affiche(String messageId, int minute) =>
    JournalEvent.encouragementShown(
      eventId: 'aff-$minute',
      profileId: 'profil-1',
      deviceId: 'appareil-1',
      occurredAt: DateTime.utc(2026, 12, 7, 20, minute),
      corpusVersion: 'test',
      generatorVersion: 'test',
      messageId: messageId,
      trigger: EncouragementTrigger.questionCorrect,
    ) as EncouragementShownEvent;

void main() {
  late Book marc;
  setUpAll(() async {
    marc = (await InMemoryCorpus.markSample().book('Mark'))!;
  });

  EncouragementContext contexte(
    String eventId, {
    EncouragementTrigger trigger = EncouragementTrigger.questionCorrect,
    int? score,
    int? total,
    String? category,
    int? milestone,
    int? percentage,
  }) => EncouragementContext(
    trigger: trigger,
    eventId: eventId,
    book: marc,
    score: score,
    total: total,
    categoryName: category,
    milestone: milestone,
    percentage: percentage,
  );

  final reussites = [
    for (var i = 1; i <= 8; i++)
      message('qc_$i', EncouragementTrigger.questionCorrect),
  ];

  group('non-répétition', () {
    test('aucune répétition dans une fenêtre de 5', () {
      final moteur = BankEncouragementEngine(reussites);
      final historique = <EncouragementShownEvent>[];
      final suite = <String>[];
      for (var i = 0; i < 200; i++) {
        final m = moteur.select(contexte('e$i'), historique);
        suite.add(m.messageId);
        historique.add(affiche(m.messageId, i));
      }
      for (var i = 5; i < suite.length; i++) {
        expect(
          suite.sublist(i - 5, i),
          isNot(contains(suite[i])),
          reason: 'message $i',
        );
      }
    });

    test('seuls les 5 derniers du même déclencheur sont écartés', () {
      final recents = recentMessageIds(EncouragementTrigger.questionCorrect, [
        for (var i = 0; i < 7; i++) affiche('qc_${i + 1}', i),
      ]);
      expect(recents, {'qc_3', 'qc_4', 'qc_5', 'qc_6', 'qc_7'});
      expect(
        recentMessageIds(EncouragementTrigger.seriesPassed, [
          affiche('qc_1', 0),
        ]),
        isEmpty,
      );
    });
  });

  group('déterminisme', () {
    test('même événement, même message', () {
      final moteur = BankEncouragementEngine(reussites);
      final a = moteur.select(contexte('evt-42'), const []);
      final b = BankEncouragementEngine(reussites.reversed.toList())
          .select(contexte('evt-42'), const []);
      expect(a, b);
    });

    test('le hachage est stable (même valeur dans le navigateur)', () {
      // Valeurs de référence FNV-1a 32 bits.
      expect(stableHash(''), 0x811c9dc5);
      expect(stableHash('a'), 0xe40c292c);
      expect(stableHash('foobar'), 0xbf9cf968);
    });

    test('des événements différents se répartissent sur les messages', () {
      final moteur = BankEncouragementEngine(reussites);
      final choisis = {
        for (var i = 0; i < 100; i++)
          moteur.select(contexte('x$i'), const []).messageId,
      };
      expect(choisis.length, greaterThan(4));
    });
  });

  group('repli', () {
    test('le générique est utilisé quand aucun message n\'est admissible', () {
      final moteur = BankEncouragementEngine([
        message('generique', EncouragementTrigger.seriesPassed),
        message(
          'parfait',
          EncouragementTrigger.seriesPassed,
          conditions: const EncouragementConditions(scoreMin: 0.9),
        ),
      ]);
      // Les deux sont admissibles, mais les deux viennent d'être affichés.
      final historique = [
        for (final (i, id) in ['generique', 'parfait'].indexed)
          JournalEvent.encouragementShown(
            eventId: 'h$i',
            profileId: 'p',
            deviceId: 'd',
            occurredAt: DateTime.utc(2026, 12, 7, 20, i),
            corpusVersion: 't',
            generatorVersion: 't',
            messageId: id,
            trigger: EncouragementTrigger.seriesPassed,
          ) as EncouragementShownEvent,
      ];
      final m = moteur.select(
        contexte(
          'e1',
          trigger: EncouragementTrigger.seriesPassed,
          score: 10,
          total: 10,
        ),
        historique,
      );
      expect(m.messageId, 'generique');
    });

    test('un message dont une variable manque n\'est pas admissible', () {
      final moteur = BankEncouragementEngine([
        message('generique', EncouragementTrigger.seriesFailed),
        message(
          'chiffre',
          EncouragementTrigger.seriesFailed,
          text: '{score}/{total} cette fois.',
        ),
      ]);
      for (var i = 0; i < 20; i++) {
        final m = moteur.select(
          contexte('e$i', trigger: EncouragementTrigger.seriesFailed),
          const [],
        );
        expect(m.messageId, 'generique');
      }
    });

    test('ni message ni repli : erreur explicite', () {
      expect(
        () => BankEncouragementEngine(reussites).select(
          contexte('e', trigger: EncouragementTrigger.levelCompleted),
          const [],
        ),
        throwsStateError,
      );
    });

    test('les brouillons et les messages non relus ne sont jamais choisis', () {
      final moteur = BankEncouragementEngine([
        message('ok', EncouragementTrigger.questionCorrect),
        message(
          'brouillon',
          EncouragementTrigger.questionCorrect,
        ).copyWith(active: false),
        message(
          'non_relu',
          EncouragementTrigger.questionCorrect,
        ).copyWith(reviewedBy: ''),
      ]);
      for (var i = 0; i < 30; i++) {
        expect(moteur.select(contexte('e$i'), const []).messageId, 'ok');
      }
    });
  });

  group('conditions', () {
    test('score_min et score_max (part de bonnes réponses)', () {
      const c = EncouragementConditions(scoreMin: 0.9);
      expect(conditionsMatch(c, contexte('e', score: 9, total: 10)), isTrue);
      expect(conditionsMatch(c, contexte('e', score: 8, total: 10)), isFalse);
      expect(conditionsMatch(c, contexte('e')), isFalse);
      const d = EncouragementConditions(scoreMax: 0.5);
      expect(conditionsMatch(d, contexte('e', score: 5, total: 10)), isTrue);
      expect(conditionsMatch(d, contexte('e', score: 6, total: 10)), isFalse);
    });

    test('category', () {
      const c = EncouragementConditions(category: 'Évangiles');
      expect(conditionsMatch(c, contexte('e', category: 'Évangiles')), isTrue);
      expect(conditionsMatch(c, contexte('e', category: 'Épîtres')), isFalse);
    });

    test('milestone', () {
      final moteur = BankEncouragementEngine([
        message(
          'palier_generique',
          EncouragementTrigger.coverageMilestone,
          text: 'Vous avez étudié {pourcentage} % {livre.formeGenitive}.',
        ),
        message(
          'moitie',
          EncouragementTrigger.coverageMilestone,
          conditions: const EncouragementConditions(milestone: 50),
          text: 'La moitié {livre.formeGenitive} est derrière vous.',
        ),
      ]);
      final moitie = [
        for (var i = 0; i < 20; i++)
          moteur
              .select(
                contexte(
                  'e$i',
                  trigger: EncouragementTrigger.coverageMilestone,
                  milestone: 50,
                  percentage: 50,
                ),
                const [],
              )
              .messageId,
      ];
      expect(moitie.toSet(), {'palier_generique', 'moitie'});
      final dix = moteur.select(
        contexte(
          'e',
          trigger: EncouragementTrigger.coverageMilestone,
          milestone: 10,
          percentage: 10,
        ),
        const [],
      );
      expect(dix.messageId, 'palier_generique');
      expect(dix.text, 'Vous avez étudié 10 % de l’Évangile selon Marc.');
    });
  });

  test('l\'affichage s\'enregistre dans le journal', () {
    final m = BankEncouragementEngine(reussites)
        .select(contexte('e'), const []);
    final e = shownEvent(
      m,
      eventId: 'id',
      profileId: 'p',
      deviceId: 'd',
      occurredAt: DateTime.utc(2026, 12, 7),
      corpusVersion: 'c',
      generatorVersion: 'g',
    );
    expect(e.messageId, m.messageId);
    expect(e.trigger, EncouragementTrigger.questionCorrect);
  });
}
