# LUM-094 : revue de 50 questions sur Marc

50 questions tirées du vrai générateur le 12 décembre 2026, sur les 10 niveaux et les 7 patrons. Elles viennent du corpus 0.1.2 construit en local, avec les locuteurs et les péricopes de la première relecture (LUM-034, LUM-036) : ce corpus n'est pas encore embarqué dans l'application.

**À faire** : lire chaque question avec une Bible Segond 1910 ouverte, et cocher « juste » ou « à corriger ». Une question est juste si l'énoncé est clair, si la réponse attendue est la bonne, et si aucune autre réponse proposée n'est défendable.

## Remarques de la première lecture

Rien de faux dans les versets ni dans les réponses attendues. Six points à décider, tous dans le générateur ou les données d'Elie224 :

1. **« C'est Dieu qui parle » jugé faux quand Jésus parle** (question 45). L'entité « Dieu » désigne Dieu le Père, mais le joueur lit « Dieu ». Dire « faux » d'une parole de Jésus peut être compris comme « Jésus n'est pas Dieu ». Même risque quand « Jésus » et « Dieu » sont proposés ensemble (question 42). Proposition : ne jamais opposer Jésus, Dieu et le Saint-Esprit dans une même question.
2. **« Qui est désigné ici ? » sans dire quel mot** (questions 35 et 41). Le verset 16:19 nomme « le Seigneur » et « Dieu » ; le verset 11:15 nomme Jésus et Jérusalem. La question ne dit pas de quel mot elle parle.
3. **« Qui » pour un lieu** (question 41 : la réponse est Jérusalem). Il faudrait « Quel lieu ».
4. **Accord** : « c'est Bethsaïda qui est désigné », « c'est Jérusalem qui est désigné » (questions 46 et 50).
5. **« Géraséniens » dans un libellé d'événement** (question 33), alors que la Segond 1910 dit « Gadaréniens » (Marc 5:1). Libellé à corriger dans `evenements.yaml` (LUM-035).
6. **Mots à trouver peu parlants** : « Quel » (question 15), « loin » (question 10).

### Suite donnée (14 décembre 2026, générateur 3, branche `lum-047-049-qui-vf-precis`)

Les questions ci-dessous ont été tirées avec le générateur 2 : leurs énoncés QUI et vrai/faux ne sont plus ceux que l'application pose.

- **1** corrigé : Jésus, Dieu et le Saint-Esprit ne sont plus jamais opposés (ni distracteur, ni personne de l'affirmation fausse). Israël et les Juifs non plus : « faux » à « "Juifs" désigne Israël » se discuterait.
- **2** corrigé : l'énoncé cite le mot (« Qui est désigné par « Seigneur » dans ce verset ? ») ou la parole (« Vrai ou faux : c'est Jésus qui dit « Ne crains pas, crois seulement. » »). Une affirmation porte ainsi sur une seule parole ou un seul mot, même quand la personne fausse parle aussi ailleurs dans le verset.
- **3** corrigé : « Quel lieu… » pour un lieu, « Quel peuple… » pour un peuple.
- **4** corrigé : la tournure « c'est X qui est désigné » n'existe plus.
- **5** corrigé dans `evenements.yaml` : « Gadaréniens », comme Marc 5:1 ; et « une femme syro-phénicienne », comme Marc 7:26.
- **6** reste à décider : le choix du mot à trouver dans les versets à trou.
- Vus en relisant 200 questions QUI et vrai/faux du générateur 3, et corrigés : pas de question quand le mot est le nom de la réponse à l'article près (« Galilée », « la Galilée ») ; virgule après une apposition (« c'est Jacques, fils de Zébédée, qui dit ») ; pas de second point quand la parole finit déjà sa phrase ; pas de virgule ni de point-virgule en fin de citation.

## Les 50 questions

### Question 1 — Verset à trou, choix (niveau 1)

**Complétez le verset.**

> c’est pourquoi l’\_\_\_\_\_ quittera son père et sa mère, et s’attachera à sa femme,

