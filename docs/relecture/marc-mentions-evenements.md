# Marc : seconde relecture des mentions et des événements (LUM-033, LUM-035)

Première relecture : Elie224, 8 décembre 2026. **Seconde relecture à faire** : c'est tout ce qui manque pour terminer Marc.

Comment faire : cocher la colonne « OK ? » (☑), ou écrire la correction à la place. Une fois tout lu, mettre son nom et la date dans `data/annotations/Mark/livre.yaml` (`relecture_mentions` et `relecture_evenements`), puis lancer :

```
cd packages/corpus_tools
fvm dart run corpus_tools annotations check --livre Mark --termine
```

Elle doit afficher « 0 erreur(s). ».

## 1. Événements

Fichier : `data/annotations/Mark/evenements.yaml`. 76 événements en 5 séquences. Ils servent aux questions « remettre dans l'ordre » : le joueur ne voit que le libellé. Vérifier que chaque libellé est juste, neutre, et ne se confond pas avec un autre de la même séquence.

Changements du 28 décembre 2026, après les remarques d'Elie224 :

- **6:1 – 6** : « Jésus est rejeté dans sa patrie » (avant : « à Nazareth »), comme le texte et comme le titre du passage.
- **3:20 – 30** : « Les scribes accusent Jésus d’être possédé de Béelzébul » (avant : « d’avoir Béelzébul »), les mots de 3:22.
- **8:11 – 21** : « Jésus refuse un signe aux pharisiens et met en garde contre leur levain », pour couvrir aussi 8:11 – 13.
- **Le reniement de Pierre (14:66 – 72) est retiré** de la suite à remettre dans l'ordre, comme dans Matthieu : Luc le raconte avant le jugement devant le sanhédrin (22:54-71), et la question ne nomme pas le livre.

### Ministère en Galilée (`ministere-en-galilee`)

