/// Patron ORDRE (LUM-048).
library;

import '../../model/question.dart';
import '../../model/tier_b.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';

/// Génère une question [PatternId.order], ou `null` si le livre n'a pas de
/// palier B ou pas assez d'événements pour la proximité de la ligne.
///
/// [seenKeyVerseIds] : versets clés déjà vus (exclus).
/// [allowedKeyVerseIds] : si non null, les versets clés du niveau encore
/// libres. La question en a au moins un ; elle se complète avec d'autres
/// événements de la même séquence (#229). Ceux-là vont dans
/// `contextVerseIds` : ils ne deviennent pas « vus ».
Question? generateOrder({
  required List<StoryEvent> bookEvents,
  required bool hasTierB,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  Set<String> seenKeyVerseIds = const {},
  Set<String>? allowedKeyVerseIds,
}) {
  if (!hasTierB) return null;

  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);
  final need = _eventCountFor(settings.proximity);

  final bySequence = <String, List<StoryEvent>>{};
  for (final e in bookEvents) {
    if (seenKeyVerseIds.contains(e.keyVerseId)) continue;
    (bySequence[e.sequence] ??= []).add(e);
  }

  bool allowed(StoryEvent e) =>
      allowedKeyVerseIds == null || allowedKeyVerseIds.contains(e.keyVerseId);

  final usableSequences = <List<StoryEvent>>[];
  for (final list in bySequence.values) {
    list.sort((a, b) => a.rank.compareTo(b.rank));
    // Un libellé = une réponse unique (D24) : on garde le premier rang
    // pour chaque libellé exact, sinon la question serait ambiguë. Un
    // verset clé ne sert qu'une fois aussi.
    final unique = <StoryEvent>[];
    final seenLabels = <String>{};
    final seenVerses = <String>{};
    for (final e in list) {
      if (seenLabels.contains(e.label)) continue;
      if (!seenVerses.add(e.keyVerseId)) continue;
      seenLabels.add(e.label);
      unique.add(e);
    }
    if (unique.length >= need && unique.any(allowed)) {
      usableSequences.add(unique);
    }
  }
  if (usableSequences.isEmpty) return null;

  final sequence = usableSequences[rng.nextInt(usableSequences.length)];
  final anchors = [
    for (var i = 0; i < sequence.length; i++)
      if (allowed(sequence[i])) i,
  ];
  final picked = _pickEvents(
    sequence: sequence,
    anchor: anchors[rng.nextInt(anchors.length)],
    need: need,
    proximity: settings.proximity,
    rng: rng,
  );
  if (picked.length < need) return null;

  // [picked] est déjà en ordre chronologique (rangs croissants).
  final n = picked.length;
  final displayPerm = _shuffleNotIdentity(rng, n);
  final items = [for (final i in displayPerm) picked[i].label];
  // Filet : ne jamais produire deux éléments identiques.
  if (items.toSet().length != items.length) return null;
  final supportVerseIds = [
    for (final i in displayPerm)
      if (allowed(picked[i])) picked[i].keyVerseId,
  ];
  final contextVerseIds = [
    for (final i in displayPerm)
      if (!allowed(picked[i])) picked[i].keyVerseId,
  ];
  final correctOrder = [for (var k = 0; k < n; k++) displayPerm.indexOf(k)];

  const prompt = 'Remettez ces moments du récit dans l’ordre.';
  final answerKey = AnswerKey.ordering(
    items: items,
    correctOrder: correctOrder,
  );
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.order,
    supportVerseIds: supportVerseIds,
    prompt: prompt,
    passage: const [],
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.order,
    gridRow: gridRow,
    prompt: prompt,
    passage: const [],
    contextVerseIds: contextVerseIds,
    supportVerseIds: supportVerseIds,
    answerKey: answerKey,
    seed: seed,
    generatorVersion: generatorVersion,
    corpusVersion: corpusVersion,
  );
}

/// Nombre d'événements selon la proximité ORDRE (section 4.3).
int _eventCountFor(DistractorProximity proximity) => switch (proximity) {
  DistractorProximity.distant => 3,
  // « 3 ou 4 » : on prend 3 (la ligne 4 des tests fixe ce cas).
  DistractorProximity.medium => 3,
  DistractorProximity.close => 4,
  DistractorProximity.neighbor => 4,
  DistractorProximity.veryClose => 5,
};

List<StoryEvent> _pickEvents({
  required List<StoryEvent> sequence,

  /// L'événement du niveau, toujours dans la question.
  required int anchor,
  required int need,
  required DistractorProximity proximity,
  required Prng rng,
}) {
  final m = sequence.length;
  if (m < need) return const [];

  switch (proximity) {
    case DistractorProximity.distant:
    case DistractorProximity.medium:
      // Espacés : répartis sur toute la séquence, à partir de l'ancre.
      final indices = [
        for (var i = 0; i < need; i++) (anchor + (i * m) ~/ need) % m,
      ]..sort();
      return [for (final i in indices) sequence[i]];
    case DistractorProximity.close:
    case DistractorProximity.neighbor:
    case DistractorProximity.veryClose:
      // Fenêtre consécutive, autour de l'ancre.
      final first = anchor - need + 1 < 0 ? 0 : anchor - need + 1;
      final last = anchor < m - need ? anchor : m - need;
      final start = first + rng.nextInt(last - first + 1);
      return sequence.sublist(start, start + need);
  }
}

/// Mélange des indices ; si n ≥ 3, refusee le mélange identité (ticket).
List<int> _shuffleNotIdentity(Prng rng, int n) {
  final base = [for (var i = 0; i < n; i++) i];
  for (var attempt = 0; attempt < 64; attempt++) {
    final perm = rng.shuffle(base);
    if (n < 3 || !_isIdentity(perm)) return perm;
  }
  // Forçage : échange 0 et 1.
  final forced = List<int>.of(base);
  forced[0] = 1;
  forced[1] = 0;
  return forced;
}

bool _isIdentity(List<int> perm) {
  for (var i = 0; i < perm.length; i++) {
    if (perm[i] != i) return false;
  }
  return true;
}