- A. homme  ← **réponse attendue**
- B. meurtrissant
- C. saisirent

*Marc 10:7* — c’est pourquoi l’homme quittera son père et sa mère, et s’attachera à sa femme,

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 2 — Verset à trou, choix (niveau 1)

**Complétez le verset.**

> Vous serez haïs de tous, à \_\_\_\_\_ de mon nom, mais celui qui persévérera jusqu’à la fin sera sauvé.

- A. action
- B. enseignant
- C. cause  ← **réponse attendue**

*Marc 13:13* — Vous serez haïs de tous, à cause de mon nom, mais celui qui persévérera jusqu’à la fin sera sauvé.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 3 — Verset à trou, choix (niveau 1)

**Complétez le verset.**

> Selon ce qui est écrit dans Ésaïe, le prophète: Voici, j’\_\_\_\_\_ devant toi mon messager, Qui préparera ton chemin;

- A. envoie  ← **réponse attendue**
- B. dévorent
- C. troisième

*Marc 1:2* — Selon ce qui est écrit dans Ésaïe, le prophète: Voici, j’envoie devant toi mon messager, Qui préparera ton chemin;

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 4 — Verset à trou, choix (niveau 2)

**Complétez le verset.**

> Qu’y a-t-il entre nous et toi, Jésus de \_\_\_\_\_? Tu es venu pour nous perdre. Je sais qui tu es: le Saint de Dieu.

- A. Jésus
- B. Dalmanutha
- C. Juifs
- D. Nazareth  ← **réponse attendue**

*Marc 1:24* — Qu’y a-t-il entre nous et toi, Jésus de Nazareth? Tu es venu pour nous perdre. Je sais qui tu es: le Saint de Dieu.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 5 — Verset à trou, choix (niveau 2)

**Complétez le verset.**

> ils saisiront des serpents; s’ils boivent quelque breuvage mortel, il ne leur fera point de mal; ils \_\_\_\_\_ les mains aux malades, et les malades, seront guéris.

- A. enseigné
- B. saisit
- C. imposeront  ← **réponse attendue**
- D. Garde-toi

*Marc 16:18* — ils saisiront des serpents; s’ils boivent quelque breuvage mortel, il ne leur fera point de mal; ils imposeront les mains aux malades, et les malades, seront guéris.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 6 — Verset à trou, choix (niveau 2)

**Complétez le verset.**

> Ce que Jésus ayant entendu, il leur dit: Ce ne sont pas ceux qui se portent bien qui ont besoin de médecin, mais les malades. Je ne suis pas \_\_\_\_\_ appeler des justes, mais des pécheurs.

- A. venu  ← **réponse attendue**
- B. poing
- C. épée
- D. signifie

*Marc 2:17* — Ce que Jésus ayant entendu, il leur dit: Ce ne sont pas ceux qui se portent bien qui ont besoin de médecin, mais les malades. Je ne suis pas venu appeler des justes, mais des pécheurs.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 7 — Verset à trou, choix (niveau 3)

**Complétez le verset.**

> Car plusieurs \_\_\_\_\_ sous mon nom, disant; C’est moi. Et ils séduiront beaucoup de gens.

- A. avance
- B. viendront  ← **réponse attendue**
- C. prison
- D. battus

*Marc 13:6* — Car plusieurs viendront sous mon nom, disant; C’est moi. Et ils séduiront beaucoup de gens.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 8 — Verset à trou, choix (niveau 3)

**Complétez le verset.**

> Il prêchait, disant: Il vient après moi celui qui est plus puissant que moi, et je ne suis pas digne de délier, en me baissant, la courroie de ses \_\_\_\_\_.

- A. plus
- B. devient
- C. souliers  ← **réponse attendue**
- D. sévèrement

*Marc 1:7* — Il prêchait, disant: Il vient après moi celui qui est plus puissant que moi, et je ne suis pas digne de délier, en me baissant, la courroie de ses souliers.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 9 — Verset à trou, saisie (niveau 4)

