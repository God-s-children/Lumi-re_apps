# Paramètres réglables

Toutes les valeurs réglables de Lumière sont regroupées dans `packages/domain/lib/config/parametres.dart`, avec leur nom de la feuille de route (section 15). Elles seront calibrées après J1. Ce fichier est complété au fil des tickets ; LUM-040 y ajoute les paramètres du générateur, du validateur et de la progression.

| Paramètre | Nom dans le code | Valeur | Exigence | Ticket | Rôle |
| --- | --- | --- | --- | --- | --- |
| `ELIG_MIN_MOTS` | `eligMinMots` | 4 | ANN-A1 | LUM-023 | Un verset qui a moins de mots porteurs de sens (ni mots vides, ni négations) n'est pas éligible. |
| `ELIG_MAX_NOMS_PROPRES` | `eligMaxNomsPropres` | 0,5 | ANN-A1 | LUM-023 | Un verset dont plus de la moitié des mots porteurs sont des noms propres n'est pas éligible (listes, généalogies). |
| `DIFF_POIDS_NOTORIETE` | `diffPoidsNotoriete` | 0,6 | ANN-A5 | LUM-026 | Poids de (1 − notoriété) dans la difficulté : un verset connu est plus facile. |
| `DIFF_POIDS_LONGUEUR` | `diffPoidsLongueur` | 0,25 | ANN-A5 | LUM-026 | Poids de la longueur (centile du nombre de mots porteurs dans le livre). |
| `DIFF_POIDS_NOMS` | `diffPoidsNoms` | 0,15 | ANN-A5 | LUM-026 | Poids de la densité de noms propres. Les trois poids doivent faire 1 : la difficulté reste entre 0 et 1 (vérifié à l'exécution et par `difficulte_test.dart`). |
| `VERSETS_MIN_PAR_NIVEAU` | `versetsMinParNiveau` | 30 | ANN-ALLOC-1 | LUM-027 | Un livre a `clamp(floor(N_éligibles / 30), 1, 10)` niveaux : Genèse et Marc 10, Ruth 2, Abdias, Philémon, Jude, 2 Jean et 3 Jean 1. |
| `GRILLE_LIVRE_UNIQUE` | `grilleLivreUnique` | 3 | ANN-ALLOC-4 | LUM-027 | Ligne de la grille (section 9) utilisée par un livre à un seul niveau. |