| Rang | Marc | Libellé | Verset clé | OK ? |
| --- | --- | --- | --- | --- |
| 1 | 1:4 – 8 | Jean-Baptiste prêche dans le désert | 1:4 : Jean parut, baptisant dans le désert, et prêchant le baptême de repentance, pour la rémission… | ☐ |
| 2 | 1:9 – 11 | Jésus est baptisé par Jean | 1:9 : En ce temps-là, Jésus vint de Nazareth en Galilée, et il fut baptisé par Jean dans le Jourdain. | ☐ |
| 3 | 1:12 – 13 | Jésus est tenté dans le désert | 1:13 : où il passa quarante jours, tenté par Satan. Il était avec les bêtes sauvages, et les anges le… | ☐ |
| 4 | 1:16 – 20 | Jésus appelle Simon, André, Jacques et Jean | 1:17 : Jésus leur dit: Suivez-moi, et je vous ferai pêcheurs d’hommes. | ☐ |
| 5 | 1:21 – 28 | Jésus délivre un démoniaque à Capernaüm | 1:25 : Jésus le menaça, disant: Tais-toi, et sors de cet homme. | ☐ |
| 6 | 1:29 – 31 | Jésus guérit la belle-mère de Simon | 1:31 : S’étant approché, il la fit lever en lui prenant la main, et à l’instant la fièvre la quitta.… | ☐ |
| 7 | 1:32 – 34 | Jésus guérit beaucoup de malades le soir | 1:34 : Il guérit beaucoup de gens qui avaient diverses maladies; il chassa aussi beaucoup de démons,… | ☐ |
| 8 | 1:35 – 39 | Jésus se retire pour prier | 1:35 : Vers le matin, pendant qu’il faisait encore très sombre, il se leva, et sortit pour aller dans… | ☐ |
| 9 | 1:40 – 45 | Jésus guérit un lépreux | 1:41 : Jésus, ému de compassion, étendit la main, le toucha, et dit: Je le veux, sois pur. | ☐ |
| 10 | 2:1 – 12 | Jésus guérit un paralytique à Capernaüm | 2:5 : Jésus, voyant leur foi, dit au paralytique: Mon enfant, tes péchés sont pardonnés. | ☐ |
| 11 | 2:13 – 17 | Jésus appelle Lévi et mange avec les pécheurs | 2:14 : En passant, il vit Lévi, fils d’Alphée, assis au bureau des péages. Il lui dit: Suis-moi. Lévi… | ☐ |
| 12 | 2:18 – 22 | On interroge Jésus sur le jeûne | 2:18 : Les disciples de Jean et les pharisiens jeûnaient. Ils vinrent dire à Jésus: Pourquoi les… | ☐ |
| 13 | 2:23 – 28 | Les disciples arrachent des épis le sabbat | 2:23 : Il arriva, un jour de sabbat, que Jésus traversa des champs de blé. Ses disciples, chemin… | ☐ |
| 14 | 3:1 – 6 | Jésus guérit un homme à la main sèche | 3:5 : Alors, promenant ses regards sur eux avec indignation, et en même temps affligé de… | ☐ |
| 15 | 3:13 – 19 | Jésus choisit les douze apôtres | 3:14 : Il en établit douze, pour les avoir avec lui, | ☐ |
| 16 | 3:20 – 30 | Les scribes accusent Jésus d’être possédé de Béelzébul | 3:22 : Et les scribes, qui étaient descendus de Jérusalem, dirent: Il est possédé de Béelzébul; c’est… | ☐ |
| 17 | 3:31 – 35 | La mère et les frères de Jésus le cherchent | 3:31 : Survinrent sa mère et ses frères, qui, se tenant dehors, l’envoyèrent appeler. | ☐ |
| 18 | 4:1 – 34 | Jésus enseigne en paraboles près de la mer | 4:1 : Jésus se mit de nouveau à enseigner au bord de la mer. Une grande foule s’étant assemblée… | ☐ |
| 19 | 4:35 – 41 | Jésus apaise la tempête | 4:39 : S’étant réveillé, il menaça le vent, et dit à la mer: Silence! Tais-toi! Et le vent cessa, et… | ☐ |
| 20 | 5:1 – 20 | Jésus délivre le démoniaque au pays des Gadaréniens | 5:8 : Car Jésus lui disait: Sors de cet homme, esprit impur! | ☐ |
| 21 | 5:21 – 24 | Le chef Jaïrus supplie Jésus pour sa fille | 5:23 : et lui adressa cette instante prière: Ma petite fille est à l’extrémité, viens, impose-lui les… | ☐ |
| 22 | 5:25 – 34 | Jésus guérit une femme qui a une perte de sang | 5:29 : Au même instant la perte de sang s’arrêta, et elle sentit dans son corps qu’elle était guérie… | ☐ |
| 23 | 5:35 – 43 | Jésus ressuscite la fille du chef Jaïrus | 5:41 : Il la saisit par la main, et lui dit: Talitha koumi, ce qui signifie: Jeune fille, lève-toi,… | ☐ |

### De Nazareth à la Judée (`revelation-et-chemin`)

