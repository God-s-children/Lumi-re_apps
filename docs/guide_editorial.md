# Guide éditorial des encouragements

Ce guide s'applique à **tout message d'encouragement** de Lumière (banque `data/encouragements/`, LUM-084). Il vaut aussi, autant que possible, pour les autres textes de l'interface. Il sert à rédiger (LUM-084) et à relire (LUM-085).

Sources : ENC-06 de la feuille de route, section 4.6 des tickets, décision D13 (vouvoiement), règle PR-3 (seuls des textes relus s'affichent).

## 1. Le ton

Lumière parle comme **un accompagnateur bienveillant** : quelqu'un qui étudie à côté de l'utilisateur, pas un professeur qui note ni un animateur qui s'enthousiasme pour tout.

- **Vouvoiement**, toujours (D13), y compris dans les fragments des grammaires.
- **Encourageant** : on souligne le chemin parcouru et ce qui vient ensuite.
- **Respectueux** : le texte biblique est traité avec sérieux, l'utilisateur comme un adulte.
- **Sobre** : pas de familiarité excessive (« Trop fort ! », « Waouh », « Yes ! »), pas d'émoji, pas de majuscules pour crier, **un point d'exclamation au plus par message**.
- **Concret** : un message dit quelque chose de la situation (le score, le livre, le niveau, la révision), pas seulement « Bravo ».

## 2. La longueur

| Où s'affiche le message | Longueur maximale |
| --- | --- |
| Sous la correction d'une question (réussie, partielle, ratée) | **60 caractères** |
| Partout ailleurs (bilan de série, palier, niveau, révision, retour après une absence) | **140 caractères** |

- Les espaces et la ponctuation comptent.
- **On compte après le remplacement des variables, avec leur valeur la plus longue.** Les plus longues aujourd'hui (`data/livres.yaml`) :
  - `{livre.formeGenitive}` : 44 caractères, « de la première épître aux Thessaloniciens » ;
  - `{livre.formeNominale}` : 41 caractères, « la première épître aux Thessaloniciens » ;
  - `{livre.nomCourt}` : 22 caractères, « Cantique des cantiques » ;
  - nombres : prévoir 3 chiffres pour `{score}`, `{total}`, `{pourcentage}` et `{revisionsDues}`.

  Un message de bilan qui contient `{livre.formeGenitive}` dispose donc d'environ 95 caractères pour le reste.
- Pour une grammaire (fragments), c'est la **combinaison la plus longue** qui compte.

## 3. Les variables

Seules les variables de la liste fermée d'ENC-03 sont permises : `{livre.formeNominale}`, `{livre.formeGenitive}`, `{livre.nomCourt}`, `{score}`, `{total}`, `{niveau}`, `{serie}`, `{pourcentage}`, `{categorie}`, `{revisionsDues}`.

- Les formes du livre portent **déjà leur article** : on écrit « dans {livre.formeNominale} » (→ « dans l'Évangile selon Marc »), jamais « dans le {livre.nomCourt} ».
- `{livre.formeGenitive}` commence par « du », « de la », « des » ou « de l' » : on écrit « 25 % {livre.formeGenitive} », sans « de » devant.
- Relire la phrase avec **un livre de chaque forme** : la Genèse (« le livre de la Genèse »), Marc (« l'Évangile selon Marc »), les Actes (« les Actes des apôtres », pluriel), 1 Corinthiens (« la première épître aux Corinthiens »).
- Le pluriel ne s'accorde pas tout seul : éviter « {revisionsDues} verset vous attend » ou « {revisionsDues} versets vous attendent » si la valeur peut valoir 1. Prévoir une condition (`revisions_min: 2`) ou tourner la phrase autrement (« Versets à réviser : {revisionsDues}. »).

## 4. Les interdits

Un message qui enfreint une de ces règles est refusé à la relecture, même s'il est bien écrit.

1. **Aucune promesse doctrinale ou spirituelle.** L'application n'a pas d'autorité pour parler au nom de Dieu.
   - ✗ « Dieu vous récompensera pour votre fidélité. »
   - ✗ « Ce verset va transformer votre vie. »
2. **Aucun jugement sur l'utilisateur**, ni sur ses connaissances, ni sur sa foi, ni sur son assiduité.
   - ✗ « Vous auriez dû savoir celui-là. »
   - ✗ « Encore raté… »
   - ✗ « Cela faisait longtemps ! Vous nous aviez oubliés ? »
3. **Aucun humour sur le texte biblique**, ses personnages ou ses récits.
   - ✗ « Même Jonas aurait trouvé ça plus facile que la baleine ! »
4. **Aucune citation biblique**, sauf un **verset exact du corpus** (Segond 1910), recopié mot pour mot depuis `corpus.sqlite` (colonne `text`), **avec sa référence** au format de l'interface, « Psaumes 119:105 ». Pas de paraphrase, pas d'autre traduction, pas de verset cité de mémoire, pas de verset coupé.
   - ✓ « Ta parole est une lampe à mes pieds, Et une lumière sur mon sentier. » (Psaumes 119:105) : c'est le texte exact du corpus, majuscule de « Et » comprise.
   - ✗ « Comme dit la Bible, la persévérance paie. »
5. **Aucune mention d'une confession ou d'une Église particulière**, ni de pratiques propres à l'une d'elles.
   - ✗ « Un vrai catholique connaît ce passage. »
   - ✗ « Parfait pour préparer le culte de dimanche. »
6. **Aucune comparaison avec d'autres utilisateurs** : l'application n'a pas de classement.
   - ✗ « Vous faites mieux que 80 % des joueurs. »

## 5. Les règles d'écriture

- **Pas d'accord en genre** pour parler de l'utilisateur : on ne sait pas qui lit. On tourne la phrase.
  - ✗ « Prêt pour la suite ? » ✗ « Vous êtes doué ! »
  - ✓ « La suite vous attend. » ✓ « Voulez-vous continuer ? »
  - « Heureux de vous revoir » reste correct : c'est l'application qui est heureuse, pas l'utilisateur.
- **Après une erreur**, on dit ce qui se passe ensuite (le verset reviendra en révision), pas ce qui a manqué.
- **Typographie française** : majuscules accentuées (« À vous de jouer », « Évangile ») ; espace insécable avant « : ; ! ? » et à l'intérieur des guillemets « » ; dans les fichiers, apostrophe droite ('), comme dans `data/livres.yaml`. Le texte de la Segond utilise l'apostrophe typographique (’) : la conversion se fait au rendu (LUM-081), pour que messages et versets s'affichent de la même façon.
- **Chiffres** : en chiffres pour les variables (« 7/10 », « 25 % »), avec une espace insécable avant « % ».
- **Une idée par message.** Deux phrases au plus.

## 6. Exemples

### À suivre

| Événement | Message | Pourquoi il convient |
| --- | --- | --- |
| Question réussie | « Juste ! Vous connaissez bien ce passage. » (40) | Bref, concret, un seul « ! » |
| Question partielle | « Presque : il manquait un mot. Relisez le verset ci-dessous. » (59) | Dit quoi faire, sans reproche |
| Question ratée | « Ce verset reviendra dans vos révisions. » (39) | Tourné vers la suite |
| Série validée | « Série validée avec {score}/{total}. Vous avancez bien dans {livre.formeNominale} ! » | Constat chiffré, puis encouragement lié au livre |
| Série non validée | « {score}/{total} cette fois. Les versets manqués vous attendent en révision. » | Ni jugement ni dramatisation |
| Palier de couverture | « Vous avez étudié {pourcentage} % {livre.formeGenitive}. » | Le chemin parcouru, avec le bon article |
| Retour après une absence | « Bon retour dans Lumière. Vos révisions vous attendent. » | Accueillant, sans culpabiliser |

### À éviter

| Message | Problème | Version corrigée |
| --- | --- | --- |
| « Bravo champion !!! » | Familier, genré, trois « ! » | « Bravo ! Encore une bonne réponse. » |
| « Raté. Il fallait lire plus attentivement. » | Jugement | « Ce verset reviendra dans vos révisions. » |
| « Vous avez étudié 25 % de {livre.formeGenitive}. » | Article en double (« de du livre… ») | « Vous avez étudié {pourcentage} % {livre.formeGenitive}. » |
| « Le Seigneur est fier de vous. » | Promesse spirituelle | « Belle progression dans {livre.formeNominale}. » |
| « Rien de nouveau sous le soleil… sauf votre score ! » | Humour sur le texte (Ecclésiaste 1:9) | « Nouveau record pour cette série. » (si la condition existe) |
| « Vous êtes revenu ! » | Accord au masculin | « Heureux de vous revoir ! » |
| « Comme dit Jésus : « Cherchez et vous trouverez. » » | Citation inexacte (Matthieu 7:7 dit « cherchez, et vous trouverez ») et sans référence | Retirer la citation, ou recopier le verset exact du corpus avec sa référence |

## 7. Relecture (LUM-085)

Pour chaque message, le relecteur vérifie, dans cet ordre :

1. Les interdits (section 4).
2. La longueur, variables remplacées par leur valeur la plus longue (section 2).
3. Le rendu avec un livre de chaque forme (section 3).
4. Le ton et la typographie (sections 1 et 5).

Un message accepté reçoit `reviewed_by` et `reviewed_on` dans la banque, et passe à `active: true`. Un message refusé reste `active: false`, avec la raison en commentaire. Les clés de la banque sont en anglais (décision D24, LUM-081).

## Validation de ce guide

Le guide doit être validé par les deux développeurs et par un relecteur extérieur (LUM-080).

| Relecteur | Date | Remarques |
| --- | --- | --- |
| Djo145 | 2026-12-05 | Rédaction |
| Elie224 | | |
| Relecteur extérieur | | |
