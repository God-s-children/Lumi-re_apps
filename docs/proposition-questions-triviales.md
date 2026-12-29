# Proposition : repérer les questions très triviales

Cette note est une proposition. Elle ne modifie pas la banque.

La banque d’origine des 65 livres hors Marc est conservée. Marc garde sa version retravaillée. L’étape suivante, si elle est acceptée, consisterait seulement à remplacer les questions très triviales.

## Critères

Une question est **très triviale** si au moins un de ces points est vrai.

1. **Réponse visible ou devinable sans lire le livre.** La réponse est écrite dans l’énoncé, ou elle relève d’une culture générale très répandue (création du monde, « la Parole était Dieu », psaume 23) sans demander un détail du texte.
2. **Verset ultra-célèbre à réponse évidente.** Le joueur peut répondre sans avoir lu le passage, parce que la phrase est connue hors de la lecture du livre.
3. **Référence dans l’énoncé.** Une mention du type « Jean 1.1 », « Psaume 23 », « chapitre 11 » ou « 1 Jean 3.1 » indique où chercher et livre le passage.
4. **L’énoncé n’est pas une question.** Phrase affirmative, consigne sans interrogation, ou vrai/faux qui recopie le verset.
5. **Trou hors nom et nombre.** Trou sur Dieu, l’Éternel, le Seigneur, ou sur un mot courant (`terre`, `Fils`, `fer`, `avocat`).
6. **Distracteurs hors sujet.** Distracteurs absurdes, d’un autre livre, ou d’un autre type que la réponse.

Une question est **gardée** si elle demande un fait du texte, si l’énoncé est une vraie question sans référence, si la réponse n’y figure pas, et si les distracteurs viennent du même récit.

## Détection sur quatre livres

Comptage automatique des critères 3, 4 et 5. Les versets célèbres sans référence, comme Genèse « qui créa les cieux et la terre ? », s’ajoutent à la relecture : ils ne sont pas tous dans le total automatique.

| Livre | Questions | Signalées | Part |
|---|---:|---:|---:|
| Genèse | 466 | 67 | 14 % |
| Psaumes | 892 | 241 | 27 % |
| Jean | 215 | 39 | 18 % |
| 1 Jean | 40 | 27 | 68 % |

Détail des motifs, une question pouvant en cumuler plusieurs :

| Livre | Référence dans l’énoncé | Pas une question | Trou sur un mot courant | Trou sur un titre divin |
|---|---:|---:|---:|---:|
| Genèse | 11 | 55 | 34 | 2 |
| Psaumes | 136 | 107 | 87 | 7 |
| Jean | 13 | 25 | 22 | 1 |
| 1 Jean | 22 | 5 | 5 | 0 |

## Genèse

### À remplacer

| Id | Question actuelle | Pourquoi c’est trivial | Remplacement proposé |
|---|---|---|---|
| Gen-01-001 | Au commencement, qui créa les cieux et la terre ? Choix : Moïse / **Dieu** / Abraham / Adam. | Verset ultra-célèbre. La réponse « Dieu » se devine sans lire. Moïse, Abraham et Adam ne sont pas des acteurs de ce premier verset. | Au commencement du récit, qu’est-ce que Dieu crée ? Choix : **Les cieux et la terre** / La lumière et le firmament / Les plantes et les arbres / L’homme et la femme. Même verset. Il faut distinguer le premier acte des jours suivants. |
| Gen-01-009 | Dieu dit à l’homme : « Soyez féconds, multipliez, remplissez la ____ ». Choix : **terre** / mer / lumière / étendue. | Trou sur un mot courant. L’énoncé n’est pas une question. | Après les avoir bénis, que Dieu demande-t-il aux humains de remplir ? Choix : **La terre** / La mer seulement / Le jardin d’Éden seulement / L’arche. Même passage. |
| Gen-07-007 | Après l’entrée des animaux, c’est ____ qui ferme la porte de l’arche sur Noé. Choix : Noé / **l’Éternel** / Sem / un ange. | Trou sur un titre divin. L’énoncé n’est pas une question. | Qui ferme la porte de l’arche, une fois Noé et les animaux entrés ? Choix : **L’Éternel** / Noé / Sem / Cham. Même verset. Les distracteurs restent dans le récit du déluge. |
| Gen-11-001 | Quelle était la situation linguistique de toute la terre au début du chapitre 11 ? Choix : plusieurs langues / **Toute la terre avait une seule langue et les mêmes mots** / un alphabet par famille / des signes. | La référence « chapitre 11 » indique où lire. | Au moment où les hommes s’installent dans la plaine, comment se comprennent-ils ? Choix : **Toute la terre a une seule langue et les mêmes mots** / Chaque famille a déjà sa langue / Ils ne parlent plus depuis l’orient / Leur langage vient d’être confondu. Même passage, avant la confusion des langues. |
| Gen-16-001 | Associez chaque personnage à son rôle dans le récit de Genèse 16. | La référence « Genèse 16 » donne le chapitre. L’énoncé est une consigne, pas une question. | Comment s’appelle la servante égyptienne de Saraï ? Choix : **Agar** / Saraï / Ketura / Bilha. Même livre, même entourage d’Abraham, sans numéro de chapitre. |

