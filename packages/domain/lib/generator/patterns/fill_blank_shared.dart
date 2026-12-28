/// Masquage commun à TROU_CHOIX et TROU_LIBRE (LUM-043, LUM-044).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../text/normaliser.dart';
import '../grid.dart';
import '../prng.dart';

/// Mots masquables non vides du verset.
List<MaskableWord> usableMaskableWords(Verse verse, VerseAnnotation ann) => [
  for (final w in ann.maskableWords)
    if (formOf(verse, w).trim().isNotEmpty) w,
];

/// Mots qu'on devine sans connaître le verset (#229) : interjections,
/// auxiliaires, verbes et adverbes très fréquents, mots-outils et
/// interrogatifs. Formes normalisées.
///
/// Un trou sur « Dieu a ____ croître » se résout par la grammaire seule ;
/// « ____ est ton nom ? » avec « Quel » n'enseigne rien. On ne masque
/// donc jamais ces mots, et on ne les propose pas non plus comme leurres.
const Set<String> motsBanals = {
  // Interjections et présentatifs.
  'o', 'ah', 'oh', 'he', 'helas', 'voici', 'voila',
  // Interrogatifs, relatifs, déterminants et mots-outils (#229 / phase 1).
  'quel', 'quelle', 'quels', 'quelles', 'qui', 'que', 'dont', 'ou',
  'combien', 'plusieurs', 'quelques', 'chaque', 'certain', 'certaine',
  'certains', 'certaines', 'tout', 'toute', 'tous', 'toutes', 'aucun',
  'aucune', 'autre', 'autres', 'meme', 'memes', 'tel', 'telle', 'tels',
  'telles', 'lequel', 'laquelle', 'lesquels', 'lesquelles', 'duquel',
  'desquels', 'auquel', 'auxquels',
  // être, avoir.
  'est', 'sont', 'etait', 'etaient', 'fut', 'furent', 'sera', 'seront',
  'serait', 'soit', 'soient', 'etre', 'ete', 'ai', 'as', 'a', 'avons',
  'avez', 'ont', 'avait', 'avaient', 'eut', 'eurent', 'aura', 'auront',
  'aurait', 'avoir', 'eu',
  // faire, dire, aller, venir, voir, donner, prendre, mettre, parler.
  'fait', 'fais', 'faites', 'font', 'faire', 'fit', 'firent', 'fera',
  'feront', 'ferai', 'faisait', 'faisaient', 'dit', 'dis', 'disait',
  'disaient', 'dirent', 'dire', 'dira', 'disant', 'dites', 'va', 'vont',
  'alla', 'allerent', 'aller', 'allez', 'allons', 'ira', 'iront', 'vint',
  'vinrent', 'viens', 'vient', 'venez', 'venu', 'venus', 'venir', 'viendra',
  'vit', 'virent', 'voir', 'voit', 'voyez', 'voyant', 'vu', 'donna', 'donne',
  'donnez', 'donner', 'donnera', 'donnerai', 'prit', 'prirent', 'prendre',
  'prenez', 'pris', 'mit', 'mirent', 'mettre', 'mis', 'repondit',
  'repondirent', 'parla', 'parlerent', 'parle',
  // Adverbes et quantifieurs.
  'ainsi', 'alors', 'aussi', 'encore',
  'rien', 'bien', 'tres', 'plus', 'moins', 'pourquoi', 'maintenant',
  'comment',
};

/// Vrai si la forme ne doit jamais être un trou ni un leurre (#229) :
/// mot banal, ou forme tronquée par une élision (`Quoiqu`, `aujourd`).
bool estFormeExclue(String form) => estNormaliseExclue(normaliser(form));

/// [estFormeExclue], pour une forme déjà normalisée.
bool estNormaliseExclue(String n) =>
    n.isEmpty || motsBanals.contains(n) || n.endsWith('qu') || n == 'aujourd';

