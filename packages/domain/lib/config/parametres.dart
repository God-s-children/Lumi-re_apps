/// Paramètres réglables de Lumière (section 15 de la feuille de route).
///
/// Chaque valeur est documentée dans `docs/parametres.md`. Elles seront
/// calibrées après J1.
///
/// Les paramètres ajoutés par LUM-040 portent un nom anglais, selon la
/// convention du contrat de domaine (décision D24). Les sept premiers gardent
/// leur nom d'origine pour ne pas casser la chaîne de PR en cours ; ils seront
/// renommés une fois cette chaîne fusionnée.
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

/// Nombre minimal de versets éligibles par niveau : un livre a
/// `clamp(floor(N_éligibles / versetsMinParNiveau), 1, 10)` niveaux
/// (`VERSETS_MIN_PAR_NIVEAU`, ANN-ALLOC-1, LUM-027).
const int versetsMinParNiveau = 30;

/// Ligne de la grille utilisée par un livre à un seul niveau
/// (`GRILLE_LIVRE_UNIQUE`, ANN-ALLOC-4, LUM-027).
const int grilleLivreUnique = 3;

// ---------------------------------------------------------------------------
// Annotation (section 7)
// ---------------------------------------------------------------------------

/// Taille de l'échantillon relu par livre (`ANN_ECHANTILLON`, ANN-A6,
/// LUM-028).
const int annotationSampleSize = 50;

/// Taux d'erreur maximal toléré dans l'échantillon relu (`ANN_ERREUR_MAX`,
/// ANN-A6, LUM-028).
const double annotationMaxErrorRate = 0.05;

// ---------------------------------------------------------------------------
// Générateur (section 9)
// ---------------------------------------------------------------------------

/// Nombre minimal de questions d'une série de découverte ; en dessous, le
/// niveau est épuisé (`SERIE_MIN`, GEN-04).
const int seriesMinLength = 10;

/// Nombre maximal de questions d'une série (`SERIE_MAX`, GEN-04).
const int seriesMaxLength = 20;

/// Nombre minimal de questions pour un livre à un seul niveau
/// (`SERIE_MIN_COURT`, GEN-04).
const int seriesMinLengthSingleLevel = 5;

/// Notoriété minimale (centile dans le livre, 0..1) pour qu'un verset entre
/// dans une série de découverte sur un grand livre. En dessous, le verset
/// reste éligible pour la couverture, mais le générateur le laisse de côté
/// s'il reste assez de candidats (phase 1 qualité).
const double quizMinNotoriety = 0.35;

/// Nombre minimal de versets candidats dans le niveau avant d'appliquer
/// [quizMinNotoriety]. Les petits livres / niveaux gardent le comportement
/// précédent.
const int quizNotorietyFilterMinCandidates = 60;

/// Au-delà de ce nombre de chapitres, le patron CHAPITRE est désactivé
/// (Psaumes, etc.) : mémoriser un numéro parmi 150 n'enseigne rien.
const int chapterPatternMaxBookChapters = 40;

/// Nombre maximal de questions CHAPITRE dans une même série de découverte.
const int maxChapterQuestionsPerSeries = 1;

/// Plafond de textes à trous (`fillBlankChoice` + `fillBlankTyped`) par série.
/// Séries courtes (≤12) : 1 ; séries longues (≥15) : 2 ; entre les deux : 1.
int maxFillBlanksPerSeries(int seriesLength) => seriesLength >= 15 ? 2 : 1;

/// Nombre maximal de questions « Qui… » dont la bonne réponse est Jésus
/// dans une même série (Évangiles) : au-delà, on privilégie d'autres
/// interlocuteurs.
const int maxJesusWhoPerSeries = 2;

/// Nombre minimal de versets de contexte affichés autour d'un verset
/// sensible hors contexte (`CONTEXTE_MIN_SENSIBLE`, GEN-07).
const int sensitiveMinContext = 2;

/// Nombre de questions de référence enregistrées par patron et par livre
/// pilote (`GEN_GOLDEN_N`, GEN-11).
const int generatorGoldenCount = 100;

/// Durée maximale pour générer une question (`GEN-10`, LUM-053), en
/// microsecondes (50 ms).
const int maxQuestionGenerationMicros = 50 * 1000;

/// Durée maximale pour construire une série (`GEN-10`, LUM-053), en
/// microsecondes (300 ms).
const int maxSeriesGenerationMicros = 300 * 1000;

// ---------------------------------------------------------------------------
// Validateur (section 10)
// ---------------------------------------------------------------------------

