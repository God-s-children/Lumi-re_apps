import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../model/corpus.dart';
import '../model/question.dart';
import '../model/series.dart';
import '../ports/series_generator.dart';
import 'in_memory_corpus.dart';
import 'mark_sample_verses.dart';

/// Un faux générateur, pour construire la progression et les écrans sans
/// attendre le vrai (LUM-040).
///
/// Il sert toujours les 7 mêmes questions, une pour chacun des 7 premiers
/// patrons, sur
/// [InMemoryCorpus.markSample] : chacune porte sur un verset différent
/// (GEN-05) et respecte `questionProblems` (décision D24).
class FakeSeriesGenerator implements SeriesGenerator {
  const FakeSeriesGenerator();

  /// Version de ce générateur.
  static const String generatorVersion = 'fake-1';

  @override
  String get version => generatorVersion;

  /// Les 7 questions, dans l'ordre des premiers patrons de [PatternId].
  static List<Question> sampleQuestions() => _questions;

  /// Suite du verset, verset suivant, et intrus (D26). À part : l'échantillon
  /// n'a plus de verset libre pour les servir en série (GEN-05).
  static List<Question> longChoiceQuestions() => _longChoiceQuestions;

  /// En découverte : les questions dont aucun verset support n'est déjà vu.
  /// En révision : celles qui portent sur un item dû et n'ont pas encore
  /// été servies. `null` s'il n'en reste aucune.
  @override
  Future<Series?> buildSeries(SeriesRequest request) async {
    final due = {for (final i in request.dueItems) i.verseId};
    final questions = [
      for (final q in _questions)
        if (switch (request.kind) {
          SeriesKind.discovery => !q.supportVerseIds.any(
            request.seenVerseIds.contains,
          ),
          SeriesKind.review =>
            q.supportVerseIds.any(due.contains) &&
                !request.servedFingerprints.contains(q.fingerprint),
        })
          q,
    ];
    if (questions.isEmpty) return null;
    return Series(
      id: request.seriesId,
      bookId: request.bookId,
      level: request.level,
      kind: request.kind,
      index: request.index,
      seed: _seed(request),
      questions: questions,
    );
  }

  static int _seed(SeriesRequest r) {
    final text =
        '${r.profileId}|${r.bookId}|${r.level}|${r.kind.name}|${r.index}';
    final bytes = sha256.convert(utf8.encode(text)).bytes;
    return bytes.take(4).fold(0, (acc, b) => (acc << 8) | b);
  }
}

final Map<String, Verse> _verses = {for (final v in markSampleVerses) v.id: v};

/// Le passage de [verseId], avec [word] (sa première occurrence) masqué.
List<PassageSegment> _withBlank(String verseId, String word) {
  final text = _verses[verseId]!.text;
  final start = text.indexOf(word);
  if (start < 0) throw StateError('« $word » absent de $verseId');
  return [
    if (start > 0) PassageSegment.text(text.substring(0, start)),
    const PassageSegment.blank(0),
    if (start + word.length < text.length)
      PassageSegment.text(text.substring(start + word.length)),
  ];
}

/// Le passage de [verseId], entier et sans trou.
List<PassageSegment> _whole(String verseId) => [
  PassageSegment.text(_verses[verseId]!.text),
];

Question _question({
  required PatternId patternId,
  required int gridRow,
  required String prompt,
  List<PassageSegment> passage = const [],
  String? passageVerseId,
  List<String> contextVerseIds = const [],
  required List<String> supportVerseIds,
  required AnswerKey answerKey,
  required int seed,
}) => Question(
  fingerprint: questionFingerprint(
    generatorVersion: FakeSeriesGenerator.generatorVersion,
    patternId: patternId,
    supportVerseIds: supportVerseIds,
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  ),
  patternId: patternId,
  gridRow: gridRow,
  prompt: prompt,
  passage: passage,
  passageVerseId: passageVerseId,
  contextVerseIds: contextVerseIds,
  supportVerseIds: supportVerseIds,
  answerKey: answerKey,
  seed: seed,
  generatorVersion: FakeSeriesGenerator.generatorVersion,
  corpusVersion: markSampleCorpusVersion,
);