/// Vrai si le mot est suivi d'une apostrophe dans le texte (`jusqu’`).
bool estElide(String text, MaskableWord w) {
  final next = w.end + 1;
  if (next >= text.length) return false;
  return text[next] == '\u2019' || text[next] == "'";
}

/// Mots « de savoir » (#229) : masquables, non banals, non élidés, et
/// absents du reste du verset et des versets de contexte affichés.
///
/// Un mot visible ailleurs à l'écran donne la réponse : on ne le masque
/// pas. Le pluriel et le singulier comptent comme la même forme.
List<MaskableWord> knowledgeWords(
  Verse verse,
  VerseAnnotation ann, {
  List<String> contextTexts = const [],
}) {
  final verseNorm = ' ${normaliser(verse.text)} ';
  final contextNorm = ' ${contextTexts.map(normaliser).join(' ')} ';
  return [
    for (final w in usableMaskableWords(verse, ann))
      if (!estFormeExclue(formOf(verse, w)) &&
          !estElide(verse.text, w) &&
          !_visibleAilleurs(
            normaliser(formOf(verse, w)),
            verseNorm,
            contextNorm,
          ))
        w,
  ];
}

bool _visibleAilleurs(String n, String verseNorm, String contextNorm) {
  for (final v in _variantes(n)) {
    if (_occurrences(verseNorm, ' $v ') > (v == n ? 1 : 0)) return true;
    if (contextNorm.contains(' $v ')) return true;
  }
  return false;
}

List<String> _variantes(String n) => [
  n,
  '${n}s',
  if (n.length > 3 && (n.endsWith('s') || n.endsWith('x')))
    n.substring(0, n.length - 1),
];

int _occurrences(String hay, String needle) {
  var count = 0;
  var i = hay.indexOf(needle);
  while (i >= 0) {
    count++;
    i = hay.indexOf(needle, i + 1);
  }
  return count;
}

/// Mot à gauche d'une position, normalisé ; suivi de `'` s'il est élidé
/// (`l’` donne `l'`, `de ` donne `de`). Vide en début de verset.
String leftWordBefore(String text, int start) {
  var i = start - 1;
  var elided = false;
  if (i >= 0 && (text[i] == '\u2019' || text[i] == "'")) {
    elided = true;
    i--;
  } else {
    while (i >= 0 && text[i] == ' ') {
      i--;
    }
  }
  final end = i + 1;
  while (i >= 0 && _estLettre(text, i)) {
    i--;
  }
  final word = normaliser(text.substring(i + 1, end));
  if (word.isEmpty) return '';
  return elided ? "$word'" : word;
}

/// Les lettres courantes du français d'abord : l'expression régulière, plus
/// lente, ne sert que pour les autres caractères (LUM-053).
bool _estLettre(String text, int i) {
  final c = text.codeUnitAt(i);
  if (c < 0x80) return (c | 0x20) >= 0x61 && (c | 0x20) <= 0x7A;
  if (c >= 0xC0 && c <= 0xFF) return c != 0xD7 && c != 0xF7;
  return _lettre.hasMatch(text[i]);
}

final RegExp _lettre = RegExp(r'\p{L}', unicode: true);

const Set<String> _elidables = {
  'le',
  'la',
  'de',
  'que',
  'je',
  'me',
  'te',
  'se',
  'ne',
  'ce',
};

const Set<String> _determinants = {
  'les',
  'des',
  'ces',
  'mes',
  'tes',
  'ses',
  'nos',
  'vos',
  'leurs',
  'aux',
  'plusieurs',
  'quelques',
  'le',
  'la',
  "l'",
  'un',
  'une',
  'du',
  'au',
  'ce',
  'cet',
  'cette',
  'mon',
  'ton',
  'son',
  'ma',
  'ta',
  'sa',
  'notre',
  'votre',
  'leur',
};

/// Vrai si [candidate] peut suivre [left] aussi bien que [correct] (#229) :
/// élision (`l’` + voyelle ou h, `le` + consonne) et, après un
/// déterminant, même marque du pluriel que la bonne réponse.
bool compatibleAvecGauche(String left, String candidate, String correct) =>
    accordeAvecGauche(left, normaliser(candidate), normaliser(correct));

