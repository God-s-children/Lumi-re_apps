# Format des fichiers d'annotation (palier B)

Ce document fixe le format des annotations manuelles du palier B (LUM-030, exigence ANN-B6). Les relecteurs (LUM-033 à LUM-039) et les pré-annotateurs (LUM-031, LUM-032) écrivent ces fichiers ; `corpus_tools build` (LUM-016) les lit.

Un exemple complet sur **Marc 1:1-11** se trouve dans [`exemple/Mark/`](exemple/Mark/). Il est vérifié par les tests à chaque modification.

## Organisation

```
data/annotations/
└─ Mark/                 un dossier par livre, nommé par son code OSIS
   ├─ livre.yaml         état de l'annotation du livre (obligatoire)
   ├─ entites.yaml       personnes, lieux, peuples et autres entités
   ├─ mentions.yaml      où chaque entité est citée
   ├─ locuteurs.yaml     qui parle, et où
   ├─ evenements.yaml    événements du récit, ordonnés par séquence
   ├─ pericopes.yaml     découpage du livre en épisodes
   ├─ sensibles.yaml     versets trompeurs hors contexte
   └─ hors_episode.yaml  versets qui conviennent à deux épisodes
```

Chaque fichier, sauf `livre.yaml`, est une **liste** d'entrées YAML. Un fichier absent vaut une liste vide. Les versets sont désignés par leur identifiant OSIS (`Mark.1.4`, LUM-012).

## `livre.yaml`

| Champ | Valeurs | Rôle |
| --- | --- | --- |
| `livre` | code OSIS | doit être égal au nom du dossier |
| `statut` | `en_cours` ou `termine` | un livre `termine` ne doit plus contenir de proposition non relue, et ses péricopes doivent couvrir tout le livre. Les deux relectures sont consignées |
| `relecture_mentions`, `relecture_locuteurs`, `relecture_evenements`, `relecture_pericopes` | `premiere` (ou `redacteur`) et `seconde` | qui a relu ; deux personnes différentes avant `termine` |
| `dans_le_corpus` | `true` (par défaut) ou `false` | `false` retient le livre : ses annotations n'entrent pas dans `corpus.sqlite`, donc aucune question « qui », « vrai ou faux », épisode ou ordre n'est posée dessus |

## `entites.yaml`

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `id` | oui | `PERS:`, `LIEU:`, `PEUPLE:` ou `AUTRE:` suivi de minuscules sans accent, chiffres et tirets : `PERS:jean-baptiste`. Unique. **Ne change jamais.** |
| `type` | oui | `personne`, `lieu`, `peuple` ou `autre`, cohérent avec le préfixe |
| `nom_affiche` | oui | nom montré au joueur (« Jean-Baptiste ») |
| `formes` | non | formes du lexique qui peuvent désigner l'entité (`[Jean, Jean-Baptiste]`). Le pré-annotateur (LUM-031) s'en sert pour trouver les candidates ; si elles sont données, chaque mention de l'entité doit utiliser l'une d'elles |
| `homonymes` | non | autres entités qui portent le même nom (`[PERS:jean-apotre]`), définies dans le même fichier |
| `description` | oui | une phrase pour lever l'ambiguïté |

## `mentions.yaml`

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `verset` | oui | identifiant du verset |
| `forme` | oui | texte exact du nom dans le verset (`Jean`), cherché comme mot entier |
| `occurrence` | oui | rang de cette forme dans le verset : 1 pour la première, 2 pour la deuxième… |
| `entite` | oui | identifiant défini dans `entites.yaml` |
| `statut` | oui | `propose` (écrit par le pré-annotateur), `valide` (accepté tel quel), `corrige` (modifié par le relecteur) |
| `confiance` | non | de 0 à 1, rempli par le pré-annotateur (LUM-031) |

## `locuteurs.yaml`

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `verset` | oui | identifiant du verset |
| `debut`, `fin` | oui | positions de la parole dans le texte du verset, en caractères à partir de 0, `debut` inclus, `fin` exclue ; `0 ≤ debut < fin ≤ longueur` |
| `entite` | oui | qui parle |
| `statut` | oui | comme pour les mentions |
| `exclu_qui` | non | `true` pour un locuteur incertain ou collectif (« la foule », citation indirecte) : la parole ne servira pas au patron QUI. `false` par défaut |