| Rang | Marc | Libellé | Verset clé | OK ? |
| --- | --- | --- | --- | --- |
| 1 | 6:1 – 6 | Jésus est rejeté dans sa patrie | 6:3 : N’est-ce pas le charpentier, le fils de Marie, le frère de Jacques, de Joses, de Jude et de… | ☐ |
| 2 | 6:7 – 13 | Jésus envoie les douze en mission | 6:7 : Alors il appela les douze, et il commença à les envoyer deux à deux, en leur donnant pouvoir… | ☐ |
| 3 | 6:14 – 29 | Hérode fait décapiter Jean-Baptiste | 6:27 : Il envoya sur-le-champ un garde, avec ordre d’apporter la tête de Jean-Baptiste. | ☐ |
| 4 | 6:30 – 44 | Jésus multiplie les pains pour cinq mille hommes | 6:41 : Il prit les cinq pains et les deux poissons et, levant les yeux vers le ciel, il rendit… | ☐ |
| 5 | 6:45 – 52 | Jésus marche sur la mer | 6:48 : Il vit qu’ils avaient beaucoup de peine à ramer; car le vent leur était contraire. A la… | ☐ |
| 6 | 6:53 – 56 | Jésus guérit des malades à Génésareth | 6:56 : En quelque lieu qu’il arrivât, dans les villages, dans les villes ou dans les campagnes, on… | ☐ |
| 7 | 7:1 – 23 | Jésus répond sur les traditions des anciens | 7:6 : Jésus leur répondit: Hypocrites, Ésaïe a bien prophétisé sur vous, ainsi qu’il est écrit: Ce… | ☐ |
| 8 | 7:24 – 30 | Jésus délivre la fille d’une femme syro-phénicienne | 7:29 : Alors il lui dit: à cause de cette parole, va, le démon est sorti de ta fille. | ☐ |
| 9 | 7:31 – 37 | Jésus guérit un sourd-muet | 7:35 : Aussitôt ses oreilles s’ouvrirent, sa langue se délia, et il parla très bien. | ☐ |
| 10 | 8:1 – 10 | Jésus multiplie les pains pour quatre mille hommes | 8:6 : Alors il fit asseoir la foule par terre, prit les sept pains, et, après avoir rendu grâces, il… | ☐ |
| 11 | 8:11 – 21 | Jésus refuse un signe aux pharisiens et met en garde contre leur levain | 8:15 : Jésus leur fit cette recommandation: Gardez-vous avec soin du levain des pharisiens et du… | ☐ |
| 12 | 8:22 – 26 | Jésus guérit un aveugle à Bethsaïda | 8:25 : Jésus lui mit de nouveau les mains sur les yeux; et, quand l’aveugle regarda fixement, il fut… | ☐ |
| 13 | 8:27 – 30 | Pierre confesse que Jésus est le Christ | 8:29 : Et vous, leur demanda-t-il, qui dites-vous que je suis? Pierre lui répondit: Tu es le Christ. | ☐ |
| 14 | 8:31 – 9:1 | Jésus annonce sa mort et sa résurrection | 8:31 : Alors il commença à leur apprendre qu’il fallait que le Fils de l’homme souffrît beaucoup,… | ☐ |
| 15 | 9:2 – 13 | Jésus est transfiguré sur la montagne | 9:2 : Six jours après, Jésus prit avec lui Pierre, Jacques et Jean, et il les conduisit seuls à… | ☐ |
| 16 | 9:14 – 29 | Jésus délivre un enfant d’un esprit muet | 9:25 : Jésus, voyant accourir la foule, menaça l’esprit impur, et lui dit: Esprit muet et sourd, je… | ☐ |
| 17 | 9:30 – 32 | Jésus annonce de nouveau sa mort | 9:31 : Car il enseignait ses disciples, et il leur dit: Le Fils de l’homme sera livré entre les mains… | ☐ |
| 18 | 9:33 – 50 | Jésus enseigne qui est le plus grand | 9:35 : Alors il s’assit, appela les douze, et leur dit: Si quelqu’un veut être le premier, il sera le… | ☐ |

### Montée à Jérusalem (`montee-a-jerusalem`)

| Rang | Marc | Libellé | Verset clé | OK ? |
| --- | --- | --- | --- | --- |
| 1 | 10:1 – 12 | Jésus enseigne sur le divorce | 10:6 : Mais au commencement de la création, Dieu fit l’homme et la femme; | ☐ |
| 2 | 10:13 – 16 | Jésus bénit les petits enfants | 10:14 : Jésus, voyant cela, fut indigné, et leur dit: Laissez venir à moi les petits enfants, et ne… | ☐ |
| 3 | 10:17 – 31 | Un homme riche interroge Jésus | 10:17 : Comme Jésus se mettait en chemin, un homme accourut, et se jetant à genoux devant lui: Bon… | ☐ |
| 4 | 10:32 – 34 | Jésus annonce encore sa mort | 10:33 : Voici, nous montons à Jérusalem, et le Fils de l’homme sera livré aux principaux… | ☐ |
| 5 | 10:35 – 45 | Jacques et Jean demandent les premières places | 10:37 : Accorde-nous, lui dirent-ils, d’être assis l’un à ta droite et l’autre à ta gauche, quand tu… | ☐ |
| 6 | 10:46 – 52 | Jésus guérit l’aveugle Bartimée | 10:52 : Et Jésus lui dit: Va, ta foi t’a sauvé. | ☐ |

