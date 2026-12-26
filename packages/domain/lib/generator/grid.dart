/// Paramètres de la grille de génération (section 4.2, LUM-043+).
library;

import '../model/question.dart';

/// Proximité des distracteurs (section 4.3).
enum DistractorProximity {
  /// N'importe où dans le livre (même catégorie).
  distant,

  /// Chapitre ±3.
  medium,

  /// Même chapitre.
  close,

  /// Même péricope, ou ±5 versets sans palier B.
  neighbor,

  /// Voisins **et** distance d'édition ≤ 3 ou même initiale.
  veryClose,
}

/// Réglages d'une ligne de la grille (1 à 10).
class GridRowSettings {
  const GridRowSettings({
    required this.row,
    required this.contextRadius,
    required this.choiceCount,
    required this.minBlanks,
    required this.maxBlanks,
    required this.proximity,
    required this.severity,
  });

  final int row;

  /// Nombre de versets de contexte de chaque côté (±k).
  final int contextRadius;

  /// Nombre de choix proposés (A, B, C…).
  final int choiceCount;

  final int minBlanks;
  final int maxBlanks;
  final DistractorProximity proximity;

  /// Sévérité du validateur (TROU_LIBRE) ; ignorée pour TROU_CHOIX.
  final Severity? severity;
}

/// Les 10 lignes de la grille.
const List<GridRowSettings> gridRows = [
  GridRowSettings(
    row: 1,
    contextRadius: 2,
    choiceCount: 3,
    minBlanks: 1,
    maxBlanks: 1,
    proximity: DistractorProximity.distant,
    severity: null,
  ),
  GridRowSettings(
    row: 2,
    contextRadius: 2,
    choiceCount: 4,
    minBlanks: 1,
    maxBlanks: 1,
    proximity: DistractorProximity.distant,
    severity: null,
  ),
  GridRowSettings(
    row: 3,
    contextRadius: 1,
    choiceCount: 4,
    minBlanks: 1,
    maxBlanks: 1,
    proximity: DistractorProximity.medium,
    severity: null,
  ),
  GridRowSettings(
    row: 4,
    contextRadius: 1,
    choiceCount: 4,
    minBlanks: 1,
    maxBlanks: 1,
    proximity: DistractorProximity.medium,
    severity: Severity.lenient,
  ),
  GridRowSettings(
    row: 5,
    contextRadius: 1,
    choiceCount: 4,
    minBlanks: 1,
    maxBlanks: 2,
    proximity: DistractorProximity.medium,
    severity: Severity.lenient,
  ),
  GridRowSettings(
    row: 6,
    contextRadius: 0,
    choiceCount: 4,
    minBlanks: 2,
    maxBlanks: 2,
    proximity: DistractorProximity.close,
    severity: Severity.normal,
  ),
  GridRowSettings(
    row: 7,
    contextRadius: 0,
    choiceCount: 5,
    minBlanks: 2,
    maxBlanks: 2,
    proximity: DistractorProximity.neighbor,
    severity: Severity.normal,
  ),
  GridRowSettings(
    row: 8,
    contextRadius: 0,
    choiceCount: 5,
    minBlanks: 2,
    maxBlanks: 3,
    proximity: DistractorProximity.neighbor,
    severity: Severity.normal,
  ),
  GridRowSettings(
    row: 9,
    contextRadius: 0,
    choiceCount: 5,
    minBlanks: 3,
    maxBlanks: 3,
    proximity: DistractorProximity.veryClose,
    severity: Severity.strict,
  ),
  GridRowSettings(
    row: 10,
    contextRadius: 0,
    choiceCount: 5,
    minBlanks: 3,
    maxBlanks: 3,
    proximity: DistractorProximity.veryClose,
    severity: Severity.strict,
  ),
];

/// Réglages de la ligne [row] (1..10).
GridRowSettings gridRowSettings(int row) {
  if (row < 1 || row > 10) {
    throw RangeError.range(row, 1, 10, 'row');
  }
  return gridRows[row - 1];
}

/// Longueur cible d'une série de découverte pour la ligne [row] (section 4.2).
int seriesLengthForRow(int row) {
  if (row < 1 || row > 10) {
    throw RangeError.range(row, 1, 10, 'row');
  }
  const lengths = [10, 11, 12, 13, 14, 16, 17, 18, 19, 20];
  return lengths[row - 1];
}

/// Poids des patrons d'une ligne (section 4.2, D26), avant redistribution.
Map<PatternId, int> patternWeightsForRow(int row) {
  if (row < 1 || row > 10) {
    throw RangeError.range(row, 1, 10, 'row');
  }
  return switch (row) {
    1 => {
      PatternId.fillBlankChoice: 30,
      PatternId.verseEnding: 30,
      PatternId.chapter: 20,
      PatternId.who: 20,
    },
    2 => {
      PatternId.fillBlankChoice: 35,
      PatternId.verseEnding: 30,
      PatternId.chapter: 20,
      PatternId.who: 15,
    },
    3 => {
      PatternId.fillBlankChoice: 20,
      PatternId.verseEnding: 25,
      PatternId.chapter: 25,
      PatternId.episode: 30,
    },
    4 => {
      PatternId.fillBlankTyped: 20,
      PatternId.verseEnding: 15,
      PatternId.nextVerse: 20,
      PatternId.chapter: 20,
      PatternId.order: 25,
    },
    5 => {
      PatternId.fillBlankTyped: 20,
      PatternId.nextVerse: 25,
      PatternId.trueFalse: 30,
      PatternId.who: 25,
    },
    6 => {
      PatternId.fillBlankTyped: 25,
      PatternId.nextVerse: 25,
      PatternId.trueFalse: 25,
      PatternId.who: 25,
    },
    7 => {
      PatternId.nextVerse: 30,
      PatternId.chapter: 20,
      PatternId.trueFalse: 30,
      PatternId.episode: 20,
    },
    8 => {
      PatternId.fillBlankTyped: 35,
      PatternId.nextVerse: 25,
      PatternId.order: 20,
      PatternId.who: 20,
    },
    9 => {
      PatternId.fillBlankTyped: 30,
      PatternId.nextVerse: 25,
      PatternId.chapter: 20,
      PatternId.trueFalse: 25,
    },
    10 => {for (final p in PatternId.values) p: 1},
    _ => throw StateError('ligne $row'),
  };
}

/// Patron « à compléter » garanti pour la ligne (section 4.2).
PatternId fillPatternForRow(int row) =>
    row <= 3 ? PatternId.fillBlankChoice : PatternId.fillBlankTyped;