/// Fautes de frappe tolérées par mot (VAL-03, section 4.4), selon la
/// sévérité (`lenient`, `normal`, `strict`) et la longueur du mot attendu :
/// `[4 lettres ou moins, 5 à 8, 9 ou plus]`. Une faute est une lettre en
/// trop, en moins, remplacée, ou deux lettres voisines inversées.
const Map<String, List<int>> typoToleranceBySeverity = {
  'lenient': [0, 1, 2],
  'normal': [0, 1, 1],
  'strict': [0, 0, 1],
};

/// Longueur maximale d'un mot « court » (VAL-03) : 4 lettres.
const int shortWordMaxLength = 4;

/// Longueur maximale d'un mot « moyen » (VAL-03) : 8 lettres.
const int mediumWordMaxLength = 8;

/// Fautes tolérées au plus sur un nom propre, quelle que soit la sévérité
/// (VAL-04).
const int properNameMaxTypos = 1;

/// Nombre minimal de cas annotés du corpus de test du validateur
/// (`VAL_CORPUS_MIN`, VAL-08).
const int validatorTestCorpusMin = 300;

/// Taux maximal de refus à tort toléré par le validateur
/// (`VAL_FAUX_REFUS_MAX`, VAL-08).
const double validatorMaxFalseRejectionRate = 0.05;

// ---------------------------------------------------------------------------
// Progression (section 11)
// ---------------------------------------------------------------------------

/// Part de bonnes réponses nécessaire pour valider une série, selon la ligne
/// de la grille (`SEUIL_VALIDATION`, PROG-06, Q7) : 60 % pour les lignes 1 à
/// 3, 70 % pour 4 à 6, 75 % pour 7 à 10.
double seriesPassThreshold(int gridRow) {
  if (gridRow < 1 || gridRow > 10) {
    throw RangeError.range(gridRow, 1, 10, 'gridRow');
  }
  if (gridRow <= 3) return 0.60;
  if (gridRow <= 6) return 0.70;
  return 0.75;
}

/// Nombre de séries de découverte validées qui ouvre le niveau suivant
/// (`NIVEAU_SERIES_VALIDEES`, PROG-05).
const int passedSeriesToUnlockNextLevel = 2;

/// Intervalles des boîtes de Leitner 1 à 5, en jours
/// (`LEITNER_INTERVALLES`, PROG-09).
const List<int> leitnerIntervalsDays = [1, 3, 7, 14, 30];

/// Nombre d'items de révision dus à partir duquel une série de révision est
/// proposée (`REVISION_MIN`, PROG-09, GEN-09).
const int reviewMinDueItems = 5;

/// Longueur maximale d'une série de révision (`REVISION_LONGUEUR`, PROG-09,
/// GEN-09).
const int reviewSeriesLength = 10;

/// Paliers de couverture d'un livre, en pourcentage (PROG-04).
const List<int> coverageMilestones = [10, 25, 50, 75, 100];

// ---------------------------------------------------------------------------
// Encouragements (section 12)
// ---------------------------------------------------------------------------

/// Nombre de derniers messages affichés écartés pour un même événement
/// (`ENC_NON_REPETITION`, ENC-05).
const int encouragementNoRepeatWindow = 5;

/// Nombre minimal de messages par événement fréquent
/// (`ENC_MIN_PAR_EVENEMENT`, ENC-07).
const int encouragementMinPerTrigger = 15;

/// Longueur maximale d'un message affiché sous la correction d'une question
/// (section 4.6 a, guide éditorial § 2), variables comprises.
const int encouragementMaxLengthUnderQuestion = 60;

/// Longueur maximale des autres messages (bilan, palier, niveau, révision,
/// retour après une absence), variables comprises.
const int encouragementMaxLength = 140;

/// Nombre de jours d'absence qui déclenche l'encouragement de reprise
/// (`ABSENCE_JOURS`, ENC-01).
const int absenceDaysForReturn = 7;

// ---------------------------------------------------------------------------
// Application et serveur
// ---------------------------------------------------------------------------

/// Taille maximale de `corpus.sqlite`, en octets (`CORPUS_TAILLE_MAX`,
/// CORP-09).
const int corpusMaxBytes = 25 * 1024 * 1024;

/// Taille maximale de l'application installée, en octets (`APP_TAILLE_MAX`,
/// CLI-07).
const int appMaxBytes = 50 * 1024 * 1024;

/// Durée de conservation des sauvegardes du serveur, en jours
/// (`BACKUP_RETENTION_JOURS`, SRV-04, J5).
const int backupRetentionDays = 30;