**Complétez le verset en tapant le mot manquant.**

> mais pour ce qui est d’être assis à ma droite ou à ma gauche, cela ne dépend pas de moi, et ne sera donné qu’à ceux à qui cela est \_\_\_\_\_.

- Réponse attendue : **réservé**

*Marc 10:40* — mais pour ce qui est d’être assis à ma droite ou à ma gauche, cela ne dépend pas de moi, et ne sera donné qu’à ceux à qui cela est réservé.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 10 — Verset à trou, saisie (niveau 5)

**Complétez le verset en tapant le mot manquant.**

> Elles disaient entre elles: Qui nous \_\_\_\_\_ la pierre \_\_\_\_\_ de l’entrée du sépulcre?

- Réponse attendue : **roulera ; loin**

*Marc 16:3* — Elles disaient entre elles: Qui nous roulera la pierre loin de l’entrée du sépulcre?

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 11 — Verset à trou, saisie (niveau 6)

**Complétez le verset en tapant le mot manquant.**

> Elle avait beaucoup souffert entre les mains de plusieurs médecins, elle avait dépensé tout ce qu’elle \_\_\_\_\_, et elle n’avait éprouvé aucun \_\_\_\_\_, mais était allée plutôt en empirant.

- Réponse attendue : **possédait ; soulagement**

*Marc 5:26* — Elle avait beaucoup souffert entre les mains de plusieurs médecins, elle avait dépensé tout ce qu’elle possédait, et elle n’avait éprouvé aucun soulagement, mais était allée plutôt en empirant.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 12 — Verset à trou, saisie (niveau 6)

**Complétez le verset en tapant le mot manquant.**

> Et ils se \_\_\_\_\_ de lui, le tuèrent, et le jetèrent hors de la \_\_\_\_\_.

- Réponse attendue : **saisirent ; vigne**

*Marc 12:8* — Et ils se saisirent de lui, le tuèrent, et le jetèrent hors de la vigne.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 13 — Verset à trou, saisie (niveau 8)

**Complétez le verset en tapant le mot manquant.**

> \_\_\_\_\_, étant ressuscité le matin du \_\_\_\_\_ jour de la semaine, apparut d’abord à \_\_\_\_\_ de Magdala, de laquelle il avait chassé sept démons.

- Réponse attendue : **Jésus ; premier ; Marie**

*Marc 16:9* — Jésus, étant ressuscité le matin du premier jour de la semaine, apparut d’abord à Marie de Magdala, de laquelle il avait chassé sept démons.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 14 — Verset à trou, saisie (niveau 8)

**Complétez le verset en tapant le mot manquant.**

> Il se trouva dans leur \_\_\_\_\_ un \_\_\_\_\_ qui avait un esprit impur, et qui s’écria:

- Réponse attendue : **synagogue ; homme**

*Marc 1:23* — Il se trouva dans leur synagogue un homme qui avait un esprit impur, et qui s’écria:

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 15 — Verset à trou, saisie (niveau 8)

**Complétez le verset en tapant le mot manquant.**

> Un des \_\_\_\_\_, qui les avait entendus discuter, sachant que Jésus avait bien répondu aux sadducéens, s’\_\_\_\_\_, et lui demanda: \_\_\_\_\_ est le premier de tous les commandements?

- Réponse attendue : **scribes ; approcha ; Quel**

*Marc 12:28* — Un des scribes, qui les avait entendus discuter, sachant que Jésus avait bien répondu aux sadducéens, s’approcha, et lui demanda: Quel est le premier de tous les commandements?

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 16 — Verset à trou, saisie (niveau 9)

**Complétez le verset en tapant le mot manquant.**

> Peu après, ceux qui étaient \_\_\_\_\_ dirent encore à Pierre: \_\_\_\_\_ tu es de ces gens-là, car tu es \_\_\_\_\_.

- Réponse attendue : **présents ; Certainement ; Galiléen**

