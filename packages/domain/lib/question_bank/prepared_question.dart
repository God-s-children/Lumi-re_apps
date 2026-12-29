/// Enregistrement d'une question de la banque préparée (table
/// `prepared_questions` / JSON `data/question_bank/`).
library;

import 'dart:convert';

import '../generator/generator_version.dart';
import '../generator/prng.dart';
import '../model/corpus.dart';
import '../model/question.dart';

/// Une question issue de la banque préparée.
class PreparedQuestion {
  PreparedQuestion({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.verseStart,
    required this.verseEnd,
    required this.reference,
    required this.difficulty,
    required this.type,
    required this.prompt,
    required this.explanation,
    required this.tags,
    required this.payload,
    this.passageHint,
  });

  factory PreparedQuestion.fromSqlRow(Map<String, Object?> row) =>
      PreparedQuestion(
        id: row['id']! as String,
        bookId: row['book_id']! as String,
        chapter: row['chapter']! as int,
        verseStart: row['verse_start']! as int,
        verseEnd: row['verse_end']! as int,
        reference: row['reference']! as String,
        difficulty: row['difficulty']! as int,
        type: row['type']! as String,
        prompt: row['prompt']! as String,
        passageHint: row['passage_hint'] as String?,
        explanation: row['explanation']! as String,
        tags: [
          for (final t in (jsonDecode(row['tags_json']! as String) as List))
            t as String,
        ],
        payload: Map<String, dynamic>.from(
          jsonDecode(row['payload_json']! as String) as Map,
        ),
      );

  factory PreparedQuestion.fromJson(Map<String, dynamic> json) =>
      PreparedQuestion(
        id: json['id'] as String,
        bookId: json['book_id'] as String,
        chapter: json['chapter'] as int,
        verseStart: json['verse_start'] as int,
        verseEnd: json['verse_end'] as int,
        reference: json['reference'] as String,
        difficulty: json['difficulty'] as int,
        type: json['type'] as String,
        prompt: json['prompt'] as String,
        passageHint: json['passage_hint'] as String?,
        explanation: json['explanation'] as String,
        tags: [
          for (final t in (json['tags'] as List? ?? const [])) t as String,
        ],
        payload: {
          'answer': json['answer'],
          if (json['choices'] != null) 'choices': json['choices'],
          if (json['pairs'] != null) 'pairs': json['pairs'],
          if (json['items'] != null) 'items': json['items'],
        },
      );

  final String id;
  final String bookId;
  final int chapter;
  final int verseStart;
  final int verseEnd;
  final String reference;
  final int difficulty;
  final String type;
  final String prompt;
  final String? passageHint;
  final String explanation;
  final List<String> tags;
  final Map<String, dynamic> payload;

  String get supportVerseId => '$bookId.$chapter.$verseStart';

  @override
  bool operator ==(Object other) =>
      other is PreparedQuestion &&
      other.id == id &&
      other.bookId == bookId &&
      other.chapter == chapter &&
      other.verseStart == verseStart &&
      other.verseEnd == verseEnd &&
      other.reference == reference &&
      other.difficulty == difficulty &&
      other.type == type &&
      other.prompt == prompt &&
      other.passageHint == passageHint &&
      other.explanation == explanation &&
      other.tags.join('\u0000') == tags.join('\u0000') &&
      other.payload.toString() == payload.toString();

  @override
  int get hashCode => Object.hash(id, bookId, chapter, verseStart, verseEnd);

  /// Marc (pilote) : [difficulty] = niveau du verset (1..10).
  /// Autres livres : bandes 1→1-3, 2→4-7, 3→8-10.
  bool matchesDiscoveryLevel(int level) {
    if (bookId == 'Mark') return difficulty == level;
    final band = switch (difficulty) {
      1 => (1, 4),
      2 => (4, 8),
      _ => (7, 11),
    };
    return level >= band.$1 && level < band.$2;
  }
}

PatternId patternIdForPreparedType(String type) => switch (type) {
  'mcq' => PatternId.bankMcq,
  'true_false' => PatternId.bankTrueFalse,
  'match_pairs' => PatternId.bankMatch,
  'order_events' => PatternId.bankOrder,
  'fill_fact' => PatternId.bankFillFact,
  _ => PatternId.bankMcq,
};