### À garder

| Id | Question | Pourquoi la garder |
|---|---|---|
| Gen-03-004 | Avec quoi Adam et sa femme se font-ils des ceintures après avoir mangé ? Réponse : **Des feuilles de figuier cousues**. | Détail du récit. Les distracteurs sont faux, mais la question exige d’avoir lu la suite de la faute. |
| Gen-03-008 | Quels gardiens Dieu place-t-il à l’orient du jardin d’Éden ? Réponse : **Des chérubins agitant une épée flamboyante**. | Fait précis, pas une phrase de culture générale. |
| Gen-04-001 | Qui offrit à l’Éternel les premiers-nés de son troupeau ? Réponse : **Abel**. | Il faut distinguer Caïn et Abel. Pas de référence dans l’énoncé. |
| Gen-03-001 | Quel animal est présenté comme le plus rusé des animaux des champs ? Réponse : **Le serpent**. | Question réelle, sans référence. Le serpent est connu, mais les autres choix obligent à se souvenir de la formule du texte. Barre limite, acceptable. |

## Psaumes

### À remplacer

| Id | Question actuelle | Pourquoi c’est trivial | Remplacement proposé |
|---|---|---|---|
| Ps-01-001 | Selon le psalmiste, à qui s’applique la bénédiction « Heureux l’homme » au début du Psaume 1 ? Réponse : **À celui qui ne suit pas le conseil des méchants**. | La référence « Psaume 1 » et la citation donnent le passage. | À qui s’applique « Heureux l’homme », au début du premier psaume ? Mieux, sans numéro : « Que ne fait pas l’homme déclaré heureux au début du psautier ? » Choix : **Il ne marche pas selon le conseil des méchants** / Il ne monte pas à Jérusalem / Il ne garde pas les troupeaux / Il ne bâtit pas le temple. |
| Ps-23-001 | Dans le Psaume 23, qui David désigne-t-il comme son berger ? Réponse : **L’Éternel**. | Verset ultra-célèbre et référence dans l’énoncé. | Après avoir dit que l’Éternel est son berger, que déclare David ? Choix : **Je ne manquerai de rien** / Je ne craindrai aucun roi / Je ne quitterai pas Sion / Je ne chanterai plus. Même psaume, même verset. |
| Ps-98-002 | Ce que l’Éternel a révélé aux yeux des nations, selon le psaume 98, est : Réponse : **Sa justice**. | L’énoncé n’est pas une question. La référence donne le psaume. | Qu’est-ce que l’Éternel révèle aux yeux des nations, après avoir manifesté son salut ? Choix : **Sa justice** / Son temple / Sa loi gravée / Ses troupeaux. |
| Ps-02-004 | Le roi établi sur Sion les brisera avec une verge de ____. Réponse : **fer**. | Trou sur un mot courant. L’énoncé n’est pas une question. | Avec quoi le roi établi sur Sion brisera-t-il les nations ? Choix : **Avec une verge de fer** / Avec une verge de bois / Avec une fronde / Avec un sceptre d’or. Même verset. |
| Ps-08-001 | À qui le psaume 8 est-il attribué dans le titre ? Réponse : **À David**. | La référence donne le psaume, et l’attribution à David est le cas le plus courant, donc facile à deviner. | Sur quel instrument le titre indique-t-il de jouer ce psaume ? Choix : **Sur la guitthith** / Sur la harpe seule / Sur le chalumeau / Sur le tambourin. Même titre, détail à avoir lu. |

