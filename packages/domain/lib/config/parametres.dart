/// Paramètres réglables de Lumière (section 15 de la feuille de route).
///
/// Chaque valeur est documentée dans `docs/parametres.md`. Elles seront
/// calibrées après J1. LUM-040 complète ce fichier avec les autres
/// paramètres.
library;

/// Nombre minimal de mots porteurs de sens pour qu'un verset soit éligible
/// (`ELIG_MIN_MOTS`, ANN-A1, LUM-023).
const int eligMinMots = 4;

/// Part maximale de noms propres parmi les mots porteurs de sens d'un verset
/// éligible (`ELIG_MAX_NOMS_PROPRES`, ANN-A1, LUM-023).
const double eligMaxNomsPropres = 0.5;

/// Poids de (1 − notoriété) dans la difficulté d'un verset
/// (`DIFF_POIDS_NOTORIETE`, ANN-A5, LUM-026). Les trois poids `diffPoids*`
/// sont positifs et font 1.
const double diffPoidsNotoriete = 0.6;

/// Poids de la longueur normalisée (centile du nombre de mots porteurs dans
/// le livre) dans la difficulté (`DIFF_POIDS_LONGUEUR`, ANN-A5, LUM-026).
const double diffPoidsLongueur = 0.25;

/// Poids de la densité de noms propres dans la difficulté
/// (`DIFF_POIDS_NOMS`, ANN-A5, LUM-026).
const double diffPoidsNoms = 0.15;