/// Convertit une entrée banque en [Question] jouable.
Question? preparedToQuestion({
  required PreparedQuestion prepared,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  Verse? passageVerse,
}) {
  final rng = Prng(seed);
  final patternId = patternIdForPreparedType(prepared.type);
  final support = <String>[
    for (var v = prepared.verseStart; v <= prepared.verseEnd; v++)
      '${prepared.bookId}.${prepared.chapter}.$v',
  ];

  final AnswerKey answerKey;
  var passage = <PassageSegment>[];
  switch (prepared.type) {
    case 'mcq':
    case 'fill_fact':
      final choices = [
        for (final c in (prepared.payload['choices'] as List)) c as String,
      ];
      final correctIndex = prepared.payload['answer'] as int;
      if (choices.length < 2 ||
          correctIndex < 0 ||
          correctIndex >= choices.length) {
        return null;
      }
      final order = rng.shuffle([for (var i = 0; i < choices.length; i++) i]);
      final shuffled = [
        for (final i in order) Choice(parts: [choices[i]]),
      ];
      final newCorrect = order.indexOf(correctIndex);
      answerKey = AnswerKey.choice(choices: shuffled, correctIndex: newCorrect);
      if (prepared.type == 'fill_fact') {
        final correct = choices[correctIndex];
        final verseText = passageVerse?.text;
        final idx = verseText?.indexOf(correct) ?? -1;
        if (verseText != null && idx >= 0) {
          passage = [
            if (idx > 0) PassageSegment.text(verseText.substring(0, idx)),
            const PassageSegment.blank(0),
            if (idx + correct.length < verseText.length)
              PassageSegment.text(verseText.substring(idx + correct.length)),
          ];
        } else if (prepared.prompt.contains('____')) {
          final parts = prepared.prompt.split('____');
          passage = [
            if (parts[0].isNotEmpty) PassageSegment.text(parts[0]),
            const PassageSegment.blank(0),
            if (parts.length > 1 && parts[1].isNotEmpty)
              PassageSegment.text(parts[1]),
          ];
        } else {
          passage = [
            PassageSegment.text(prepared.passageHint ?? prepared.reference),
            const PassageSegment.blank(0),
          ];
        }
      } else if ((prepared.passageHint ?? '').trim().isNotEmpty &&
          !_hintSpoils(prepared.passageHint!, choices[correctIndex])) {
        // Extrait seulement s'il ne donne pas la réponse.
        passage = [PassageSegment.text(prepared.passageHint!)];
      } else {
        // QCM de savoir : le verset entier révélerait souvent la réponse.
        passage = const [];
      }
    case 'true_false':
      answerKey = AnswerKey.trueFalse(
        isTrue: prepared.payload['answer'] as bool,
      );
      passage = (prepared.passageHint ?? '').trim().isNotEmpty
          ? [PassageSegment.text(prepared.passageHint!)]
          : const [];
    case 'order_events':
      final items = [
        for (final it in (prepared.payload['items'] as List)) it as String,
      ];
      final correctOrder = [
        for (final i in (prepared.payload['answer'] as List)) i as int,
      ];
      // Affichage mélangé : permuter les items, recalculer correctOrder.
      final displayOrder = rng.shuffle([
        for (var i = 0; i < items.length; i++) i,
      ]);
      final displayed = [for (final i in displayOrder) items[i]];
      // correctOrder was indices into canonical items; map to displayed.
      final canonToDisplay = {
        for (var d = 0; d < displayOrder.length; d++) displayOrder[d]: d,
      };
      final newCorrect = [
        for (final canonIdx in correctOrder) canonToDisplay[canonIdx]!,
      ];
      answerKey = AnswerKey.ordering(
        items: displayed,
        correctOrder: newCorrect,
      );
      passage = const [];
    case 'match_pairs':
      final pairs = [
        for (final p in (prepared.payload['pairs'] as List))
          Map<String, dynamic>.from(p as Map),
      ];
      final left = [for (final p in pairs) p['left'] as String];
      final rightCanon = [for (final p in pairs) p['right'] as String];
      final rightOrder = rng.shuffle([
        for (var i = 0; i < rightCanon.length; i++) i,
      ]);
      final right = [for (final i in rightOrder) rightCanon[i]];
      final correctRightIndices = [
        for (var i = 0; i < left.length; i++) rightOrder.indexOf(i),
      ];
      answerKey = AnswerKey.matching(
        left: left,
        right: right,
        correctRightIndices: correctRightIndices,
      );
      passage = (prepared.passageHint ?? '').trim().isNotEmpty
          ? [PassageSegment.text(prepared.passageHint!)]
          : const [];
    default:
      return null;
  }

  final fingerprint = questionFingerprint(
    generatorVersion: 'bank-$generatorVersion',
    patternId: patternId,
    supportVerseIds: support,
    prompt: prepared.prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: patternId,
    gridRow: gridRow,
    prompt: prepared.prompt,
    passage: passage,
    passageVerseId:
        prepared.type == 'order_events' ||
            prepared.type == 'mcq' ||
            prepared.type == 'true_false' ||
            prepared.type == 'match_pairs'
        ? (passage.isEmpty ? null : prepared.supportVerseId)
        : prepared.supportVerseId,
    supportVerseIds: support,
    answerKey: answerKey,
    seed: seed,
    generatorVersion: 'bank-$generatorVersion',
    corpusVersion: corpusVersion,
    explanation: prepared.explanation,
  );
}