*Marc 14:70* — Peu après, ceux qui étaient présents dirent encore à Pierre: Certainement tu es de ces gens-là, car tu es Galiléen.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 17 — Chapitre (niveau 1)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Voici le second: Tu aimeras ton prochain comme toi-même. Il n’y a pas d’autre commandement plus grand que ceux-là.

- A. Chapitre 12  ← **réponse attendue**
- B. Chapitre 5
- C. Chapitre 4

*Marc 12:31* — Voici le second: Tu aimeras ton prochain comme toi-même. Il n’y a pas d’autre commandement plus grand que ceux-là.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 18 — Chapitre (niveau 2)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Car la détresse, en ces jours, sera telle qu’il n’y en a point eu de semblable depuis le commencement du monde que Dieu a créé jusqu’à présent, et qu’il n’y en aura jamais.

- A. Chapitre 2
- B. Chapitre 13  ← **réponse attendue**
- C. Chapitre 6
- D. Chapitre 5

*Marc 13:19* — Car la détresse, en ces jours, sera telle qu’il n’y en a point eu de semblable depuis le commencement du monde que Dieu a créé jusqu’à présent, et qu’il n’y en aura jamais.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 19 — Chapitre (niveau 3)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Jésus répondit: Je vous le dis en vérité, il n’est personne qui, ayant quitté, à cause de moi et à cause de la bonne nouvelle, sa maison, ou ses frères, ou ses sœurs, ou sa mère, ou son père, ou ses enfants, ou ses terres,

- A. Chapitre 6
- B. Chapitre 10  ← **réponse attendue**
- C. Chapitre 7
- D. Chapitre 12

*Marc 10:29* — Jésus répondit: Je vous le dis en vérité, il n’est personne qui, ayant quitté, à cause de moi et à cause de la bonne nouvelle, sa maison, ou ses frères, ou ses sœurs, ou sa mère, ou son père, ou ses enfants, ou ses terres,

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 20 — Chapitre (niveau 4)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Il leur prescrivit de ne rien prendre pour le voyage, si ce n’est un bâton; de n’avoir ni pain, ni sac, ni monnaie dans la ceinture;

- A. Chapitre 6  ← **réponse attendue**
- B. Chapitre 3
- C. Chapitre 9
- D. Chapitre 10

*Marc 6:8* — Il leur prescrivit de ne rien prendre pour le voyage, si ce n’est un bâton; de n’avoir ni pain, ni sac, ni monnaie dans la ceinture;

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 21 — Chapitre (niveau 4)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Et, à l’instant, il se leva, prit son lit, et sortit en présence de tout le monde, de sorte qu’ils étaient tous dans l’étonnement et glorifiaient Dieu, disant: Nous n’avons jamais rien vu de pareil.

- A. Chapitre 4
- B. Chapitre 6
- C. Chapitre 2  ← **réponse attendue**
- D. Chapitre 5

*Marc 2:12* — Et, à l’instant, il se leva, prit son lit, et sortit en présence de tout le monde, de sorte qu’ils étaient tous dans l’étonnement et glorifiaient Dieu, disant: Nous n’avons jamais rien vu de pareil.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 22 — Chapitre (niveau 7)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Jean avait un vêtement de poils de chameau, et une ceinture de cuir autour des reins. Il se nourrissait de sauterelles et de miel sauvage.

- A. Chapitre 4
- B. Chapitre 3
- C. Chapitre 5
- D. Chapitre 2
- E. Chapitre 1  ← **réponse attendue**

*Marc 1:6* — Jean avait un vêtement de poils de chameau, et une ceinture de cuir autour des reins. Il se nourrissait de sauterelles et de miel sauvage.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 23 — Chapitre (niveau 9)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Alors Jésus le renvoya dans sa maison, en disant: N’entre pas au village.

- A. Chapitre 6
- B. Chapitre 7
- C. Chapitre 8  ← **réponse attendue**
- D. Chapitre 9
- E. Chapitre 10

