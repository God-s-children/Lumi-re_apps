/// Patron VF — vrai ou faux (LUM-049).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../model/tier_b.dart';
import '../../text/normaliser.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';
import 'who.dart';

/// Sujet de l'affirmation VF.
enum TrueFalseSubject {
  /// « … c'est X qui parle. »
  speaker,

  /// « … c'est X qui est désigné. »
  mention,
}

/// Génère une question [PatternId.trueFalse], ou `null` si le verset est
/// sensible, ou si une affirmation fausse n'a pas de distracteur admissible.
///
/// Le passage est **toujours** le texte exact du verset (D24).
Question? generateTrueFalse({
  required Verse verse,
  required bool sensitiveOutOfContext,
  required TrueFalseSubject subject,
  required Entity correct,
  required List<WhoEntityOccurrence> bookOccurrences,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],
  List<Pericope> pericopes = const [],

  /// Entités du même rôle (autres locuteurs / mentions), pour « très proches ».
  Set<String> sameRoleEntityIds = const {},

  /// Emprise de la parole (locuteur) ou du mot (mention) dans [verse.text]
  /// (`start` inclus, `end` inclus) : citée dans l'affirmation, pour qu'elle
  /// porte sur une seule parole ou un seul mot du verset.
  required int start,
  required int end,
}) {
  if (sensitiveOutOfContext) return null;
  if (start < 0 || end < start || end >= verse.text.length) return null;
  final quoteOrForm = quoteForPrompt(verse.text.substring(start, end + 1));
  if (quoteOrForm.isEmpty) return null;
  // « Jésus » désigne Jésus : rien à vérifier.
  if (subject == TrueFalseSubject.mention &&
      formIsDisplayName(quoteOrForm, correct)) {
    return null;
  }

  // Le mot est dans le nom de la bonne réponse : l'affirmation ne se
  // discute que si un autre nom du livre le contient aussi (#229).
  final namesakes =
      subject == TrueFalseSubject.mention && formInName(quoteOrForm, correct)
      ? [
          for (final o in bookOccurrences)
            if (o.entity.id != correct.id &&
                normaliser(o.entity.displayName) !=
                    normaliser(correct.displayName) &&
                isNamesake(quoteOrForm, o.entity))
              o,
        ]
      : null;

  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);
  final isTrue = rng.nextInt(2) == 0;

  if (namesakes != null &&
      !namesakes.any(
        (o) =>
            o.entity.type == correct.type && !notOpposable(o.entity, correct),
      )) {
    return null;
  }

  late final Entity named;
  if (isTrue) {
    named = correct;
  } else {
    final falseEntity = _pickFalseEntity(
      correct: correct,
      proximity: settings.proximity,
      verse: verse,
      verseOrdinal: _ordinalOf(verse.id, bookOccurrences) ?? 0,
      bookOccurrences: namesakes ?? bookOccurrences,
      pericopes: pericopes,
      contextVerseIds: contextVerseIds,
      sameRoleEntityIds: sameRoleEntityIds,
      rng: rng,
    );
    if (falseEntity == null) return null;
    named = falseEntity;
  }

  final prompt = switch (subject) {
    TrueFalseSubject.speaker =>
      'Vrai ou faux : c’est ${nameBeforeQui(named.displayName)} qui dit '
          '« $quoteOrForm »${endsSentence(quoteOrForm) ? '' : '.'}',
    TrueFalseSubject.mention =>
      'Vrai ou faux : dans ce verset, « $quoteOrForm » désigne '
          '${named.displayName}.',
  };
  final passage = [PassageSegment.text(verse.text)];
  final answerKey = AnswerKey.trueFalse(isTrue: isTrue);
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.trueFalse,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.trueFalse,
    gridRow: gridRow,
    prompt: prompt,
    passage: passage,
    passageVerseId: verse.id,
    contextVerseIds: contextVerseIds,
    supportVerseIds: [verse.id],
    answerKey: answerKey,
    seed: seed,
    generatorVersion: generatorVersion,
    corpusVersion: corpusVersion,
  );
}