/// Mélange déterministe d'une banque pour une série.
List<PreparedQuestion> pickPreparedForSeries({
  required List<PreparedQuestion> pool,
  required int level,
  required int length,
  required int seed,
}) {
  if (pool.isEmpty || length <= 0) return const [];
  final preferred = [
    for (final q in pool)
      if (q.matchesDiscoveryLevel(level)) q,
  ];
  final nearby = [
    for (final q in pool)
      if (!preferred.contains(q) && _procheNiveau(q, level)) q,
  ];
  final rest = [
    for (final q in pool)
      if (!preferred.contains(q) && !nearby.contains(q)) q,
  ];
  final shuffledPreferred = Prng(seed).shuffle(preferred);
  final shuffledNearby = Prng(seed ^ 0x1111).shuffle(nearby);
  final shuffledRest = Prng(seed ^ 0x2222).shuffle(rest);
  if (shuffledPreferred.isEmpty &&
      shuffledNearby.isEmpty &&
      shuffledRest.isEmpty) {
    return const [];
  }

  final out = <PreparedQuestion>[];
  var fillFacts = 0;
  final maxFills = length >= 15 ? 2 : 1;
  final usedTypes = <String>{};

  bool tryAdd(PreparedQuestion q, {required bool requireNewType}) {
    if (out.contains(q)) return false;
    if (q.type == 'fill_fact' && fillFacts >= maxFills) return false;
    if (requireNewType && usedTypes.contains(q.type)) return false;
    out.add(q);
    usedTypes.add(q.type);
    if (q.type == 'fill_fact') fillFacts++;
    return true;
  }

  // D'abord le niveau demandé, puis les niveaux voisins, puis le reste.
  // La variété de formats ne doit pas faire entrer une question trop facile
  // ou trop dure tant que le niveau courant peut encore fournir la série.
  for (final band in [shuffledPreferred, shuffledNearby, shuffledRest]) {
    for (final q in band) {
      if (out.length >= length) break;
      tryAdd(q, requireNewType: true);
    }
    for (final q in band) {
      if (out.length >= length) break;
      tryAdd(q, requireNewType: false);
    }
  }
  return out;
}

int _difficultyBand(int level) {
  if (level <= 3) return 1;
  if (level <= 7) return 2;
  return 3;
}

bool _procheNiveau(PreparedQuestion q, int level) {
  if (q.bookId == 'Mark') return (q.difficulty - level).abs() <= 1;
  return (q.difficulty - _difficultyBand(level)).abs() <= 1;
}

bool _hintSpoils(String hint, String answer) {
  final a = answer.trim();
  return a.length >= 3 && hint.contains(a);
}