Choice _choice(String text) => Choice(parts: [text]);

final List<Question> _questions = List.unmodifiable([
  // Verset à trou, choix A, B, C, D (ligne 3 : contexte ±1, 4 choix).
  _question(
    patternId: PatternId.fillBlankChoice,
    gridRow: 3,
    prompt: 'Complétez le verset.',
    passage: _withBlank('Mark.4.40', 'foi'),
    passageVerseId: 'Mark.4.40',
    contextVerseIds: ['Mark.4.39', 'Mark.4.41'],
    supportVerseIds: ['Mark.4.40'],
    answerKey: AnswerKey.choice(
      choices: [
        _choice('force'),
        _choice('pain'),
        _choice('foi'),
        _choice('lumière'),
      ],
      correctIndex: 2,
    ),
    seed: 1,
  ),
  // Verset à trou, réponse tapée (ligne 4 : validateur souple).
  _question(
    patternId: PatternId.fillBlankTyped,
    gridRow: 4,
    prompt: 'Complétez le verset en tapant le mot manquant.',
    passage: _withBlank('Mark.1.3', 'désert'),
    passageVerseId: 'Mark.1.3',
    contextVerseIds: ['Mark.1.2'],
    supportVerseIds: ['Mark.1.3'],
    answerKey: const AnswerKey.typing(
      blanks: [
        Blank(acceptedForms: ['désert']),
      ],
      severity: Severity.lenient,
    ),
    seed: 2,
  ),
  // Chapitre (ligne 2 : contexte ±2).
  _question(
    patternId: PatternId.chapter,
    gridRow: 2,
    prompt: 'Dans quel chapitre de l’Évangile selon Marc se trouve ce verset ?',
    passage: _whole('Mark.1.1'),
    passageVerseId: 'Mark.1.1',
    contextVerseIds: ['Mark.1.2', 'Mark.1.3'],
    supportVerseIds: ['Mark.1.1'],
    answerKey: AnswerKey.choice(
      choices: [
        _choice('Chapitre 4'),
        _choice('Chapitre 8'),
        _choice('Chapitre 1'),
        _choice('Chapitre 13'),
      ],
      correctIndex: 2,
    ),
    seed: 3,
  ),
  // Épisode (ligne 3) : titres de section de la Segond.
  _question(
    patternId: PatternId.episode,
    gridRow: 3,
    prompt: 'De quel épisode ce verset est-il tiré ?',
    passage: _whole('Mark.1.2'),
    passageVerseId: 'Mark.1.2',
    contextVerseIds: ['Mark.1.1', 'Mark.1.3'],
    supportVerseIds: ['Mark.1.2'],
    answerKey: AnswerKey.choice(
      choices: [
        _choice('La tempête apaisée'),
        _choice('Prédication de Jean-Baptiste'),
        _choice('Vocation de quatre disciples'),
        _choice('Jésus à Nazareth. Incrédulité des habitants'),
      ],
      correctIndex: 1,
    ),
    seed: 4,
  ),
  // Remise en ordre (ligne 4) : les libellés sont des citations exactes.
  _question(
    patternId: PatternId.order,
    gridRow: 4,
    prompt: 'Remettez ces moments du récit dans l’ordre.',
    supportVerseIds: ['Mark.4.35', 'Mark.4.37', 'Mark.4.39', 'Mark.4.41'],
    answerKey: const AnswerKey.ordering(
      items: [
        'Silence! Tais-toi!',
        'Passons à l’autre bord.',
        'Quel est donc celui-ci, à qui obéissent même le vent et la mer?',
        'Il s’éleva un grand tourbillon',
      ],
      correctOrder: [1, 3, 0, 2],
    ),
    seed: 5,
  ),
  // Qui (ligne 2 : contexte ±2, 4 choix).
  _question(
    patternId: PatternId.who,
    gridRow: 2,
    prompt:
        'Qui prononce ces paroles : « Maître, ne t’inquiètes-tu pas de ce que '
        'nous périssons? »',
    passage: _whole('Mark.4.38'),
    passageVerseId: 'Mark.4.38',
    contextVerseIds: ['Mark.4.36', 'Mark.4.37', 'Mark.4.39', 'Mark.4.40'],
    supportVerseIds: ['Mark.4.38'],
    answerKey: AnswerKey.choice(
      choices: [
        _choice('Jésus'),
        _choice('Les disciples'),
        _choice('La foule'),
        _choice('Jean-Baptiste'),
      ],
      correctIndex: 1,
    ),
    seed: 6,
  ),
  // Vrai ou faux (ligne 5) : le verset est affiché tel quel ; l'affirmation
  // porte sur lui, et le verset suffit à la vérifier (« il y avait aussi
  // d'autres barques avec lui »).
  _question(
    patternId: PatternId.trueFalse,
    gridRow: 5,
    prompt:
        'Vrai ou faux : d’après ce verset, aucune autre barque '
        'n’accompagnait Jésus.',
    passage: _whole('Mark.4.36'),
    passageVerseId: 'Mark.4.36',
    contextVerseIds: ['Mark.4.35', 'Mark.4.37'],
    supportVerseIds: ['Mark.4.36'],
    answerKey: const AnswerKey.trueFalse(isTrue: false),
    seed: 7,
  ),
]);

