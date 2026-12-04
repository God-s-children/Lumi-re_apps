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
