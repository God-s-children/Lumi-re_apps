// LUM-065 : compatibilité générateur ↔ validateur ↔ progression ↔
// encouragements (section 2.6). Exécuté sur la VM et dans Chrome :
// `dart test -p vm,chrome -t compatibilite`.
@Tags(['compatibilite'])
library;

import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../series/discovery_fixture.dart';
import 'compat_corpus.dart';

/// Banque minimale active : la banque publiée est encore en brouillon
/// (LUM-084 / LUM-085) ; le test vérifie qu'un message de secours existe
/// pour chaque statut (règle 4).
List<EncouragementMessage> _banqueSecours() => [
  for (final t in [
    EncouragementTrigger.questionCorrect,
    EncouragementTrigger.questionIncorrect,
  ])
    EncouragementMessage(
      id: '${t.name}_secours',
      trigger: t,
      text: t == EncouragementTrigger.questionCorrect
          ? 'Juste ! Vous connaissez bien ce passage.'
          : "Ce n'est pas grave : ce verset reviendra.",
      reviewedBy: 'LUM-065',
      reviewedOn: '2026-12-09',
      active: true,
    ),
];

UserAnswer _bonneReponse(AnswerKey key) => switch (key) {
  ChoiceAnswerKey(:final correctIndex) => UserAnswer.choice(
    choiceIndex: correctIndex,
  ),
  TypingAnswerKey(:final blanks) => UserAnswer.typing(
    blanks: [for (final b in blanks) b.acceptedForms.first],
  ),
  OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
    order: correctOrder,
  ),
  TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(value: isTrue),
  MatchingAnswerKey(:final correctRightIndices) => UserAnswer.matching(
    rightIndices: correctRightIndices,
  ),
};

List<UserAnswer> _distracteurs(AnswerKey key) => switch (key) {
  ChoiceAnswerKey(:final choices, :final correctIndex) => [
    for (var i = 0; i < choices.length; i++)
      if (i != correctIndex) UserAnswer.choice(choiceIndex: i),
  ],
  OrderingAnswerKey(:final correctOrder) => [
    if (correctOrder.length >= 2)
      UserAnswer.ordering(
        order: [
          correctOrder.last,
          ...correctOrder.sublist(0, correctOrder.length - 1),
        ],
      ),
  ],
  TrueFalseAnswerKey(:final isTrue) => [UserAnswer.trueFalse(value: !isTrue)],
  TypingAnswerKey() => const [],
  MatchingAnswerKey(:final correctRightIndices) => [
    if (correctRightIndices.length >= 2)
      UserAnswer.matching(
        rightIndices: [
          correctRightIndices.last,
          ...correctRightIndices.sublist(0, correctRightIndices.length - 1),
        ],
      ),
  ],
};

void _verifierEncouragement({
  required BankEncouragementEngine moteur,
  required EncouragementContext contexte,
  required Iterable<EncouragementShownEvent> historique,
}) {
  final msg = moteur.select(contexte, historique);
  expect(msg.text, isNotEmpty, reason: contexte.trigger.name);
  expect(
    msg.text.contains(RegExp(r'\{[^{}]+\}')),
    isFalse,
    reason: 'variables non remplies : ${msg.text}',
  );
}