final List<Question> _longChoiceQuestions = List.unmodifiable([
  // La suite du verset (ligne 1) : les autres fins viennent d'autres versets.
  _question(
    patternId: PatternId.verseEnding,
    gridRow: 1,
    prompt: 'Comment ce verset se termine-t-il ?',
    passage: const [PassageSegment.text('Il s’éleva un grand tourbillon, ')],
    passageVerseId: 'Mark.4.37',
    supportVerseIds: ['Mark.4.37'],
    answerKey: AnswerKey.choice(
      choices: [
        _choice(
          'et ils se dirent les uns aux autres: Quel est donc celui-ci, à qui '
          'obéissent même le vent et la mer?',
        ),
        _choice(
          'et les flots se jetaient dans la barque, au point qu’elle se '
          'remplissait déjà.',
        ),
        _choice('et il y eut un grand calme.'),
      ],
      correctIndex: 1,
    ),
    seed: 8,
  ),
  // Le verset suivant (ligne 5) : le contexte ne montre que ce qui précède.
  _question(
    patternId: PatternId.nextVerse,
    gridRow: 5,
    prompt: 'Quel verset vient juste après celui-ci ?',
    passage: _whole('Mark.4.39'),
    passageVerseId: 'Mark.4.39',
    contextVerseIds: ['Mark.4.38'],
    supportVerseIds: ['Mark.4.39'],
    answerKey: AnswerKey.choice(
      choices: [
        _choice(_verses['Mark.4.35']!.text),
        _choice(_verses['Mark.4.41']!.text),
        _choice(_verses['Mark.4.37']!.text),
        _choice(_verses['Mark.4.40']!.text),
      ],
      correctIndex: 3,
    ),
    seed: 9,
  ),
  // Intrus (ligne 2) : personnages du récit vs un nom hors livre.
  _question(
    patternId: PatternId.intruder,
    gridRow: 2,
    prompt:
        'Lequel de ces personnages n’apparaît PAS dans l’Évangile selon Marc ?',
    passage: _whole('Mark.4.41'),
    passageVerseId: 'Mark.4.41',
    contextVerseIds: ['Mark.4.40'],
    supportVerseIds: ['Mark.4.41'],
    answerKey: AnswerKey.choice(
      choices: [
        _choice('Jésus'),
        _choice('Abraham'),
        _choice('Jean-Baptiste'),
        _choice('Ésaïe'),
      ],
      correctIndex: 1,
    ),
    seed: 10,
  ),
]);