/// [compatibleAvecGauche], pour des formes déjà normalisées.
/// Un [nombre] n'a pas de pluriel : « six » et « dix » n'en sont pas un.
bool accordeAvecGauche(
  String left,
  String c,
  String correct, {
  bool nombre = false,
}) {
  if (c.isEmpty) return false;
  final voyelle = 'aeiouy'.contains(c[0]);
  if (left.endsWith("'")) {
    if (!voyelle && c[0] != 'h') return false;
  } else if (_elidables.contains(left) && voyelle) {
    return false;
  }
  if (!nombre &&
      _determinants.contains(left) &&
      !_invariables.contains(correct) &&
      _pluriel(c) != _pluriel(correct)) {
    return false;
  }
  return true;
}

/// Noms fréquents qui finissent par « s », « x » ou « z » au singulier :
/// on ne sait pas s'ils sont au pluriel, on ne compare donc pas.
const Set<String> _invariables = {
  'fils', 'corps', 'temps', 'pays', 'bras', 'bois', 'mois', 'repas', //
  'repos', 'poids', 'puits', 'palais', 'dos', 'os', 'avis', 'cas', 'choix',
  'voix', 'croix', 'prix', 'paix', 'faux', 'nez', 'riz', 'progres', 'proces',
  'exces', 'acces', 'succes', 'mepris', 'tapis', 'sens', 'propos', 'refus',
  'souris', 'brebis', 'discours', 'secours', 'concours', 'parvis', 'paradis',
  'buis', 'tas', 'pas', 'jus', 'lis', 'ours', 'epoux',
};

bool _pluriel(String n) =>
    n.endsWith('s') || n.endsWith('x') || n.endsWith('z');

int blankCountFor(GridRowSettings settings, int available, Prng rng) {
  final max = settings.maxBlanks < available ? settings.maxBlanks : available;
  final min = settings.minBlanks < max ? settings.minBlanks : max;
  if (min >= max) return max;
  return min + rng.nextInt(max - min + 1);
}

/// Poids de tirage : les noms propres, titres divins et nombres passent
/// devant les noms communs, à score corpus égal.
double _poidsTrou(MaskableWord w) {
  final bonus = switch (w.category) {
    MaskableCategory.properName => 3.0,
    MaskableCategory.divineTitle => 2.5,
    MaskableCategory.number => 2.0,
    MaskableCategory.other => 1.0,
  };
  return (w.score * bonus).clamp(0.1, 50.0);
}

/// Tirage pondéré par score et catégorie, sans chevauchement de positions.
List<MaskableWord> pickBlanks(List<MaskableWord> words, int count, Prng rng) {
  final remaining = List<MaskableWord>.of(words)
    ..sort((a, b) => _poidsTrou(b).compareTo(_poidsTrou(a)));
  final picked = <MaskableWord>[];
  while (picked.length < count && remaining.isNotEmpty) {
    final weights = [
      for (final w in remaining) (_poidsTrou(w) * 1000).round().clamp(1, 50000),
    ];
    final i = rng.weightedIndex(weights);
    final w = remaining.removeAt(i);
    final overlaps = picked.any((p) => !(w.end < p.start || w.start > p.end));
    if (!overlaps) picked.add(w);
  }
  return picked;
}

String formOf(Verse verse, MaskableWord w) =>
    verse.text.substring(w.start, w.end + 1);

List<PassageSegment> buildBlankPassage(String text, List<MaskableWord> blanks) {
  final segments = <PassageSegment>[];
  var cursor = 0;
  for (var i = 0; i < blanks.length; i++) {
    final w = blanks[i];
    if (w.start > cursor) {
      segments.add(PassageSegment.text(text.substring(cursor, w.start)));
    }
    segments.add(PassageSegment.blank(i));
    cursor = w.end + 1;
  }
  if (cursor < text.length) {
    segments.add(PassageSegment.text(text.substring(cursor)));
  }
  return segments;
}