/// Parcourt les séries du [corpus] et vérifie les 5 règles §2.6.
/// Renvoie le nombre de séries effectivement produites.
Future<int> _batterie({
  required String libelle,
  required CorpusRepository corpus,
  required String bookId,
  required int seriesParLigne,
}) async {
  final manifest = await corpus.manifest();
  final book = (await corpus.book(bookId))!;
  final allocations = await corpus.levelAllocations(bookId);
  final levels = [
    for (final a in allocations)
      if (a.verseCount > 0) a,
  ];
  expect(levels, isNotEmpty, reason: libelle);

  final names = ProperNameLexicon(await corpus.properNames());
  final validateur = LexicalAnswerValidator(names);
  final gen = DiscoverySeriesGenerator(corpus);
  const tracker = JournalProgressTracker();
  final moteur = BankEncouragementEngine(_banqueSecours());
  final historique = <EncouragementShownEvent>[];

  var produites = 0;
  var eventSeq = 0;
  final journal = <JournalEvent>[];

  for (final allocation in levels) {
    for (var i = 0; i < seriesParLigne; i++) {
      final seriesId = '$libelle-${allocation.level}-$i';
      final series = await gen.buildSeries(
        SeriesRequest(
          seriesId: seriesId,
          profileId: 'compat-065',
          bookId: bookId,
          level: allocation.level,
          kind: SeriesKind.discovery,
          index: i,
        ),
      );
      if (series == null) continue;
      produites++;

      // Règle 5 : ≥ 2 questions à compléter (choix 1–3, saisie 4–10).
      final fills = series.questions.where((q) => q.patternId.hasBlanks);
      expect(
        fills.length,
        greaterThanOrEqualTo(2),
        reason: '$seriesId grille ${allocation.gridRow}',
      );
      if (allocation.gridRow <= 3) {
        expect(
          fills.every((q) => q.patternId == PatternId.fillBlankChoice),
          isTrue,
          reason: seriesId,
        );
      } else if (allocation.gridRow < 10) {
        expect(
          fills.every((q) => q.patternId == PatternId.fillBlankTyped),
          isTrue,
          reason: seriesId,
        );
      }

      for (final q in series.questions) {
        // Règle 1 : même version de corpus que le manifeste.
        expect(
          q.corpusVersion,
          manifest.corpusVersion,
          reason: '$seriesId ${q.fingerprint}',
        );

        // Règle 3 : bonne réponse acceptée.
        final bonne = _bonneReponse(q.answerKey);
        final ok = validateur.validate(q, bonne);
        expect(
          ok.status,
          AnswerStatus.correct,
          reason: '$seriesId ${q.patternId.name} ${q.fingerprint}',
        );

        // TROU_LIBRE : chaque variante du lexique.
        if (q.answerKey case TypingAnswerKey(:final blanks)) {
          for (var bi = 0; bi < blanks.length; bi++) {
            for (final forme in blanks[bi].acceptedForms) {
              final saisies = [
                for (var j = 0; j < blanks.length; j++)
                  j == bi ? forme : blanks[j].acceptedForms.first,
              ];
              final r = validateur.validate(
                q,
                UserAnswer.typing(blanks: saisies),
              );
              expect(
                r.status,
                AnswerStatus.correct,
                reason: '$seriesId variante « $forme »',
              );
            }
          }
        }

        // Distracteurs refusés.
        for (final mauvais in _distracteurs(q.answerKey)) {
          final r = validateur.validate(q, mauvais);
          expect(
            r.status,
            AnswerStatus.incorrect,
            reason: '$seriesId distracteur ${q.patternId.name}',
          );
        }

        // Règle 4 : chaque statut → progression + encouragement.
        for (final statut in AnswerStatus.values) {
          eventSeq++;
          final eventId = 'ans-$eventSeq';
          final event = JournalEvent.answer(
            eventId: eventId,
            profileId: 'compat-065',
            deviceId: 'test',
            occurredAt: DateTime.utc(2026, 12, 9, 0, 0, eventSeq % 60),
            corpusVersion: manifest.corpusVersion,
            generatorVersion: gen.version,
            seriesId: seriesId,
            seriesKind: SeriesKind.discovery,
            bookId: bookId,
            level: allocation.level,
            fingerprint: '${q.fingerprint}-$statut',
            patternId: q.patternId,
            supportVerseIds: q.supportVerseIds,
            status: statut,
          );
          journal.add(event);
          expect(
            tracker.seenVerseIds(bookId, journal),
            containsAll(q.supportVerseIds),
            reason: eventId,
          );

          final trigger = statut == AnswerStatus.correct
              ? EncouragementTrigger.questionCorrect
              : EncouragementTrigger.questionIncorrect;
          final contexte = EncouragementContext(
            trigger: trigger,
            eventId: eventId,
            book: book,
            level: allocation.level,
            seriesIndex: i,
          );
          _verifierEncouragement(
            moteur: moteur,
            contexte: contexte,
            historique: historique,
          );
          final affiche = moteur.select(contexte, historique);
          historique.add(
            JournalEvent.encouragementShown(
              eventId: 'enc-$eventSeq',
              profileId: 'compat-065',
              deviceId: 'test',
              occurredAt: DateTime.utc(2026, 12, 9, 0, 1, eventSeq % 60),
              corpusVersion: manifest.corpusVersion,
              generatorVersion: gen.version,
              messageId: affiche.messageId,
              trigger: trigger,
            ) as EncouragementShownEvent,
          );
          if (historique.length > 20) {
            historique.removeRange(0, historique.length - 20);
          }
        }
      }
    }
  }

  expect(produites, greaterThan(0), reason: '$libelle : aucune série produite');
  return produites;
}

