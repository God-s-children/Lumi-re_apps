/// Patron VF — vrai ou faux (LUM-049).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../model/tier_b.dart';
import '../../text/normaliser.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';
import '../verse_ref.dart';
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
  // « Jésus » désigne Jésus : rien à vérifier. De même quand le verset
  // écrit le nom complet (« Jacques, fils de Zébédée »).
  if (subject == TrueFalseSubject.mention &&
      (formIsDisplayName(quoteOrForm, correct) ||
          fullNameWritten(verse.text, start, end, correct))) {
    return null;
  }

  // Le mot est dans le nom de la bonne réponse : l'affirmation ne se
  // discute que si un autre nom du livre le contient aussi (#229).
  final otherNamesake = oncePerEntity(
    (e) =>
        e.id != correct.id &&
        normaliser(e.displayName) != normaliser(correct.displayName) &&
        isNamesake(quoteOrForm, e),
  );
  final namesakes =
      subject == TrueFalseSubject.mention && formInName(quoteOrForm, correct)
      ? [
          for (final o in bookOccurrences)
            if (otherNamesake(o.entity)) o,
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

  // Amorce narrative (« Pilate leur dit : ») : le locuteur est déjà à
  // l'écran — la question VF devient triviale. On laisse tomber ce cas.
  if (subject == TrueFalseSubject.speaker && start > 0) {
    final prefix = verse.text.substring(0, start);
    if (nameVisible(correct, [prefix])) return null;
    for (final o in bookOccurrences) {
      if (o.entity.id == correct.id) continue;
      if (nameVisible(o.entity, [prefix])) return null;
    }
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

  // D24 : le verset reste affiché tel quel. L'énoncé ne recopie plus la
  // citation (déjà dans le passage) pour éviter le doublon.
  final prompt = switch (subject) {
    TrueFalseSubject.speaker =>
      'Vrai ou faux : c’est ${nameBeforeQui(named.displayName)} '
          'qui dit cette parole.',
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
  final samePericope = SamePericope(verse.id, pericopes);
  final canOppose = oncePerEntity(
    (e) =>
        e.id != correct.id &&
        e.type == correct.type &&
        normaliser(e.displayName) != correctNorm &&
        !notOpposable(e, correct),
  );

  for (var i = start; i < _vfWidenOrder.length; i++) {
    final level = _vfWidenOrder[i];
    final byId = <String, Entity>{};
    for (final o in bookOccurrences) {
      if (!canOppose(o.entity)) continue;
      if (!_matchesVfProximity(
        level: level,
        occurrence: o,
        verse: verse,
        verseOrdinal: verseOrdinal,
        samePericope: samePericope,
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
  required SamePericope samePericope,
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
      return (occurrence.ordinal - verseOrdinal).abs() <= 5 ||
          samePericope.contains(occurrence.verseId);
    case DistractorProximity.veryClose:
      if (!samePericope.contains(occurrence.verseId) &&
          !contextVerseIds.contains(occurrence.verseId)) {
        return false;
      }
      // Même rôle (locuteur / mention) quand l'info est fournie.
      if (sameRoleEntityIds.isEmpty) return true;
      return sameRoleEntityIds.contains(occurrence.entity.id);
  }
}

int? _ordinalOf(String verseId, List<WhoEntityOccurrence> pool) {
  for (final o in pool) {
    if (o.verseId == verseId) return o.ordinal;
  }
  return null;
}