*Marc 8:26* — Alors Jésus le renvoya dans sa maison, en disant: N’entre pas au village.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 24 — Chapitre (niveau 9)

**Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?**

> Jésus lui répondit: Vois-tu ces grandes constructions? Il ne restera pas pierre sur pierre qui ne soit renversée.

- A. Chapitre 13  ← **réponse attendue**
- B. Chapitre 11
- C. Chapitre 15
- D. Chapitre 12
- E. Chapitre 14

*Marc 13:2* — Jésus lui répondit: Vois-tu ces grandes constructions? Il ne restera pas pierre sur pierre qui ne soit renversée.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 25 — Épisode (niveau 3)

**De quel épisode ce verset est-il tiré ?**

> Alors il leur commanda de les faire tous asseoir par groupes sur l’herbe verte,

- A. Le levain des pharisiens et d’Hérode
- B. Multiplication des pains pour cinq mille hommes  ← **réponse attendue**
- C. La tradition des anciens et ce qui souille l’homme
- D. Guérison d’un aveugle à Bethsaïda

*Marc 6:39* — Alors il leur commanda de les faire tous asseoir par groupes sur l’herbe verte,

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 26 — Épisode (niveau 3)

**De quel épisode ce verset est-il tiré ?**

> Race incrédule, leur dit Jésus, jusques à quand serai-je avec vous? Jusques à quand vous supporterai-je? Amenez-le-moi. On le lui amena.

- A. Guérison d’un enfant possédé d’un esprit muet  ← **réponse attendue**
- B. Multiplication des pains pour quatre mille hommes
- C. Première annonce de la mort et de la résurrection de Jésus
- D. Les pharisiens demandent un signe

*Marc 9:19* — Race incrédule, leur dit Jésus, jusques à quand serai-je avec vous? Jusques à quand vous supporterai-je? Amenez-le-moi. On le lui amena.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 27 — Épisode (niveau 3)

**De quel épisode ce verset est-il tiré ?**

> Le voile du temple se déchira en deux, depuis le haut jusqu’en bas.

- A. La mort de Jésus  ← **réponse attendue**
- B. Jésus annonce le reniement de Pierre
- C. Le parfum répandu à Béthanie
- D. Arrestation de Jésus

*Marc 15:38* — Le voile du temple se déchira en deux, depuis le haut jusqu’en bas.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 28 — Épisode (niveau 3)

**De quel épisode ce verset est-il tiré ?**

> S’étant réveillé, il menaça le vent, et dit à la mer: Silence! Tais-toi! Et le vent cessa, et il y eut un grand calme.

- A. La tempête apaisée  ← **réponse attendue**
- B. Envoi des douze
- C. Question sur le jeûne
- D. Les épis arrachés un jour de sabbat

*Marc 4:39* — S’étant réveillé, il menaça le vent, et dit à la mer: Silence! Tais-toi! Et le vent cessa, et il y eut un grand calme.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 29 — Épisode (niveau 7)

**De quel épisode ce verset est-il tiré ?**

> Mais Pierre reprit plus fortement: Quand il me faudrait mourir avec toi, je ne te renierai pas. Et tous dirent la même chose.

- A. Jésus annonce le reniement de Pierre  ← **réponse attendue**
- B. Jésus annonce qu’un des douze le livrera
- C. Le pain et la coupe
- D. La prière à Gethsémané
- E. Arrestation de Jésus

*Marc 14:31* — Mais Pierre reprit plus fortement: Quand il me faudrait mourir avec toi, je ne te renierai pas. Et tous dirent la même chose.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 30 — Épisode (niveau 7)

**De quel épisode ce verset est-il tiré ?**

> Personne ne peut entrer dans la maison d’un homme fort et piller ses biens, sans avoir auparavant lié cet homme fort; alors il pillera sa maison.

