# Paramètres réglables

Toutes les valeurs réglables de Lumière sont regroupées dans `packages/domain/lib/config/parametres.dart`, avec leur nom de la feuille de route (section 15). Elles seront calibrées après J1. LUM-040 y a ajouté tous les autres paramètres de la section 15, avec un nom anglais (décision D24).

| Paramètre | Nom dans le code | Valeur | Exigence | Ticket | Rôle |
| --- | --- | --- | --- | --- | --- |
| `ELIG_MIN_MOTS` | `eligMinMots` | 4 | ANN-A1 | LUM-023 | Un verset qui a moins de mots porteurs de sens (ni mots vides, ni négations) n'est pas éligible. |
| `ELIG_MAX_NOMS_PROPRES` | `eligMaxNomsPropres` | 0,5 | ANN-A1 | LUM-023 | Un verset dont plus de la moitié des mots porteurs sont des noms propres n'est pas éligible (listes, généalogies). |
| `DIFF_POIDS_NOTORIETE` | `diffPoidsNotoriete` | 0,6 | ANN-A5 | LUM-026 | Poids de (1 − notoriété) dans la difficulté : un verset connu est plus facile. |
| `DIFF_POIDS_LONGUEUR` | `diffPoidsLongueur` | 0,25 | ANN-A5 | LUM-026 | Poids de la longueur (centile du nombre de mots porteurs dans le livre). |
| `DIFF_POIDS_NOMS` | `diffPoidsNoms` | 0,15 | ANN-A5 | LUM-026 | Poids de la densité de noms propres. Les trois poids doivent faire 1 : la difficulté reste entre 0 et 1 (vérifié à l'exécution et par `difficulte_test.dart`). |
| `VERSETS_MIN_PAR_NIVEAU` | `versetsMinParNiveau` | 30 | ANN-ALLOC-1 | LUM-027 | Un livre a `clamp(floor(N_éligibles / 30), 1, 10)` niveaux : Genèse et Marc 10, Ruth 2, Abdias, Philémon, Jude, 2 Jean et 3 Jean 1. |
| `GRILLE_LIVRE_UNIQUE` | `grilleLivreUnique` | 3 | ANN-ALLOC-4 | LUM-027 | Ligne de la grille (section 9) utilisée par un livre à un seul niveau. |
| `ANN_ECHANTILLON` | `annotationSampleSize` | 50 | ANN-A6 | LUM-028 | Nombre de versets relus par livre. |
| `ANN_ERREUR_MAX` | `annotationMaxErrorRate` | 5 % | ANN-A6 | LUM-028 | Taux d'erreur maximal toléré dans l'échantillon relu. |
| `SERIE_MIN` | `seriesMinLength` | 10 | GEN-04 | LUM-050 | En dessous, aucune série de découverte n'est possible : le niveau est épuisé. |
| `SERIE_MAX` | `seriesMaxLength` | 20 | GEN-04 | LUM-050 | Longueur maximale d'une série. |
| `SERIE_MIN_COURT` | `seriesMinLengthSingleLevel` | 5 | GEN-04 | LUM-050 | Minimum pour un livre à un seul niveau. |
| `CONTEXTE_MIN_SENSIBLE` | `sensitiveMinContext` | 2 | GEN-07 | LUM-050 | Versets de contexte toujours affichés autour d'un verset sensible hors contexte. |
| `GEN_GOLDEN_N` | `generatorGoldenCount` | 100 | GEN-11 | LUM-052 | Questions de référence par patron et par livre pilote. |
| — | `typoToleranceBySeverity` | souple 0/1/2, normal 0/1/1, strict 0/0/1 | VAL-03 | LUM-061 | Fautes tolérées par mot selon la sévérité et la longueur du mot attendu (≤ 4 lettres, 5 à 8, ≥ 9). |
| — | `shortWordMaxLength`, `mediumWordMaxLength` | 4, 8 | VAL-03 | LUM-061 | Bornes des longueurs de mots de la table des seuils. |
| — | `properNameMaxTypos` | 1 | VAL-04 | LUM-062 | Fautes tolérées au plus sur un nom propre, à toutes les sévérités. |
| `VAL_CORPUS_MIN` | `validatorTestCorpusMin` | 300 | VAL-08 | LUM-064 | Cas annotés du corpus de test du validateur. |
| `VAL_FAUX_REFUS_MAX` | `validatorMaxFalseRejectionRate` | 5 % | VAL-08 | LUM-064 | Taux maximal de refus à tort. |
| `SEUIL_VALIDATION` | `seriesPassThreshold(ligne)` | 60 / 70 / 75 % | PROG-06 | LUM-072 | Part de bonnes réponses pour valider une série (lignes 1–3, 4–6, 7–10, Q7). |
| `NIVEAU_SERIES_VALIDEES` | `passedSeriesToUnlockNextLevel` | 2 | PROG-05 | LUM-072 | Séries validées qui ouvrent le niveau suivant. |
| `LEITNER_INTERVALLES` | `leitnerIntervalsDays` | 1, 3, 7, 14, 30 jours | PROG-09 | LUM-073 | Intervalles des boîtes 1 à 5. |
| `REVISION_MIN` | `reviewMinDueItems` | 5 | PROG-09 | LUM-073 | Items dus à partir desquels on propose une révision. |
| `REVISION_LONGUEUR` | `reviewSeriesLength` | 10 | GEN-09 | LUM-051 | Longueur maximale d'une série de révision. |
| — | `coverageMilestones` | 10, 25, 50, 75, 100 % | PROG-04 | LUM-071 | Paliers de couverture qui déclenchent un encouragement. |
| `ENC_NON_REPETITION` | `encouragementNoRepeatWindow` | 5 | ENC-05 | LUM-083 | Derniers messages écartés pour un même événement. |
| `ENC_MIN_PAR_EVENEMENT` | `encouragementMinPerTrigger` | 15 | ENC-07 | LUM-084 | Messages minimum par événement fréquent. |
| `ABSENCE_JOURS` | `absenceDaysForReturn` | 7 | ENC-01 | LUM-083 | Jours d'absence qui déclenchent l'encouragement de reprise. |
| `CORPUS_TAILLE_MAX` | `corpusMaxBytes` | 25 Mo | CORP-09 | LUM-016 | Taille maximale de `corpus.sqlite`. |
| `APP_TAILLE_MAX` | `appMaxBytes` | 50 Mo | CLI-07 | LUM-105 | Taille maximale de l'application installée. |
| `BACKUP_RETENTION_JOURS` | `backupRetentionDays` | 30 | SRV-04 | J5 | Conservation des sauvegardes du serveur. |
