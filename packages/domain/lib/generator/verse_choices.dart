/// Les versets d'un livre, prêts à servir de choix longs (D26) : suites de
/// verset et versets suivants.
library;

import '../model/corpus.dart';
import '../ports/corpus_repository.dart';
import '../text/normaliser.dart';
import 'grid.dart';
import 'prng.dart';

/// Mots au moins de chaque côté de la coupure d'un verset.
const int versePartMinWords = 4;

/// Mots au plus dans la fin proposée.
const int verseEndingMaxWords = 20;

/// Longueur maximale d'un verset proposé comme choix.
const int nextVerseMaxLength = 200;

/// Une façon de couper un verset en deux, à une ponctuation.
class VerseCut {
  VerseCut({required this.verse, required this.offset});

  final Verse verse;

  /// Position du premier caractère de la fin dans [Verse.text].
  final int offset;

  /// Le début affiché, espace finale comprise : début + fin redonne
  /// exactement le verset.
  late final String beginning = verse.text.substring(0, offset);
  late final String ending = verse.text.substring(offset);
}

/// Les versets d'un livre qu'on peut proposer comme choix.
///
/// Les calculs sont gardés d'une question à l'autre.
class BookVerseChoices {
  BookVerseChoices({
    required this.verses,
    required Set<String> ineligibleIds,
    required Set<String> sensitiveIds,
  }) : _ineligible = ineligibleIds,
       _sensitive = sensitiveIds;

  /// À partir des annotations du livre ([loadAnnotations]).
  factory BookVerseChoices.of(
    List<Verse> verses,
    Map<String, VerseAnnotation> annotations,
  ) => BookVerseChoices(
    verses: verses,
    ineligibleIds: {
      for (final v in verses)
        if (!(annotations[v.id]?.eligible ?? false)) v.id,
    },
    sensitiveIds: {
      for (final v in verses)
        if (annotations[v.id]?.sensitiveOutOfContext ?? false) v.id,
    },
  );

  /// Tous les versets du livre, dans l'ordre canonique.
  final List<Verse> verses;
  final Set<String> _ineligible;
  final Set<String> _sensitive;

  late final Map<String, int> _ordinal = {
    for (var i = 0; i < verses.length; i++) verses[i].id: i,
  };

  /// Textes présents plusieurs fois dans le livre.
  late final Set<String> _repeated = () {
    final seen = <String>{};
    return {
      for (final v in verses)
        if (!seen.add(v.normalizedText)) v.normalizedText,
    };
  }();

  /// Vrai si le livre contient ailleurs un verset au texte identique : on ne
  /// peut alors demander ni son chapitre ni son épisode (Marc 4:23 et 7:16).
  bool isRepeated(Verse v) => _repeated.contains(v.normalizedText);

  /// Les versets qui disent presque la même chose que [verse], ailleurs dans
  /// le livre (Matthieu 10:39 et 16:25) : leur épisode serait lui aussi une
  /// bonne réponse à « quel épisode ? ».
  Set<String> closeTo(Verse verse) => _closeIds.putIfAbsent(verse.id, () {
    final (all, long) = _wordSets(verse);
    return {
      for (final v in verses)
        if (v.id != verse.id)
          if (_wordSets(v) case (final otherAll, final otherLong)
              when _share(all, otherAll, atLeast: 4) > 0.5 ||
                  _share(long, otherLong, atLeast: 3) >= 0.4)
            v.id,
    };
  });

  final Map<String, Set<String>> _closeIds = {};
  final Map<String, (Set<String>, Set<String>)> _setsOf = {};

  /// Les mots de [verse], et parmi eux ceux de quatre lettres ou plus.
  (Set<String>, Set<String>) _wordSets(Verse verse) =>
      _setsOf.putIfAbsent(verse.id, () {
        final all = {
          for (final w in verse.normalizedText.split(' '))
            if (w.isNotEmpty) w,
        };
        return (
          all,
          {
            for (final w in all)
              if (w.length >= 4) w,
          },
        );
      });

  /// Part des mots communs à [a] et [b] ; 0 si l'un a moins de [atLeast]
  /// mots (« Jésus leur dit : » ne ressemble à rien de précis).
  static double _share(Set<String> a, Set<String> b, {required int atLeast}) {
    if (a.length < atLeast || b.length < atLeast) return 0;
    final common = a.where(b.contains).length;
    return common / (a.length + b.length - common);
  }

  final Map<String, List<VerseCut>> _cuts = {};
  final Map<String, List<String>> _wordsOf = {};