- A. La mère et les frères de Jésus
- B. La foule au bord de la mer
- C. Choix des douze apôtres
- D. Accusation des scribes et péché contre le Saint-Esprit  ← **réponse attendue**
- E. Parabole du semeur

*Marc 3:27* — Personne ne peut entrer dans la maison d’un homme fort et piller ses biens, sans avoir auparavant lié cet homme fort; alors il pillera sa maison.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 31 — Épisode (niveau 7)

**De quel épisode ce verset est-il tiré ?**

> Les pharisiens l’abordèrent; et, pour l’éprouver, ils lui demandèrent s’il est permis à un homme de répudier sa femme.

- A. Les occasions de chute et le sel
- B. Celui qui n’est pas contre nous est pour nous
- C. Question sur le divorce  ← **réponse attendue**
- D. Jésus bénit les petits enfants
- E. L’homme riche et le danger des richesses

*Marc 10:2* — Les pharisiens l’abordèrent; et, pour l’éprouver, ils lui demandèrent s’il est permis à un homme de répudier sa femme.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 32 — Épisode (niveau 10)

**De quel épisode ce verset est-il tiré ?**

> Jésus partit de là, et se rendit dans sa patrie. Ses disciples le suivirent.

- A. Jésus rejeté dans sa patrie  ← **réponse attendue**
- B. Mort de Jean-Baptiste
- C. Guérison d’un homme possédé au pays des Gadaréniens
- D. Envoi des douze
- E. La fille de Jaïrus et la femme malade depuis douze ans

*Marc 6:1* — Jésus partit de là, et se rendit dans sa patrie. Ses disciples le suivirent.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 33 — Ordre (niveau 4)

**Remettez ces moments du récit dans l’ordre.**

- Proposés : Jésus guérit une femme qui a une perte de sang | Jésus guérit la belle-mère de Simon | Jésus délivre le démoniaque chez les Géraséniens
- Ordre attendu : **Jésus guérit la belle-mère de Simon → Jésus délivre le démoniaque chez les Géraséniens → Jésus guérit une femme qui a une perte de sang**

*Marc 5:29* — Au même instant la perte de sang s’arrêta, et elle sentit dans son corps qu’elle était guérie de son mal.

*Marc 1:31* — S’étant approché, il la fit lever en lui prenant la main, et à l’instant la fièvre la quitta. Puis elle les servit.

*Marc 5:8* — Car Jésus lui disait: Sors de cet homme, esprit impur!

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 34 — Ordre (niveau 8)

**Remettez ces moments du récit dans l’ordre.**

- Proposés : Jésus met en garde contre les scribes | Jésus maudit le figuier stérile | Jésus répond aux sadducéens sur la résurrection | Jésus chasse les vendeurs du temple
- Ordre attendu : **Jésus maudit le figuier stérile → Jésus chasse les vendeurs du temple → Jésus répond aux sadducéens sur la résurrection → Jésus met en garde contre les scribes**

*Marc 12:38* — Il leur disait dans son enseignement: Gardez-vous des scribes, qui aiment à se promener en robes longues, et à être salués dans les places publiques;

*Marc 11:14* — Prenant alors la parole, il lui dit: Que jamais personne ne mange de ton fruit! Et ses disciples l’entendirent.

*Marc 12:25* — Car, à la résurrection des morts, les hommes ne prendront point de femmes, ni les femmes de maris, mais ils seront comme les anges dans les cieux.

*Marc 11:15* — Ils arrivèrent à Jérusalem, et Jésus entra dans le temple. Il se mit à chasser ceux qui vendaient et qui achetaient dans le temple; il renversa les tables des changeurs, et les sièges des vendeurs de pigeons;

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 35 — Qui (niveau 1)

**Qui est désigné ici ?**

> Le Seigneur, après leur avoir parlé, fut enlevé au ciel, et il s’assit à la droite de Dieu.

- A. Jésus  ← **réponse attendue**
- B. Joseph d’Arimathée
- C. Isaac