const _vfWidenOrder = [
  DistractorProximity.veryClose,
  DistractorProximity.neighbor,
  DistractorProximity.close,
  DistractorProximity.medium,
  DistractorProximity.distant,
];

Entity? _pickFalseEntity({
  required Entity correct,
  required DistractorProximity proximity,
  required Verse verse,
  required int verseOrdinal,
  required List<WhoEntityOccurrence> bookOccurrences,
  required List<Pericope> pericopes,
  required List<String> contextVerseIds,
  required Set<String> sameRoleEntityIds,
  required Prng rng,
}) {
  final correctNorm = normaliser(correct.displayName);
  final start = _vfWidenOrder.indexOf(proximity);

  for (var i = start; i < _vfWidenOrder.length; i++) {
    final level = _vfWidenOrder[i];
    final byId = <String, Entity>{};
    for (final o in bookOccurrences) {
      if (o.entity.id == correct.id) continue;
      if (o.entity.type != correct.type) continue;
      if (normaliser(o.entity.displayName) == correctNorm) continue;
      if (notOpposable(o.entity, correct)) continue;
      if (!_matchesVfProximity(
        level: level,
        occurrence: o,
        verse: verse,
        verseOrdinal: verseOrdinal,
        pericopes: pericopes,
        contextVerseIds: contextVerseIds,
        sameRoleEntityIds: sameRoleEntityIds,
      )) {
        continue;
      }
      byId.putIfAbsent(o.entity.id, () => o.entity);
    }
    if (byId.isEmpty) continue;
    final pool = byId.values.toList();
    return rng.shuffle(pool).first;
  }
  return null;
}

bool _matchesVfProximity({
  required DistractorProximity level,
  required WhoEntityOccurrence occurrence,
  required Verse verse,
  required int verseOrdinal,
  required List<Pericope> pericopes,
  required List<String> contextVerseIds,
  required Set<String> sameRoleEntityIds,
}) {
  switch (level) {
    case DistractorProximity.distant:
      return occurrence.chapter != verse.chapter;
    case DistractorProximity.medium:
      return (occurrence.chapter - verse.chapter).abs() <= 3;
    case DistractorProximity.close:
      return occurrence.chapter == verse.chapter;
    case DistractorProximity.neighbor:
      return _samePericope(occurrence.verseId, verse.id, pericopes) ||
          (occurrence.ordinal - verseOrdinal).abs() <= 5;
    case DistractorProximity.veryClose:
      final samePericope = _samePericope(
        occurrence.verseId,
        verse.id,
        pericopes,
      );
      if (!samePericope && !contextVerseIds.contains(occurrence.verseId)) {
        return false;
      }
      // Même rôle (locuteur / mention) quand l'info est fournie.
      if (sameRoleEntityIds.isEmpty) return true;
      return sameRoleEntityIds.contains(occurrence.entity.id);
  }
}

bool _samePericope(String a, String b, List<Pericope> pericopes) {
  for (final p in pericopes) {
    if (_inPericope(a, p) && _inPericope(b, p)) return true;
  }
  return false;
}

bool _inPericope(String verseId, Pericope p) {
  final v = _parseRef(verseId);
  final a = _parseRef(p.firstVerseId);
  final b = _parseRef(p.lastVerseId);
  if (v == null || a == null || b == null) return false;
  if (v.$1 != a.$1) return false;
  final key = v.$2 * 1000 + v.$3;
  final lo = a.$2 * 1000 + a.$3;
  final hi = b.$2 * 1000 + b.$3;
  return key >= lo && key <= hi;
}

(String, int, int)? _parseRef(String id) {
  final parts = id.split('.');
  if (parts.length != 3) return null;
  final c = int.tryParse(parts[1]);
  final n = int.tryParse(parts[2]);
  if (c == null || n == null) return null;
  return (parts[0], c, n);
}

int? _ordinalOf(String verseId, List<WhoEntityOccurrence> pool) {
  for (final o in pool) {
    if (o.verseId == verseId) return o.ordinal;
  }
  return null;
}
