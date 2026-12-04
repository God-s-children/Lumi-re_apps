# Paramètres réglables

Toutes les valeurs réglables de Lumière sont regroupées dans `packages/domain/lib/config/parametres.dart`, avec leur nom de la feuille de route (section 15). Elles seront calibrées après J1. Ce fichier est complété au fil des tickets ; LUM-040 y ajoute les paramètres du générateur, du validateur et de la progression.

| Paramètre | Nom dans le code | Valeur | Exigence | Ticket | Rôle |
| --- | --- | --- | --- | --- | --- |
| `ELIG_MIN_MOTS` | `eligMinMots` | 4 | ANN-A1 | LUM-023 | Un verset qui a moins de mots porteurs de sens (ni mots vides, ni négations) n'est pas éligible. |
| `ELIG_MAX_NOMS_PROPRES` | `eligMaxNomsPropres` | 0,5 | ANN-A1 | LUM-023 | Un verset dont plus de la moitié des mots porteurs sont des noms propres n'est pas éligible (listes, généalogies). |
