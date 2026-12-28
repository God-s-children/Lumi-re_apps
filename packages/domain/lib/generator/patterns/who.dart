/// Patron QUI (LUM-047).
library;

import 'dart:collection';

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../model/tier_b.dart';
import '../../text/normaliser.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';
import '../verse_ref.dart';

/// Une apparition d'entité dans le livre, pour la proximité 4.3.
class WhoEntityOccurrence {
  const WhoEntityOccurrence({
    required this.entity,
    required this.verseId,
    required this.chapter,
    required this.ordinal,
  });

  final Entity entity;
  final String verseId;
  final int chapter;

  /// Rang du verset dans le livre (ordre canonique).
  final int ordinal;
}

/// Les mentions dont on peut demander qui elles désignent : pas celles d'un
/// nom que le même verset donne à deux personnes (« Marie de Magdala et
/// l'autre Marie », Matthieu 27:61). « Marie » y aurait deux bonnes réponses.
List<Mention> singleReferentMentions(List<Mention> mentions) {
  final entitiesOf = <(String, String), Set<String>>{};
  final norms = <String, String>{};
  String norm(String form) => norms[form] ??= normaliser(form);
  for (final m in mentions) {
    (entitiesOf[(m.verseId, norm(m.form))] ??= {}).add(m.entityId);
  }
  return [
    for (final m in mentions)
      if (entitiesOf[(m.verseId, norm(m.form))]!.length == 1) m,
  ];
}

/// Variante du patron QUI.
enum WhoKind {
  /// « Qui a dit… ? » — la parole est dans l'énoncé, le verset est affiché.
  speaker,

  /// « Qui est désigné par « Jean » dans ce verset ? » — le verset reste
  /// exact (D24) ; le mot est cité dans l'énoncé, et le nom affiché des choix
  /// désambiguïse (ex. Jean-Baptiste vs Jean, fils de Zébédée). Pas de
  /// question quand le mot est déjà le nom de la réponse (« Jésus »).
  mention,
}

/// Jésus, Dieu (le Père) et le Saint-Esprit : jamais opposés l'un à l'autre
/// dans une question (distracteur, affirmation fausse). Dire « faux » à
/// « c'est Dieu qui parle » quand Jésus parle laisserait entendre que Jésus
/// n'est pas Dieu.
const divineEntityIds = {'PERS:jesus', 'PERS:dieu', 'PERS:saint-esprit'};

/// Les groupes d'entités qu'une question n'oppose jamais : la Trinité
/// ([divineEntityIds]), et Israël et les Juifs (« faux » à « "Juifs" désigne
/// Israël » se discuterait).
const nonOpposableGroups = <Set<String>>[
  divineEntityIds,
  {'PEUPLE:israel', 'PEUPLE:juifs'},
];

/// Vrai si [a] et [b] ne doivent pas être opposés dans une même question.
bool notOpposable(Entity a, Entity b) => nonOpposableGroups.any(
  (group) => group.contains(a.id) && group.contains(b.id),
);

/// [test], calculé une seule fois par entité : un livre la nomme parfois des
/// centaines de fois (LUM-053).
bool Function(Entity) oncePerEntity(bool Function(Entity) test) {
  final known = HashMap<Entity, bool>.identity();
  return (e) => known[e] ??= test(e);
}

/// Article en tête d'un nom affiché (« la Galilée », « les Juifs »,
/// « l'Éternel »).
final RegExp _leadingArticle = RegExp(
  r'^(le|la|les)\s+|^l[’\x27]\s*',
  caseSensitive: false,
);

/// Le mot cité est déjà le nom affiché de l'entité, à l'article près
/// (« Galilée » et « la Galilée ») : rien à désambiguïser.
bool formIsDisplayName(String form, Entity entity) {
  String sansArticle(String s) =>
      normaliser(s.trim().replaceFirst(_leadingArticle, ''));
  return sansArticle(form) == sansArticle(entity.displayName);
}