void main() {
  group('1 000 séries (graines fixes, toutes les lignes)', () {
    test('fixture découverte : graines fixes × 10 lignes', () async {
      // VM : 100 × 10 = 1 000 (ticket). Chrome/dart2js : 20 × 10 = 200
      // (mêmes règles, coût JS trop élevé pour 1 000 dans le budget CI).
      final parLigne = identical(1, 1.0) ? 20 : 100;
      var total = 0;
      for (var row = 1; row <= 10; row++) {
        final corpus = discoveryCorpus(
          gridRow: row,
          verseCount: 40,
          hasTierB: true,
          chapterCount: 6,
          levelCount: 1,
        );
        total += await _batterie(
          libelle: 'demo-row-$row',
          corpus: corpus,
          bookId: 'Demo',
          seriesParLigne: parLigne,
        );
      }
      expect(total, parLigne * 10);
    }, timeout: const Timeout(Duration(minutes: 20)));
  });

  group(
    'corpus SQL (VM)',
    () {
      final sources = sqlCompatCorpora();
      for (final source in sources) {
        test(source.label, () async {
          final corpus = source.open();
          addTearDown(source.close);
          await _batterie(
            libelle: source.label,
            corpus: corpus,
            bookId: 'Mark',
            seriesParLigne: source.seriesPerLevel,
          );
        }, timeout: const Timeout(Duration(minutes: 10)));
      }
    },
    skip: sqlCompatCorpora().isEmpty
        ? 'pas de corpus SQL sur cette plateforme'
        : false,
  );

  group('Jean 3:16 (cas écrit à la main)', () {
    test('Fils : fils / Fils / fls acceptés ; Esprit refusé', () {
      const texte =
          "Car Dieu a tant aimé le monde qu'il a donné son Fils unique, "
          "afin que quiconque croit en lui ne périsse point, mais qu'il "
          'ait la vie éternelle.';
      const avant = "Car Dieu a tant aimé le monde qu'il a donné son ";
      const apres =
          " unique, afin que quiconque croit en lui ne périsse point, "
          "mais qu'il ait la vie éternelle.";
      expect('${avant}Fils$apres', texte);

      final lexique = ProperNameLexicon(const [
        ProperName(
          normalizedForm: 'fils',
          canonicalForm: 'Fils',
          type: 'titre',
        ),
        ProperName(
          normalizedForm: 'esprit',
          canonicalForm: 'Esprit',
          type: 'titre',
        ),
      ]);
      final validateur = LexicalAnswerValidator(lexique);
      final question = Question(
        fingerprint: 'jean-3-16-fils',
        patternId: PatternId.fillBlankTyped,
        gridRow: 4,
        prompt: 'Complétez le verset.',
        passage: const [
          PassageSegment.text(avant),
          PassageSegment.blank(0),
          PassageSegment.text(apres),
        ],
        passageVerseId: 'John.3.16',
        supportVerseIds: const ['John.3.16'],
        answerKey: const AnswerKey.typing(
          blanks: [
            Blank(acceptedForms: ['Fils']),
          ],
          severity: Severity.lenient,
        ),
        seed: 316,
        generatorVersion: 'test',
        corpusVersion: 'test',
      );

      expect(
        validateur
            .validate(question, const UserAnswer.typing(blanks: ['fils']))
            .status,
        AnswerStatus.correct,
      );
      expect(
        validateur
            .validate(question, const UserAnswer.typing(blanks: ['Fils']))
            .status,
        AnswerStatus.correct,
      );
      expect(
        validateur
            .validate(question, const UserAnswer.typing(blanks: ['fls']))
            .status,
        AnswerStatus.correct,
      );
      expect(
        validateur
            .validate(question, const UserAnswer.typing(blanks: ['Esprit']))
            .status,
        AnswerStatus.incorrect,
      );
    });
  });
}