  List<String> _words(String text) => _wordsOf.putIfAbsent(
    text,
    () => [
      for (final w in normaliser(text).split(' '))
        if (w.isNotEmpty) w,
    ],
  );

  final Map<String, String> _firstWordOf = {};

  /// Le premier de [_words], ou vide : seul le début du texte est lu. Toutes
  /// les fins de versets du livre passent par ici (LUM-053).
  String _firstWord(String text) => _firstWordOf.putIfAbsent(text, () {
    for (final m in _token.allMatches(text)) {
      final n = normaliser(m[0]!);
      if (n.isNotEmpty) return n.split(' ').first;
    }
    return '';
  });

  final Map<String, (bool, bool)> _shapeOf = {};

  /// Majuscule au début, fin de phrase à la fin.
  (bool, bool) _shape(String text) => _shapeOf.putIfAbsent(
    text,
    () => (_startsUpper(text), _endsSentence(text)),
  );

  /// Un verset montré seul, hors de son passage : jamais un verset écarté
  /// ni un verset sensible hors contexte.
  bool canStandAlone(Verse v) =>
      !_ineligible.contains(v.id) && !_sensitive.contains(v.id);

  int? ordinalOf(String verseId) => _ordinal[verseId];

  /// Les coupures possibles de [verse].
  List<VerseCut> cutsOf(Verse verse) =>
      _cuts.putIfAbsent(verse.id, () => _computeCuts(verse));

  static List<VerseCut> _computeCuts(Verse verse) {
    // La coupure suit une espace : aucun mot n'est à cheval, et les mots se
    // comptent une seule fois pour toutes les coupures du verset.
    final starts = _wordStarts(verse.text).toList();
    return [
      for (final m in _cutPoint.allMatches(verse.text))
        // Une indication entre parenthèses n'est pas une suite de verset.
        if (!verse.text.startsWith('(', m.end))
          if (starts.where((s) => s < m.end).length case final before
              when before >= versePartMinWords &&
                  starts.length - before >= versePartMinWords &&
                  starts.length - before <= verseEndingMaxWords)
            VerseCut(verse: verse, offset: m.end),
    ];
  }

  /// Le verset juste après [verse] dans son chapitre, s'il peut être la
  /// bonne réponse ; `null` sinon.
  Verse? nextOf(Verse verse) {
    final i = _ordinal[verse.id];
    if (i == null || i + 1 >= verses.length) return null;
    final next = verses[i + 1];
    if (next.chapter != verse.chapter || next.number != verse.number + 1) {
      return null;
    }
    // Un texte présent deux fois rendrait la question ambiguë.
    if (isRepeated(verse)) return null;
    return _canBeChoice(next) ? next : null;
  }

  bool _canBeChoice(Verse v) =>
      v.text.length <= nextVerseMaxLength &&
      !_ineligible.contains(v.id) &&
      !isRepeated(v);

  /// [need] versets du livre à proposer à côté de [correct].
  List<Verse> versesLike({
    required Verse correct,
    required Verse shown,
    required Set<String> hiddenIds,
    required int need,
    required DistractorProximity proximity,
    required Prng rng,
  }) => _pick(
    need: need,
    proximity: proximity,
    from: correct,
    correctText: correct.text,
    rng: rng,
    candidates: (v) =>
        v.id == correct.id ||
            v.id == shown.id ||
            hiddenIds.contains(v.id) ||
            !canStandAlone(v) ||
            !_canBeChoice(v)
        ? const []
        : [(v, v.text)],
  );

  /// [need] fins d'autres versets à proposer à côté de celle de [cut].
  List<String> endingsLike({
    required VerseCut cut,
    required Set<String> hiddenIds,
    required int need,
    required DistractorProximity proximity,
    required Prng rng,
  }) {
    final start = normaliser(cut.beginning);
    return [
      for (final (_, text) in _pickPairs(
        need: need,
        proximity: proximity,
        from: cut.verse,
        correctText: cut.ending,
        sameFirstWord: true,
        rng: rng,
        candidates: (v) =>
            v.id == cut.verse.id ||
                hiddenIds.contains(v.id) ||
                !canStandAlone(v) ||
                // Même début, autre fin : elle serait juste aussi.
                v.normalizedText.startsWith(start)
            ? const []
            : [for (final c in cutsOf(v)) (v, c.ending)],
      ))
        text,
    ];
  }

  List<Verse> _pick({
    required int need,
    required DistractorProximity proximity,
    required Verse from,
    required String correctText,
    required Prng rng,
    required Iterable<(Verse, String)> Function(Verse) candidates,
  }) => [
    for (final (v, _) in _pickPairs(
      need: need,
      proximity: proximity,
      from: from,
      correctText: correctText,
      rng: rng,
      candidates: candidates,
    ))
      v,
  ];