/// Le mot cité (de [start] à [end] inclus dans [text]) fait partie du nom
/// complet de [entity], écrit en toutes lettres dans le verset : « Jacques »
/// dans « il vit Jacques, fils de Zébédée ». La réponse est à l'écran.
bool fullNameWritten(String text, int start, int end, Entity entity) {
  final form = normaliser(text.substring(start, end + 1));
  if (form.isEmpty) return false;
  final name =
      ' ${normaliser(entity.displayName.trim().replaceFirst(_leadingArticle, ''))} ';
  final before = ' ${normaliser(text.substring(0, start))} ';
  final after = ' ${normaliser(text.substring(end + 1))} ';
  for (
    var i = name.indexOf(' $form ');
    i >= 0;
    i = name.indexOf(' $form ', i + 1)
  ) {
    if (before.endsWith(name.substring(0, i + 1)) &&
        after.startsWith(name.substring(i + 1 + form.length))) {
      return true;
    }
  }
  return false;
}

/// Mots qui ne nomment personne à eux seuls.
const _emptyNameWords = {
  'le', 'la', 'les', 'l', 'un', 'une', 'de', 'du', 'des', 'd', 'et', 'a', //
  'au', 'aux', 'fils', 'fille', 'femme', 'frere', 'pere', 'mere',
};

/// Les mots de [name] qui désignent quelqu'un, normalisés. [plural] : sans
/// la marque du pluriel, pour un peuple ou un groupe (« Galiléen », « les
/// Galiléens »). Jamais pour une personne : Judas n'est pas Juda.
Set<String> nameWords(String name, {bool plural = false}) => {
  for (final w in normaliser(name).split(' '))
    if (w.isNotEmpty && !_emptyNameWords.contains(w))
      plural && w.length > 3 && w.endsWith('s')
          ? w.substring(0, w.length - 1)
          : w,
};

bool _isPlural(Entity entity) =>
    const {'PEUPLE', 'AUTRE'}.contains(entity.type.toUpperCase());

bool _shareWord(String a, String b, Entity entity) {
  final plural = _isPlural(entity);
  return nameWords(
    a,
    plural: plural,
  ).any(nameWords(b, plural: plural).contains);
}

/// Vrai si [form] partage un mot avec le nom affiché de [entity] :
/// « Porcius » et « Porcius Festus » (#229).
bool formInName(String form, Entity entity) =>
    _shareWord(form, entity.displayName, entity);

/// Vrai si [entity] porte elle-même le nom [form]. « Jonas, père de Simon
/// Pierre » n'est pas un homonyme de « Simon ».
bool isNamesake(String form, Entity entity) =>
    _shareWord(form, entity.displayName.split(_nameDetail).first, entity);

final RegExp _nameDetail = RegExp('[,(]');

/// Vrai si le nom de [entity] se lit dans l'un des [texts] affichés. La
/// précision après la virgule (« Jacques, fils de Zébédée ») ne compte pas.
bool nameVisible(Entity entity, Iterable<String> texts) {
  final name = entity.displayName.split(',').first;
  return texts.any((t) => _shareWord(t, name, entity));
}

/// « Qui », « Quel lieu » ou « Quel peuple », selon l'entité.
String whoWord(Entity entity) {
  final prefix = entity.id.split(':').first;
  return switch (prefix) {
    'LIEU' => 'Quel lieu',
    'PEUPLE' => 'Quel peuple',
    _ => 'Qui',
  };
}

/// Une parole ou un mot du verset, prêt à être cité entre guillemets : sans
/// la virgule, le point-virgule ou les deux-points qui le suivent dans le
/// verset (« Ne l'en empêchez pas, » devient « Ne l'en empêchez pas »).
String quoteForPrompt(String text) =>
    text.trim().replaceFirst(RegExp(r'[\s,;:]+$'), '');