### À garder

| Id | Question | Pourquoi la garder |
|---|---|---|
| Ps-02-002 | Comment réagit celui qui siège dans les cieux face aux révoltes des nations ? Réponse : **Il rit et le Seigneur se moque d’eux**. | Réaction précise, pas une formule passe-partout. |
| Ps-04-003 | Dans sa détresse, que demande le psalmiste à Dieu, qu’il appelle « Dieu de ma justice » ? Réponse : **Qu’il réponde à son cri et le sauve**. | Il faut le psaume, pas seulement le titre. |
| Ps-07-003 | À quel animal sauvage David compare-t-il ses ennemis qui voudraient le déchirer ? Réponse : **Un lion**. | Détail d’image, question réelle, sans numéro de psaume. |
| Ps-06-003 | Quel état intérieur le psalmiste décrit-il au verset 4 ? Réponse : **Une âme profondément troublée**. | Le fond est bon. La mention « verset 4 » serait à retirer, sans changer la question. |

## Jean

### À remplacer

| Id | Question actuelle | Pourquoi c’est trivial | Remplacement proposé |
|---|---|---|---|
| John-01-001 | Selon Jean 1.1, qui était la Parole au commencement ? Réponse : **Dieu**. | Référence dans l’énoncé, et verset ultra-célèbre. | Au commencement, avec qui la Parole était-elle ? Choix : **Avec Dieu** / Avec Jean-Baptiste / Avec Moïse / Avec Abraham. Même verset. On ne demande plus la phrase la plus citée, mais le lien « avec Dieu », que le verset distingue de « la Parole était Dieu ». |
| John-01-002 | Par qui, selon Jean 1.3, toutes choses ont-elles été faites ? Réponse : **Par la Parole**. | La référence « Jean 1.3 » donne le verset. | Par qui toutes choses ont-elles été faites, selon le prologue ? Choix : **Par la Parole** / Par les anges / Par Moïse / Par la loi. Même verset, sans référence. |
| John-03-005 | Car Dieu a tant aimé le monde qu’il a donné son ____ unique. Réponse : **Fils**. | Verset ultra-célèbre. Trou sur un mot courant. L’énoncé n’est pas une question. | Dans l’entretien de nuit, qu’est-ce que Dieu donne au monde parce qu’il l’a tant aimé ? Choix : **Son Fils unique** / Un nouveau temple / La manne / L’eau du puits. Même verset, distracteurs tirés d’autres scènes de Jean. |
| John-02-008 | Jésus dit : Détruisez ce temple, et en trois jours je le ____. Réponse : **relèverai**. | Trou sur un verbe courant. L’énoncé n’est pas une question. La phrase est très connue. | Que fera Jésus, selon sa réponse, si l’on détruit ce temple ? Choix : **Il le relèvera en trois jours** / Il le rebâtira en quarante-six ans / Il le quittera pour la Galilée / Il en chassera de nouveau les vendeurs. Même verset. |
| John-06-004 | Ils remplirent ____ paniers avec les morceaux restés après que tous eurent mangé. Réponse : **douze**. | Le nombre est un bon type de trou, mais l’énoncé n’est pas une question, et « douze paniers » est très connu. | Après le repas des pains d’orge, combien de paniers remplit-on avec les morceaux restés ? Choix : **Douze** / Sept / Cinq / Trois. Même verset. Les nombres restent ceux du récit des pains. |

### À garder

