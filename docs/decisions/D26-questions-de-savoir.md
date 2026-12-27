# D26 · Des questions qui demandent de connaître le texte

- **Statut** : Acceptée (proposée par Elie224 le 24 décembre 2026, validée par Djo145 le 25 décembre 2026 dans la PR #276)
- **Tickets concernés** : LUM-229 (#229), et en conséquence LUM-024, LUM-043, LUM-044, LUM-050, LUM-052, LUM-065
- **Source** : #229 ; complète D24, respecte D15 (aucune IA)

## Contexte
La première partie de LUM-229 (#275) retire les réponses visibles à l'écran, les mots banals et les mauvais choix mal accordés. Mais un verbe se devine encore par la grammaire (« Achaz, son fils, ____ à sa place »). De plus, 64 livres sur 66 ne sont pas annotés à la main (palier B) : ils n'ont que des trous et « Quel chapitre ? ».

## Décision

### 1. Un trou porte seulement sur un nom ou un nombre
- **Admis** : noms de personnes, de lieux et de peuples ; nombres ; noms communs présents dans 500 versets de la Bible au plus.
- **Refusés** : verbes, mots courants, et les titres « Éternel », « Dieu » et « Seigneur » (« L'____ parla à Moïse » se devine toujours).
- **Repérer un nom commun** : le mot suit assez souvent un déterminant sûr (« un », « des », « mon », « cette »…) et rarement un pronom (« il », « se »…). « Le », « la », « les » et « l' » ne comptent qu'après une préposition, car ils précèdent aussi des verbes. C'est un comptage sur le corpus, complété par une liste relue à la main.
- Les mauvais choix sont du même type que la réponse : personne, lieu, peuple, nombre ou nom commun.

### 2. Nouveau patron : la suite du verset (`verseEnding`)
- On affiche le début d'un verset, coupé à une ponctuation : au moins 4 mots de chaque côté, 20 au plus pour la fin.
- Le joueur choisit la vraie fin parmi des fins d'autres versets du même livre, de longueur proche et de même casse initiale.

### 3. Nouveau patron : le verset suivant (`nextVerse`)
- On affiche un verset. Le joueur choisit celui qui vient juste après dans le chapitre, parmi de vrais versets du même livre.
- Choix de 200 caractères au plus. Jamais le verset affiché, ni un verset dont le texte existe en double.

### 4. « Qui a dit »
- Pas de question si le nom de celui qui parle est visible, dans le verset ou le contexte.
- Une seule réponse « Jésus » au plus par série (il est la réponse de 291 des 319 citations).

### 5. Répartition des patrons (en %)

| Ligne | Trou | `verseEnding` | `nextVerse` | `chapter` | Autres |
| --- | --- | --- | --- | --- | --- |
| 1 | 30 | 30 | – | 20 | `who` 20 |
| 2 | 35 | 30 | – | 20 | `who` 15 |
| 3 | 20 | 25 | – | 25 | `episode` 30 |
| 4 | 20 | 15 | 20 | 20 | `order` 25 |
| 5 | 20 | – | 25 | – | `trueFalse` 30, `who` 25 |
| 6 | 25 | – | 25 | – | `trueFalse` 25, `who` 25 |
| 7 | – | – | 30 | 20 | `trueFalse` 30, `episode` 20 |
| 8 | 35 | – | 25 | – | `order` 20, `who` 20 |
| 9 | 30 | – | 25 | 20 | `trueFalse` 25 |
| 10 | tous les patrons à parts égales | | | | |

La règle d'au moins deux questions à trou par série reste. Ces pourcentages sont une proposition, à ajuster après essai.

## Précisions à l'écriture du code (première partie)
- Les noms communs sont dans `data/lexiques/noms_communs.txt`, les nombres dans `data/lexiques/nombres.txt`. Le comptage a proposé les mots ; la liste a été triée à la main, puis reste à relire.
- Un mot qui est aussi un verbe ou un adjectif (« porte », « juste ») est marqué « * » : il ne compte que juste après un déterminant.
- « Un », « deux » et « premier » ne sont pas admis : trop courants. Des noms trop faciles ou figés (« an », « gens », « place », « coudée »…) ont aussi été retirés.
- La règle s'applique à la construction du corpus. Il faut donc une nouvelle version du corpus pour qu'elle arrive dans l'application.
- Environ 3 % des versets éligibles n'ont aucun mot à cacher : ils servent aux autres questions.

## Mesures
Sur les 28 748 versets éligibles du corpus 0.2.1 :

| | Versets utilisables |
| --- | --- |
| Au moins 1, 2 ou 3 mots admis (sans compter les nombres) | 96 %, 85 %, 66 % |
| Suite du verset | 93 % |
| Verset suivant | 82 % |

- Chacun des 398 niveaux garde au moins 10 versets utilisables pour les trous, pour la suite et pour le verset suivant.
- Le repérage des noms n'est pas parfait. Sur 100 noms communs tirés au hasard : aucun verbe vu, environ 9 adjectifs (« grand », « haut »…). Il écarte aussi de vrais noms, surtout rares (« secrétaires »). D'où la liste relue.
- Les deux nouveaux patrons ne sont pas codés : seule leur couverture est mesurée, pas leur difficulté.

## Options écartées
- **Un modèle d'IA pour la nature des mots** : interdit par D15.
- **Une limite à 300 versets** : seulement 57 % des versets auraient trois mots admis.
- **Garder les verbes avec de meilleurs mauvais choix** : la phrase donne quand même la réponse.

## Conséquences
- Deux valeurs de plus dans `PatternId` : `lib/model/` est relu par les deux développeurs (D24).
- Nouvelle version du générateur, questions de référence refaites (LUM-052), tests de compatibilité (LUM-065).
- L'écran de question doit bien afficher des choix longs, d'abord sur un petit téléphone.
- Une application plus ancienne recevra par synchronisation des réponses aux nouveaux patrons : vérifier qu'elle les supporte sans rien perdre.
- La section 4.2 des documents (grille) sera mise à jour avec le code, une fois D26 acceptée.