/// La citation [quote] finit-elle une phrase (point, point d'exclamation ou
/// d'interrogation, points de suspension) ? L'énoncé ne remet alors pas de
/// point après le guillemet fermant.
bool endsSentence(String quote) => RegExp(r'[.!?…]$').hasMatch(quote);

/// Vrai si le span de parole commence proprement (pas au milieu d'une
/// phrase : pas de minuscule en tête après trim).
bool _speechSpanStartsCleanly(String text, int start, int end) {
  if (start < 0 || end < start || end >= text.length) return false;
  final span = text.substring(start, end + 1).trimLeft();
  if (span.isEmpty) return false;
  final c = span[0];
  // Lettre minuscule → coupe en plein milieu (« qui dévorent… »).
  return c.toUpperCase() != c.toLowerCase() && c == c.toUpperCase();
}

/// [name] suivi de « qui » : une apposition (« Jacques, fils de Zébédée »)
/// se ferme par une virgule.
String nameBeforeQui(String name) => name.contains(',') ? '$name,' : name;

/// Génère une question [PatternId.who], ou `null` si le cas est exclu /
/// sans assez de distracteurs.
///
/// Les annotations doivent déjà être filtrées (`valide` / `corrige`) ; un
/// locuteur `exclu_qui` ne doit pas être passé ici (renvoie `null` si
/// [excludedFromWho] est vrai).
Question? generateWho({
  required Verse verse,
  required WhoKind kind,
  required Entity correct,
  required List<WhoEntityOccurrence> bookOccurrences,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],

  /// Textes de ces versets : ils ne doivent pas nommer celui qui parle.
  List<String> contextTexts = const [],
  List<Pericope> pericopes = const [],

  /// Emprise de la parole (locuteur) ou de la mention dans [verse.text]
  /// (`start` inclus, `end` inclus).
  required int start,
  required int end,

  /// Locuteur collectif / douteux (LUM-030 `exclu_qui`).
  bool excludedFromWho = false,
}) {
  if (excludedFromWho) return null;
  if (start < 0 || end < start || end >= verse.text.length) return null;

  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);
  final quoteOrForm = quoteForPrompt(verse.text.substring(start, end + 1));
  if (quoteOrForm.isEmpty) return null;
  if (kind == WhoKind.mention &&
      (formIsDisplayName(quoteOrForm, correct) ||
          fullNameWritten(verse.text, start, end, correct))) {
    return null;
  }
  // D26 : le nom de celui qui parle est à l'écran, la réponse aussi.
  if (kind == WhoKind.speaker &&
      nameVisible(correct, [verse.text, ...contextTexts])) {
    return null;
  }

  final distractors = _pickWhoDistractors(
    correct: correct,
    need: settings.choiceCount - 1,
    proximity: settings.proximity,
    verse: verse,
    verseOrdinal: _ordinalOf(verse.id, bookOccurrences) ?? 0,
    bookOccurrences: bookOccurrences,
    pericopes: pericopes,
    contextVerseIds: contextVerseIds,
    sharedForm: kind == WhoKind.mention && formInName(quoteOrForm, correct)
        ? quoteOrForm
        : null,
    rng: rng,
  );
  if (distractors.length < settings.choiceCount - 1) return null;

  final all = [correct, ...distractors];
  final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
  final choices = [
    for (final i in order) Choice(parts: [all[i].displayName]),
  ];
  final correctIndex = order.indexOf(0);

  // Locuteur : parole seule, sans amorce narrative, et sans couper une
  // phrase au milieu (refus si le span commence en minuscule). Mention :
  // verset entier ; l'énoncé cite le mot.
  if (kind == WhoKind.speaker &&
      !_speechSpanStartsCleanly(verse.text, start, end)) {
    return null;
  }
  final prompt = switch (kind) {
    WhoKind.speaker => 'Qui a dit cela ?',
    WhoKind.mention =>
      '${whoWord(correct)} est désigné par « $quoteOrForm » dans ce verset ?',
  };
  final passage = switch (kind) {
    WhoKind.speaker => [
      PassageSegment.text(verse.text.substring(start, end + 1)),
    ],
    WhoKind.mention => [PassageSegment.text(verse.text)],
  };
  final answerKey = AnswerKey.choice(
    choices: choices,
    correctIndex: correctIndex,
  );
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.who,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.who,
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