### Semaine à Jérusalem (`semaine-a-jerusalem`)

| Rang | Marc | Libellé | Verset clé | OK ? |
| --- | --- | --- | --- | --- |
| 1 | 11:1 – 11 | Jésus entre à Jérusalem sur un ânon | 11:7 : Ils amenèrent à Jésus l’ânon, sur lequel ils jetèrent leurs vêtements, et Jésus s’assit dessus. | ☐ |
| 2 | 11:12 – 14 | Jésus maudit le figuier stérile | 11:14 : Prenant alors la parole, il lui dit: Que jamais personne ne mange de ton fruit! Et ses… | ☐ |
| 3 | 11:15 – 19 | Jésus chasse les vendeurs du temple | 11:15 : Ils arrivèrent à Jérusalem, et Jésus entra dans le temple. Il se mit à chasser ceux qui… | ☐ |
| 4 | 11:20 – 26 | Les disciples voient le figuier desséché | 11:20 : Le matin, en passant, les disciples virent le figuier séché jusqu’aux racines. | ☐ |
| 5 | 11:27 – 33 | On conteste l’autorité de Jésus | 11:28 : et lui dirent: Par quelle autorité fais-tu ces choses, et qui t’a donné l’autorité de les… | ☐ |
| 6 | 12:1 – 12 | Jésus dit la parabole des vignerons | 12:1 : Jésus se mit ensuite à leur parler en paraboles. Un homme planta une vigne. Il l’entoura d’une… | ☐ |
| 7 | 12:13 – 17 | Jésus répond sur le tribut à César | 12:17 : Alors il leur dit: Rendez à César ce qui est à César, et à Dieu ce qui est à Dieu. Et ils… | ☐ |
| 8 | 12:18 – 27 | Jésus répond aux sadducéens sur la résurrection | 12:25 : Car, à la résurrection des morts, les hommes ne prendront point de femmes, ni les femmes de… | ☐ |
| 9 | 12:28 – 34 | Jésus nomme le plus grand commandement | 12:29 : Jésus répondit: Voici le premier: Écoute, Israël, le Seigneur, notre Dieu, est l’unique… | ☐ |
| 10 | 12:35 – 37 | Jésus interroge sur le fils de David | 12:35 : Jésus, continuant à enseigner dans le temple, dit: Comment les scribes disent-ils que le… | ☐ |
| 11 | 12:38 – 40 | Jésus met en garde contre les scribes | 12:38 : Il leur disait dans son enseignement: Gardez-vous des scribes, qui aiment à se promener en… | ☐ |
| 12 | 12:41 – 44 | Jésus loue l’offrande de la veuve | 12:43 : Alors Jésus, ayant appelé ses disciples, leur dit: Je vous le dis en vérité, cette pauvre… | ☐ |
| 13 | 13:1 – 37 | Jésus annonce la destruction du temple | 13:2 : Jésus lui répondit: Vois-tu ces grandes constructions? Il ne restera pas pierre sur pierre qui… | ☐ |

### Passion et résurrection (`passion-et-resurrection`)