  /// Des choix de même allure que la bonne réponse : casse initiale, fin de
  /// phrase, longueur proche, et si possible le même premier mot. On élargit
  /// d'abord le voisinage, puis la longueur.
  List<(Verse, String)> _pickPairs({
    required int need,
    required DistractorProximity proximity,
    required Verse from,
    required String correctText,
    required Prng rng,
    required Iterable<(Verse, String)> Function(Verse) candidates,

    /// Chercher d'abord, dans tout le livre, des choix qui commencent par
    /// le même mot : la grammaire ne désigne alors aucune réponse.
    bool sameFirstWord = false,
  }) {
    final fromOrdinal = _ordinal[from.id] ?? 0;
    final shape = _shape(correctText);
    final correctWords = _words(correctText);
    final first = correctWords.isEmpty ? '' : correctWords.first;

    for (final (tolerance, strict) in [
      if (sameFirstWord) (0.35, true),
      (0.35, false),
      (0.7, false),
    ]) {
      final slack = correctText.length * tolerance;
      for (var level = proximity.index; level >= 0; level--) {
        final near = DistractorProximity.values[level];
        final pool = <(Verse, String)>[];
        for (var i = 0; i < verses.length; i++) {
          final v = verses[i];
          if (!_isNear(near, v, from, (i - fromOrdinal).abs())) continue;
          for (final c in candidates(v)) {
            final text = c.$2;
            if ((text.length - correctText.length).abs() > slack) continue;
            if (_shape(text) != shape) continue;
            if (strict && _firstWord(text) != first) continue;
            pool.add(c);
          }
        }
        if (pool.length < need) continue;
        final shuffled = rng.shuffle(pool);
        final ordered = [
          for (final c in shuffled)
            if (_firstWord(c.$2) == first) c,
          for (final c in shuffled)
            if (_firstWord(c.$2) != first) c,
        ];
        final picked = <(Verse, String)>[];
        final usedVerses = <String>{};
        final usedWords = [correctWords.toSet()];
        for (final c in ordered) {
          if (picked.length >= need) break;
          if (usedVerses.contains(c.$1.id)) continue;
          final words = _words(c.$2).toSet();
          if (usedWords.any((w) => _tooClose(w, words))) continue;
          usedVerses.add(c.$1.id);
          usedWords.add(words);
          picked.add(c);
        }
        if (picked.length >= need) return picked;
      }
    }
    return const [];
  }

  static bool _isNear(
    DistractorProximity proximity,
    Verse v,
    Verse from,
    int gap,
  ) => switch (proximity) {
    DistractorProximity.distant => true,
    DistractorProximity.medium => (v.chapter - from.chapter).abs() <= 3,
    DistractorProximity.close => v.chapter == from.chapter,
    DistractorProximity.neighbor => gap <= 10,
    DistractorProximity.veryClose => gap <= 6,
  };
}

/// Les annotations de [verses], par identifiant de verset.
Future<Map<String, VerseAnnotation>> loadAnnotations(
  CorpusRepository corpus,
  List<Verse> verses,
) async => {for (final v in verses) v.id: ?await corpus.annotation(v.id)};

/// Nombre de mots de [text] (la ponctuation isolée ne compte pas).
int wordCount(String text) => _wordStarts(text).length;

/// Position de chaque mot de [text] : une suite sans espace qui contient une
/// lettre ou un chiffre.
Iterable<int> _wordStarts(String text) => _token
    .allMatches(text)
    .where((m) => _letterOrDigit.hasMatch(m[0]!))
    .map((m) => m.start);

final RegExp _cutPoint = RegExp(r'[,;:.!?]\s+');
final RegExp _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
final RegExp _token = RegExp(r'\S+');
final RegExp _firstLetter = RegExp(r'\p{L}', unicode: true);
final RegExp _sentenceEnd = RegExp(r'[.!?…]\S?$');

bool _startsUpper(String text) {
  final letter = _firstLetter.firstMatch(text)?[0];
  return letter != null && letter != letter.toLowerCase();
}

bool _endsSentence(String text) => _sentenceEnd.hasMatch(text);

/// Vrai si deux choix disent presque la même chose (plus de 60 % de mots
/// communs) : la question se jouerait sur un détail.
bool _tooClose(Set<String> a, Set<String> b) {
  if (a.isEmpty || b.isEmpty) return true;
  final common = a.where(b.contains).length;
  return common / (a.length + b.length - common) > 0.6;
}
