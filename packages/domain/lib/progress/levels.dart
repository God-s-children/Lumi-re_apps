/// Niveaux, validation des séries, épuisement et livre couvert (LUM-072,
/// PROG-05 à 08, section 4.5 des tickets).
library;

import '../config/parametres.dart';
import '../model/journal.dart';
import '../model/projections.dart';
import '../model/series.dart';
import 'projection.dart';
import 'user_state.dart';

/// L'état d'un niveau, tel que la page du livre l'affiche.
enum LevelState {
  /// Pas encore ouvert.
  locked,

  /// Ouvert, aucune série commencée.
  open,

  /// Au moins une série de découverte commencée.
  inProgress,

  /// Épuisé : plus assez de versets nouveaux pour une série (PROG-07).
  completed,
}

/// Le score d'une série : 1 par réponse juste, 0 par réponse fausse,
/// divisé par le nombre de **questions** (section 4.5, D24). 0 si le
/// nombre de questions est inconnu.
double seriesScore(SeriesRecord series) {
  final n = series.questionCount;
  return n == null || n == 0 ? 0 : series.correctCount / n;
}

/// Vrai si la série est **complète** (toutes ses questions ont une
/// réponse) et atteint le seuil de sa ligne de grille (PROG-06, section
/// 4.5). Le calcul se fait en entiers : 7 sur 10 valide bien un seuil de
/// 70 %.
bool reachesThreshold(SeriesRecord series, int gridRow) {
  final threshold = (seriesPassThreshold(gridRow) * 100).round();
  final n = series.questionCount;
  return n != null &&
      n > 0 &&
      series.isComplete &&
      series.correctCount * 100 >= threshold * n;
}

/// L'état d'une série d'après le journal : en cours, abandonnée, validée ou
/// non validée. [questionCount] est le nombre de questions de la série
/// (celui de la `Series`) ; il sert si l'événement `started` ne le donne
/// pas. Une série n'est validée que si toutes ont reçu une réponse.
SeriesState seriesStateOf(
  SeriesRecord series, {
  required int gridRow,
  required int questionCount,
}) {
  final known = series.questionCount == null
      ? series.copyWith(questionCount: questionCount)
      : series;
  return switch (series.outcome) {
    SeriesEventType.started => SeriesState.inProgress,
    SeriesEventType.abandoned => SeriesState.abandoned,
    SeriesEventType.completed =>
      reachesThreshold(known, gridRow)
          ? SeriesState.passed
          : SeriesState.failed,
  };
}

/// Nombre minimal de versets nouveaux pour une série de découverte
/// (GEN-04) : 10, ou 5 pour un livre à un seul niveau.
int minimumSeriesLength(BookFacts facts) =>
    facts.levelCount == 1 ? seriesMinLengthSingleLevel : seriesMinLength;

/// Les versets du budget de [level] pas encore vus (les candidats d'une
/// série de découverte, GEN-04).
List<String> unseenVerses(BookState state, BookFacts facts, int level) => [
  for (final id in facts.eligibleVerseIdsByLevel[level] ?? const <String>[])
    if (!state.seen.containsKey(id)) id,
];

/// Vrai si [level] n'a plus assez de versets nouveaux pour une série.
bool isExhausted(BookState state, BookFacts facts, int level) =>
    unseenVerses(state, facts, level).length < minimumSeriesLength(facts);

/// Nombre de séries de découverte validées à [level] : terminées,
/// complètes (toutes les questions ont une réponse) et au-dessus du seuil
/// (PROG-06, section 4.5).
int passedDiscoverySeries(BookState state, BookFacts facts, int level) => state
    .series
    .values
    .where(
      (s) =>
          s.kind == SeriesKind.discovery &&
          s.level == level &&
          s.outcome == SeriesEventType.completed &&
          reachesThreshold(s, facts.gridRowByLevel[level] ?? level),
    )
    .length;

/// La progression complète d'un livre (PROG-03 à 08).
BookProgress bookProgress(BookState state, BookFacts facts) {
  final passed = {
    for (var l = 1; l <= facts.levelCount; l++)
      if (passedDiscoverySeries(state, facts, l) case final n when n > 0) l: n,
  };
  final exhausted = [
    for (var l = 1; l <= facts.levelCount; l++)
      if (isExhausted(state, facts, l)) l,
  ];
  // PROG-05 : le niveau 1 est ouvert d'office ; N+1 s'ouvre après le nombre
  // de séries validées requis à N, ou quand N est épuisé.
  final unlocked = <int>[1];
  for (var l = 1; l < facts.levelCount; l++) {
    if ((passed[l] ?? 0) >= passedSeriesToUnlockNextLevel ||
        exhausted.contains(l)) {
      unlocked.add(l + 1);
    } else {
      break;
    }
  }
  return coverageProgress(state, facts).copyWith(
    unlockedLevels: unlocked,
    exhaustedLevels: exhausted,
    passedSeriesByLevel: passed,
  );
}

/// L'état de chaque niveau, de 1 à `levelCount`.
Map<int, LevelState> levelStates(BookState state, BookFacts facts) {
  final progress = bookProgress(state, facts);
  return {
    for (var l = 1; l <= facts.levelCount; l++)
      l: !progress.unlockedLevels.contains(l)
          ? LevelState.locked
          : progress.exhaustedLevels.contains(l)
          ? LevelState.completed
          : state.series.values.any(
              (s) => s.kind == SeriesKind.discovery && s.level == l,
            )
          ? LevelState.inProgress
          : LevelState.open,
  };
}

/// La série de découverte en cours à [level], à reprendre (PROG-10), ou
/// `null`.
SeriesRecord? discoverySeriesInProgress(BookState state, int level) => state
    .series
    .values
    .where(
      (s) =>
          s.kind == SeriesKind.discovery && s.level == level && s.isInProgress,
    )
    .firstOrNull;

/// Vrai si une nouvelle série de découverte peut commencer à [level] : le
/// niveau est ouvert, il n'est pas épuisé, et aucune autre série de
/// découverte n'y est en cours (PROG-06 : une seule à la fois).
bool canStartDiscoverySeries(BookState state, BookFacts facts, int level) {
  final progress = bookProgress(state, facts);
  return progress.unlockedLevels.contains(level) &&
      !progress.exhaustedLevels.contains(level) &&
      discoverySeriesInProgress(state, level) == null;
}