Une parole qui s'étend sur plusieurs versets a une entrée par verset (Marc 1:7 et 1:8 dans l'exemple).

## `evenements.yaml`

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `id` | oui | `EVT:` suivi de minuscules et tirets, unique |
| `libelle` | oui | libellé court et relu (« Jésus est baptisé par Jean ») |
| `sequence` | oui | récit auquel l'événement appartient ; on ne compare que des événements d'une même séquence |
| `rang` | oui | ordre chronologique dans la séquence : **unique et continu** (1, 2, 3…) |
| `verset_cle` | oui | verset principal, qui doit figurer dans `versets` |
| `versets` | oui | liste non vide des versets qui racontent l'événement |

## `pericopes.yaml`

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `id` | oui | `PER:` suivi de minuscules et tirets, unique |
| `titre` | oui | titre de l'épisode |
| `debut`, `fin` | oui | premier et dernier verset (inclus) |

Les péricopes ne se chevauchent jamais. Dans un livre `termine`, elles se suivent **sans trou** et couvrent **tout le livre**, du premier au dernier verset.

## `sensibles.yaml`

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `verset` | oui | identifiant du verset, une seule fois |
| `raison` | oui | pourquoi le verset trompe hors contexte (parole d'adversaire, discours des amis de Job…). Ces versets sont exclus du patron vrai/faux (ANN-B5). |

## `hors_episode.yaml`

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `verset` | oui | identifiant du verset, une seule fois |
| `raison` | oui | l'autre épisode dont le titre convient aussi |

Ces versets ne servent jamais à « De quel épisode ? » ; ils gardent les autres types de question. Essayer d'abord un titre plus précis : la liste est pour les cas qu'aucun titre ne règle (lois répétées, listes d'objets). Le générateur écarte déjà seul un verset répété mot pour mot dans le livre.

## Pré-annotation (LUM-031)

```
cd packages/corpus_tools
fvm dart run corpus_tools preannoter Mark
```

Pour chaque forme du lexique trouvée dans le texte, le pré-annotateur propose une entité parmi celles qui ont cette forme dans leurs `formes`. Quand il y en a plusieurs, les règles de `data/regles/regles_preannotation.yaml` départagent (leur format est décrit en tête du fichier). Il écrit `mentions.yaml` (statut `propose`, avec la `confiance`) et `build/a_verifier_<livre>.csv` pour les mentions sous 0,9. Les mentions déjà passées à `valide` ou `corrige` par un relecteur sont gardées telles quelles. Une forme du lexique sans entité fait échouer la commande : il faut compléter `entites.yaml`.

## Contrôle

```
cd packages/corpus_tools
fvm dart run corpus_tools annotations check                            # data/annotations
fvm dart run corpus_tools annotations check docs/annotation/exemple    # l'exemple
fvm dart run corpus_tools annotations check --livre Mark --termine     # ce qui manque pour terminer Marc
```

La commande vérifie :

1. que chaque verset cité existe dans le livre ;
2. que chaque entité citée est définie dans `entites.yaml`, et que les identifiants, types et homonymes sont cohérents ;
3. que chaque `forme` est présente dans le texte du verset, au moins `occurrence` fois ;
4. que les rangs d'événements sont uniques et continus dans chaque séquence ;
5. que les péricopes ne se chevauchent pas et, pour un livre `termine`, couvrent tout le livre sans trou ;
6. qu'il ne reste aucune mention ni aucun locuteur au statut `propose` dans un livre `termine` ;
7. que les quatre relectures d'un livre `termine` portent deux noms différents.

`--termine` applique les règles d'un livre terminé sans changer `livre.yaml`. Un livre ou un dossier introuvable fait échouer la commande.

Chaque erreur indique le fichier, le rang de l'entrée et la règle violée, par exemple :

```
Mark/mentions.yaml, entrée 3 : la forme « Jourdain » est absente du texte de Mark.1.2
```

Elle tourne dans l'intégration continue : une pull request qui casse une annotation ne peut pas passer au vert.