| Rang | Marc | Libellé | Verset clé | OK ? |
| --- | --- | --- | --- | --- |
| 1 | 14:1 – 2 | Les chefs complotent contre Jésus | 14:1 : La fête de Pâque et des pains sans levain devait avoir lieu deux jours après. Les principaux… | ☐ |
| 2 | 14:3 – 9 | Une femme répand un parfum sur Jésus | 14:3 : Comme Jésus était à Béthanie, dans la maison de Simon le lépreux, une femme entra, pendant… | ☐ |
| 3 | 14:10 – 11 | Judas s’entend pour livrer Jésus | 14:10 : Judas Iscariot, l’un des douze, alla vers les principaux sacrificateurs, afin de leur livrer… | ☐ |
| 4 | 14:12 – 26 | Jésus célèbre la Pâque avec les douze | 14:22 : Pendant qu’ils mangeaient, Jésus prit du pain; et, après avoir rendu grâces, il le rompit, et… | ☐ |
| 5 | 14:32 – 42 | Jésus prie à Gethsémané | 14:36 : Il disait: Abba, Père, toutes choses te sont possibles, éloigne de moi cette coupe! Toutefois,… | ☐ |
| 6 | 14:43 – 52 | Jésus est arrêté | 14:46 : Alors ces gens mirent la main sur Jésus, et le saisirent. | ☐ |
| 7 | 14:53 – 65 | Jésus est jugé devant le sanhédrin | 14:64 : Vous avez entendu le blasphème. Que vous en semble? Tous le condamnèrent comme méritant la… | ☐ |
| 8 | 15:1 – 15 | Jésus comparaît devant Pilate | 15:2 : Pilate l’interrogea: Es-tu le roi des Juifs? Jésus lui répondit: Tu le dis. | ☐ |
| 9 | 15:16 – 20 | Les soldats outragent Jésus | 15:17 : Ils le revêtirent de pourpre, et posèrent sur sa tête une couronne d’épines, qu’ils avaient… | ☐ |
| 10 | 15:21 – 32 | Jésus est crucifié | 15:24 : Ils le crucifièrent, et se partagèrent ses vêtements, en tirant au sort pour savoir ce que… | ☐ |
| 11 | 15:33 – 41 | Jésus meurt sur la croix | 15:37 : Mais Jésus, ayant poussé un grand cri, expira. | ☐ |
| 12 | 15:42 – 47 | Joseph d’Arimathée ensevelit Jésus | 15:46 : Et Joseph, ayant acheté un linceul, descendit Jésus de la croix, l’enveloppa du linceul, et le… | ☐ |
| 13 | 16:1 – 8 | Les femmes trouvent le tombeau vide | 16:6 : Il leur dit: Ne vous épouvantez pas; vous cherchez Jésus de Nazareth, qui a été crucifié; il… | ☐ |
| 14 | 16:9 – 14 | Jésus apparaît après sa résurrection | 16:9 : Jésus, étant ressuscité le matin du premier jour de la semaine, apparut d’abord à Marie de… | ☐ |
| 15 | 16:15 – 18 | Jésus envoie les disciples prêcher | 16:15 : Puis il leur dit: Allez par tout le monde, et prêchez la bonne nouvelle à toute la création. | ☐ |
| 16 | 16:19 – 20 | Jésus est enlevé au ciel | 16:19 : Le Seigneur, après leur avoir parlé, fut enlevé au ciel, et il s’assit à la droite de Dieu. | ☐ |

## 2. Mentions tranchées à la main

Fichier : `data/annotations/Mark/mentions.yaml`. Sur 577 mentions, l'outil hésitait sur 7. Elles ont été décidées à la première relecture.

| Marc | Mot | Désigne | Verset | OK ? |
| --- | --- | --- | --- | --- |
| 1:3 | Seigneur | Dieu | C’est la voix de celui qui crie dans le désert: Préparez le chemin du Seigneur, Aplanissez ses sentiers. | ☐ |
| 1:36 | Simon | Simon Pierre | Simon et ceux qui étaient avec lui se mirent à sa recherche; | ☐ |
| 5:19 | Seigneur | Dieu | Jésus ne le lui permit pas, mais il lui dit: Va dans ta maison, vers les tiens, et raconte-leur tout ce que le Seigneur t’a fait, et comment il a eu pitié de toi. | ☐ |
| 11:3 | Seigneur | Jésus | Si quelqu’un vous dit: Pourquoi faites-vous cela? Répondez: Le Seigneur en a besoin. Et à l’instant il le laissera venir ici. | ☐ |
| 11:9 | Seigneur | Dieu | Ceux qui précédaient et ceux qui suivaient Jésus criaient: Hosanna! Béni soit celui qui vient au nom du Seigneur! | ☐ |
| 12:11 | Seigneur | Dieu | C’est par la volonté du Seigneur qu’elle l’est devenue, Et c’est un prodige à nos yeux? | ☐ |
| 13:20 | Seigneur | Dieu | Et, si le Seigneur n’avait abrégé ces jours, personne ne serait sauvé; mais il les a abrégés, à cause des élus qu’il a choisis. | ☐ |