List<Entity> _pickWhoDistractors({
  required Entity correct,
  required int need,
  required DistractorProximity proximity,
  required Verse verse,
  required int verseOrdinal,
  required List<WhoEntityOccurrence> bookOccurrences,
  required List<Pericope> pericopes,
  required List<String> contextVerseIds,

  /// Le mot demandé, s'il est dans le nom de la bonne réponse : un autre
  /// choix doit alors le contenir aussi (#229).
  required String? sharedForm,
  required Prng rng,
}) {
  final correctNorm = normaliser(correct.displayName);
  final levels = [
    proximity,
    // Relâchement progressif (section 4.3) : distant = tout le livre.
    ...DistractorProximity.values.where((p) => p.index < proximity.index),
  ];

  final samePericope = SamePericope(verse.id, pericopes);
  final canOppose = oncePerEntity(
    (e) =>
        e.id != correct.id &&
        e.type == correct.type &&
        normaliser(e.displayName) != correctNorm &&
        !notOpposable(e, correct),
  );

  Entity? namesake;
  if (sharedForm != null) {
    final named = oncePerEntity((e) => isNamesake(sharedForm, e));
    final namesakes = {
      for (final o in bookOccurrences)
        if (canOppose(o.entity) && named(o.entity)) o.entity.id: o.entity,
    };
    if (namesakes.isEmpty) return const [];
    namesake = rng.shuffle(namesakes.values.toList()).first;
  }

  for (final level in levels) {
    final byId = <String, Entity>{};
    for (final o in bookOccurrences) {
      if (!canOppose(o.entity)) continue;
      if (!_matchesWhoProximity(
        level: level,
        occurrence: o,
        verse: verse,
        verseOrdinal: verseOrdinal,
        samePericope: samePericope,
        contextVerseIds: contextVerseIds,
      )) {
        continue;
      }
      byId.putIfAbsent(o.entity.id, () => o.entity);
    }
    // Un seul choix par nom affiché normalisé (pas deux « Jean »).
    final seenNames = <String>{
      correctNorm,
      if (namesake != null) normaliser(namesake.displayName),
    };
    final pool = <Entity>[];
    for (final e in byId.values) {
      final n = normaliser(e.displayName);
      if (!seenNames.add(n)) continue;
      pool.add(e);
    }
    final rest = need - (namesake == null ? 0 : 1);
    if (pool.length < rest) continue;
    return [?namesake, ...rng.shuffle(pool).take(rest)];
  }
  return const [];
}

bool _matchesWhoProximity({
  required DistractorProximity level,
  required WhoEntityOccurrence occurrence,
  required Verse verse,
  required int verseOrdinal,
  required SamePericope samePericope,
  required List<String> contextVerseIds,
}) {
  switch (level) {
    case DistractorProximity.distant:
      return true;
    case DistractorProximity.medium:
      return (occurrence.chapter - verse.chapter).abs() <= 3;
    case DistractorProximity.close:
      return occurrence.chapter == verse.chapter;
    case DistractorProximity.neighbor:
      return (occurrence.ordinal - verseOrdinal).abs() <= 5 ||
          samePericope.contains(occurrence.verseId);
    case DistractorProximity.veryClose:
      return contextVerseIds.contains(occurrence.verseId) ||
          occurrence.verseId == verse.id;
  }
}

int? _ordinalOf(String verseId, List<WhoEntityOccurrence> pool) {
  for (final o in pool) {
    if (o.verseId == verseId) return o.ordinal;
  }
  return null;
}