| Id | Question | Pourquoi la garder |
|---|---|---|
| John-03-003 | Que demande Nicodème à Jésus au sujet de la naissance d’un homme âgé ? Réponse : **Si un vieillard peut rentrer dans le sein de sa mère et naître**. | Objection précise de l’entretien. |
| John-03-004 | Par quel épisode Jésus illustre-t-il son élévation ? Réponse : **Le serpent d’airain élevé par Moïse dans le désert**. | Il faut l’entretien avec Nicodème, pas seulement le prologue. |
| John-03-006 | Selon Jésus, pourquoi les hommes préfèrent-ils les ténèbres à la lumière ? Réponse : **Parce que leurs œuvres sont mauvaises**. | Raison donnée dans le texte. |
| John-04-008 | Quel est l’objet de la demande de l’officier du roi ? Réponse : **Qu’il descende guérir son fils qui est près de mourir**. | Épisode précis, distracteurs tirés d’autres scènes de Jean. |

## 1 Jean

### À remplacer

| Id | Question actuelle | Pourquoi c’est trivial | Remplacement proposé |
|---|---|---|---|
| 1John-01-002 | Selon 1 Jean 1.2, la vie éternelle qui est annoncée était auprès de qui avant d’être manifestée ? Réponse : **auprès du Père**. | La référence donne le verset. | Avant d’être manifestée, auprès de qui la vie éternelle était-elle ? Choix : **Auprès du Père** / Auprès des apôtres / Auprès de Moïse / Auprès du temple. Même verset, sans référence. |
| 1John-01-004 | Vrai ou faux : selon 1 Jean 1.5, Dieu est lumière et il n’y a en lui aucune ténèbre. Réponse : **vrai**. | La référence donne le verset, et l’affirmation recopie la phrase à reconnaître. | Selon le message annoncé, que n’y a-t-il point en Dieu, puisqu’il est lumière ? Choix : **Aucune ténèbre** / Aucune parole / Aucun amour / Aucun commandement. Même verset. |
| 1John-02-001 | Si quelqu’un a péché, nous avons un ____ auprès du Père, Jésus-Christ le juste. Réponse : **avocat**. | Trou sur un mot courant. L’énoncé n’est pas une question. | Si quelqu’un a péché, qui avons-nous auprès du Père ? Choix : **Un avocat, Jésus-Christ le juste** / Un témoin seulement / Un prophète / Un berger. Même verset. |
| 1John-03-001 | Selon 1 Jean 3.1, quel est le qualificatif donné à ceux qui croient au Père ? Réponse : **Des enfants de Dieu**. | La référence donne le verset. Le passage_hint dit déjà « Jean parle de l’amour du Père », ce qui oriente la réponse. | Quel amour le Père nous a-t-il témoigné, et comment sommes-nous appelés ? Choix : **Enfants de Dieu** / Enfants du diable / Serviteurs du temple / Étrangers de passage. Même verset. « Enfants du diable » vient de la même lettre. |
| 1John-04-008 | Jean atteste que le Père a envoyé le Fils comme ____ du monde. Réponse : **Sauveur**. | Trou sur un mot courant. L’énoncé n’est pas une question. | Comme quoi le Père a-t-il envoyé le Fils, selon le témoignage de Jean ? Choix : **Comme Sauveur du monde** / Comme juge seulement / Comme roi d’Israël / Comme prophète parmi d’autres. Même verset. |

### À garder

| Id | Question | Pourquoi la garder |
|---|---|---|
| 1John-01-001 | Jean dit ce qu’il a fait de la « parole de vie » avec ses sens. Lequel de ces verbes n’apparaît pas ? Réponse : **goûter**. | Il faut avoir lu le prologue. L’énoncé est une vraie question, sans référence chiffrée. |
| 1John-02-006 | Dans quel état se trouve celui qui hait son frère tout en prétendant être dans la lumière ? Réponse : **Dans les ténèbres**. | Opposition précise de la lettre. |
| 1John-03-007 | Pourquoi Caïn a-t-il tué son frère ? Réponse : **Parce que ses œuvres étaient mauvaises et celles de son frère justes**. | La lettre donne une raison qu’il faut avoir lue. |
| 1John-04-007 | Par quel signe savons-nous que nous demeurons en Dieu ? Réponse : **Parce qu’il nous a donné de son Esprit**. | Fait du texte, pas une formule générale. |

## Suite proposée

Ne rien remplacer tant que cette barre n’est pas validée. Si elle l’est, traiter d’abord les questions à référence, les énoncés qui ne sont pas des questions, et les trous hors nom et nombre. Relire ensuite les versets célèbres dont la réponse se devine sans le livre.