*Marc 16:19* — Le Seigneur, après leur avoir parlé, fut enlevé au ciel, et il s’assit à la droite de Dieu.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 36 — Qui (niveau 1)

**Qui a dit : « Vous abandonnez le commandement de Dieu, et vous observez la tradition des hommes. » ?**

> Vous abandonnez le commandement de Dieu, et vous observez la tradition des hommes.

- A. Jacob
- B. Jésus  ← **réponse attendue**
- C. David

*Marc 7:8* — Vous abandonnez le commandement de Dieu, et vous observez la tradition des hommes.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 37 — Qui (niveau 2)

**Qui a dit : « de sorte que le Fils de l’homme est maître même du sabbat. » ?**

> de sorte que le Fils de l’homme est maître même du sabbat.

- A. Joses, frère de Jésus
- B. Isaac
- C. Barthélemy
- D. Jésus  ← **réponse attendue**

*Marc 2:28* — de sorte que le Fils de l’homme est maître même du sabbat.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 38 — Qui (niveau 5)

**Qui a dit : « Il est plus facile à un chameau de passer par le trou d’une aiguille qu’à un riche d’entrer dans le royaume de Dieu. » ?**

> Il est plus facile à un chameau de passer par le trou d’une aiguille qu’à un riche d’entrer dans le royaume de Dieu.

- A. Jésus  ← **réponse attendue**
- B. César
- C. Simon Pierre
- D. Jacob

*Marc 10:25* — Il est plus facile à un chameau de passer par le trou d’une aiguille qu’à un riche d’entrer dans le royaume de Dieu.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 39 — Qui (niveau 6)

**Qui a dit : « Demande-moi ce que tu voudras, et je te le donnerai. » ?**

> La fille d’Hérodias entra dans la salle; elle dansa, et plut à Hérode et à ses convives. Le roi dit à la jeune fille: Demande-moi ce que tu voudras, et je te le donnerai.

- A. Jean-Baptiste
- B. Jésus
- C. Philippe, frère d’Hérode
- D. Hérode Antipas  ← **réponse attendue**

*Marc 6:22* — La fille d’Hérodias entra dans la salle; elle dansa, et plut à Hérode et à ses convives. Le roi dit à la jeune fille: Demande-moi ce que tu voudras, et je te le donnerai.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 40 — Qui (niveau 6)

**Qui a dit : « De même, quand vous verrez ces choses arriver, sachez que le Fils de l’homme est proche, à la porte. » ?**

> De même, quand vous verrez ces choses arriver, sachez que le Fils de l’homme est proche, à la porte.

- A. Simon Pierre
- B. Jésus  ← **réponse attendue**
- C. Jacques, fils de Zébédée
- D. André

*Marc 13:29* — De même, quand vous verrez ces choses arriver, sachez que le Fils de l’homme est proche, à la porte.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 41 — Qui (niveau 8)

**Qui est désigné ici ?**

> Ils arrivèrent à Jérusalem, et Jésus entra dans le temple. Il se mit à chasser ceux qui vendaient et qui achetaient dans le temple; il renversa les tables des changeurs, et les sièges des vendeurs de pigeons;

- A. Capernaüm
- B. Génésareth
- C. Jérusalem  ← **réponse attendue**
- D. Cyrène
- E. Césarée de Philippe

*Marc 11:15* — Ils arrivèrent à Jérusalem, et Jésus entra dans le temple. Il se mit à chasser ceux qui vendaient et qui achetaient dans le temple; il renversa les tables des changeurs, et les sièges des vendeurs de pigeons;

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 42 — Qui (niveau 8)

**Qui a dit : « Levez-vous, allons; voici, celui qui me livre s’approche. » ?**

> Levez-vous, allons; voici, celui qui me livre s’approche.

- A. Jacques, fils de Zébédée
- B. Simon Pierre
- C. Jésus  ← **réponse attendue**
- D. Judas Iscariot
- E. Dieu

*Marc 14:42* — Levez-vous, allons; voici, celui qui me livre s’approche.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 43 — Vrai ou faux (niveau 5)

