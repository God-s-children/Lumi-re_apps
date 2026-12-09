# D23 · Protection de `main` par convention, sans blocage automatique

- **Statut** : Acceptée (4 décembre 2026)
- **Tickets concernés** : LUM-004, et toutes les pull requests du projet
- **Source** : test de la pull request #129 (4 décembre 2026)

## Contexte
LUM-004 demandait de protéger `main` (pull request obligatoire, intégration continue verte, une approbation). La règle « Protection main » a été créée dans *Settings → Rules → Rulesets*, mais GitHub ne l'applique pas : le dépôt est **privé** et l'organisation God-s-children est au **plan gratuit**. Le test l'a confirmé : la pull request #129, avec une faute de formatage, a bien eu une intégration continue en échec, mais restait fusionnable.

## Décision
Le dépôt reste **privé** et l'organisation reste au **plan gratuit**. La protection de `main` est une **règle d'équipe** que chacun s'engage à respecter :

1. On ne pousse **jamais** directement sur `main` : tout passe par une pull request.
2. On ne fusionne une pull request **que si** l'intégration continue « Formatage, analyse et tests » est **verte**.
3. On ne fusionne **que si l'autre développeur a approuvé** la pull request. On ne fusionne jamais sa propre pull request sans cette approbation.
4. On ne fait **jamais** de push forcé sur `main`, et on ne supprime pas `main`.

La règle « Protection main » reste configurée dans GitHub (statut *Disabled*). Elle sera activée telle quelle si la situation change (voir plus bas).

## Options écartées
- **Rendre le dépôt public** : gratuit et la règle s'applique, mais le code, les tickets et les documents deviendraient visibles de tous. Refusé.
- **Passer l'organisation à GitHub Team** (environ 4 $ par utilisateur et par mois) : pas de budget.

## Conséquences
- Rien n'empêche techniquement une fusion fautive : la discipline de chacun la remplace. Les pull requests #126 à #128 ont été fusionnées sans relecture ; elles sont relues après coup par Djo145.
- L'intégration continue tourne toujours sur chaque pull request et signale les erreurs.
- Le critère de LUM-004 « La protection de `main` est active » est remplacé par « La règle d'équipe D23 est écrite et acceptée par les deux développeurs ».
- Si l'organisation passe à GitHub Team ou si le dépôt devient public : passer la règle « Protection main » à *Active*, refaire le test de #129, et marquer cette fiche « Remplacée ».