## 3. Noms portés par plusieurs personnes

C'est là qu'une erreur passerait inaperçue. Vérifier que chaque verset est dans la bonne ligne. Les autres mentions portent un nom qui ne désigne qu'une seule personne ou un seul lieu dans Marc.

| Mot | Désigne | Versets | OK ? |
| --- | --- | --- | --- |
| Seigneur | Dieu (`PERS:dieu`) | 1:3, 5:19, 11:9, 12:11, 12:29, 12:30, 12:36, 13:20 | ☐ |
| Seigneur | Jésus (`PERS:jesus`) | 7:28, 11:3, 12:36, 12:37, 16:19, 16:20 | ☐ |
| Jean | Jean-Baptiste (`PERS:jean-baptiste`) | 1:4, 1:6, 1:9, 1:14, 2:18, 6:16, 6:17, 6:18, 6:19, 6:20, 6:28, 6:29, 11:30, 11:32 | ☐ |
| Jean | Jean, fils de Zébédée (`PERS:jean-apotre`) | 1:19, 1:29, 3:17, 5:37, 9:2, 9:38, 10:35, 10:41, 13:3, 14:33 | ☐ |
| Simon | Simon Pierre (`PERS:simon-pierre`) | 1:16, 1:29, 1:30, 1:36, 3:16, 14:37 | ☐ |
| Simon | Simon le Cananite (`PERS:simon-le-cananite`) | 3:18 | ☐ |
| Simon | Simon, frère de Jésus (`PERS:simon-frere-de-jesus`) | 6:3 | ☐ |
| Simon | Simon le lépreux (`PERS:simon-le-lepreux`) | 14:3 | ☐ |
| Simon | Simon de Cyrène (`PERS:simon-de-cyrene`) | 15:21 | ☐ |
| Jacques | Jacques, fils de Zébédée (`PERS:jacques-fils-de-zebedee`) | 1:19, 1:29, 3:17, 5:37, 9:2, 10:35, 10:41, 13:3, 14:33 | ☐ |
| Jacques | Jacques, fils d’Alphée (`PERS:jacques-fils-dalphee`) | 3:18 | ☐ |
| Jacques | Jacques, frère de Jésus (`PERS:jacques-frere-de-jesus`) | 6:3 | ☐ |
| Jacques | Jacques le mineur (`PERS:jacques-le-mineur`) | 15:40, 16:1 | ☐ |
| Philippe | Philippe (`PERS:philippe-apotre`) | 3:18 | ☐ |
| Philippe | Philippe, frère d’Hérode (`PERS:philippe-frere-dherode`) | 6:17 | ☐ |
| Philippe | Philippe le tétrarque (`PERS:philippe-le-tetrarque`) | 8:27 | ☐ |
| Marie | Marie, mère de Jésus (`PERS:marie-mere-de-jesus`) | 6:3 | ☐ |
| Marie | Marie de Magdala (`PERS:marie-de-magdala`) | 15:40, 15:47, 16:1, 16:9 | ☐ |
| Marie | Marie, mère de Jacques et de Joses (`PERS:marie-mere-de-jacques`) | 15:40, 15:47, 16:1 | ☐ |
| Joses | Joses, frère de Jésus (`PERS:joses-frere-de-jesus`) | 6:3 | ☐ |
| Joses | Joses, fils de Marie (`PERS:joses-fils-de-marie`) | 15:40, 15:47 | ☐ |