**Vrai ou faux : dans ce verset, c’est Jean-Baptiste qui est désigné.**

> Elle s’empressa de rentrer aussitôt vers le roi, et lui fit cette demande: Je veux que tu me donnes à l’instant, sur un plat, la tête de Jean-Baptiste.

- Réponse attendue : **Vrai**

*Marc 6:25* — Elle s’empressa de rentrer aussitôt vers le roi, et lui fit cette demande: Je veux que tu me donnes à l’instant, sur un plat, la tête de Jean-Baptiste.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 44 — Vrai ou faux (niveau 5)

**Vrai ou faux : dans ce verset, c’est Jésus qui parle.**

> Ne l’en empêchez pas, répondit Jésus, car il n’est personne qui, faisant un miracle en mon nom, puisse aussitôt après parler mal de moi.

- Réponse attendue : **Vrai**

*Marc 9:39* — Ne l’en empêchez pas, répondit Jésus, car il n’est personne qui, faisant un miracle en mon nom, puisse aussitôt après parler mal de moi.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 45 — Vrai ou faux (niveau 6)

**Vrai ou faux : dans ce verset, c’est Dieu qui parle.**

> Laisse d’abord les enfants se rassasier; car il n’est pas bien de prendre le pain des enfants, et de le jeter aux petits chiens.

- Réponse attendue : **Faux**

*Marc 7:27* — Laisse d’abord les enfants se rassasier; car il n’est pas bien de prendre le pain des enfants, et de le jeter aux petits chiens.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 46 — Vrai ou faux (niveau 6)

**Vrai ou faux : dans ce verset, c’est Bethsaïda qui est désigné.**

> Ils se rendirent à Bethsaïda; et on amena vers Jésus un aveugle, qu’on le pria de toucher.

- Réponse attendue : **Vrai**

*Marc 8:22* — Ils se rendirent à Bethsaïda; et on amena vers Jésus un aveugle, qu’on le pria de toucher.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 47 — Vrai ou faux (niveau 7)

**Vrai ou faux : dans ce verset, c’est Jacques, frère de Jésus qui parle.**

> car ils le voyaient tous, et ils étaient troublés. Aussitôt Jésus leur parla, et leur dit: Rassurez-vous, c’est moi, n’ayez pas peur!

- Réponse attendue : **Faux**

*Marc 6:50* — car ils le voyaient tous, et ils étaient troublés. Aussitôt Jésus leur parla, et leur dit: Rassurez-vous, c’est moi, n’ayez pas peur!

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 48 — Vrai ou faux (niveau 7)

**Vrai ou faux : dans ce verset, c’est Jésus qui parle.**

> Il en envoya un troisième, qu’ils tuèrent; puis plusieurs autres, qu’ils battirent ou tuèrent.

- Réponse attendue : **Vrai**

*Marc 12:5* — Il en envoya un troisième, qu’ils tuèrent; puis plusieurs autres, qu’ils battirent ou tuèrent.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 49 — Vrai ou faux (niveau 9)

**Vrai ou faux : dans ce verset, c’est Dieu qui est désigné.**

> Pilate s’étonna qu’il fût mort si tôt; fit venir le centenier et lui demanda s’il était mort depuis longtemps.

- Réponse attendue : **Faux**

*Marc 15:44* — Pilate s’étonna qu’il fût mort si tôt; fit venir le centenier et lui demanda s’il était mort depuis longtemps.

Verdict : ☐ juste  ☐ à corriger — remarque :

### Question 50 — Vrai ou faux (niveau 9)

**Vrai ou faux : dans ce verset, c’est Jérusalem qui est désigné.**

> Le lendemain, après qu’ils furent sortis de Béthanie, Jésus eut faim.

- Réponse attendue : **Faux**

*Marc 11:12* — Le lendemain, après qu’ils furent sortis de Béthanie, Jésus eut faim.

Verdict : ☐ juste  ☐ à corriger — remarque :

