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

  /// Nombre de trous pour cette ligne : le maximum prévu (tirage 1..max
  /// dans le générateur selon les mots disponibles).
  int get blankBudget => maxBlanks;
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
