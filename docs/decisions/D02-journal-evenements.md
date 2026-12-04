# D2 · Progression dérivée d'un journal d'événements en ajout seul

- **Statut** : Acceptée (4 décembre 2026)
- **Tickets concernés** : LUM-070, LUM-071, LUM-145
- **Source** : feuille de route, section 2

## Contexte
La progression doit pouvoir être synchronisée plus tard entre appareils (J5) sans conflit, et ne jamais être perdue.

## Décision
L'état utilisateur est dérivé d'un **journal d'événements en ajout seul** (`AnswerEvent`, `SeriesEvent`). Les tables d'état ne sont que des projections recalculables.

## Options écartées
Tables d'état modifiées directement

## Conséquences si on revient dessus
Il faudrait écrire une politique de conflit pour chaque table à J5.
