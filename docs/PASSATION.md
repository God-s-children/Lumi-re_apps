# Passation entre développeurs

## 28 décembre 2026 — Djo145 (Dev B) : réponses aux questions d'Elie224 (LUM-228, LUM-114, LUM-148, LUM-111)

**Décidé (branche `lum-228-decisions`, depuis `main`)**
- Q2 : au lancement, Marc et la Genèse, plus chaque livre relu deux fois à ce moment-là. D6 ne change pas (#228).
- Google Play : première version sans comptes ni jeu à plusieurs, 16 ans et plus, « Livres et références ».
- Serveur : le port 22 reste fermé, `deployer.sh` se lance à la main.
- Le message de retour reste une heure au plus (#318).
- `docs/qualite/matrice.md` : Edge réussi, 7 types de questions vus dans les trois autres.

**Reste** : cacher « Jouer ensemble » et retirer le micro dans la version sans serveur.

---

## 27 décembre 2026 — Elie224 (Dev A) : 50 questions de Marc relues, deux défauts corrigés (LUM-094)

**Fait (branche `lum-094-enonces-et-reponses`, à fusionner après #327)**
- 50 questions du générateur 7 relues : 45 justes, 5 à corriger (défauts mineurs, aucun bloquant), toutes les réponses attendues exactes. Détail dans `docs/relecture/lum-094-50-questions-generateur-7.md`.
- « Complétez le verset en tapant **les mots manquants** » quand il y a plusieurs trous. C'est le cas de 295 questions à taper sur 351 dans 120 séries de Marc.
- Plus de « Qui est désigné par… ? » ni de « Vrai ou faux » quand le verset écrit le nom complet autour du mot cité (`fullNameWritten`) : « Jacques, fils de Zébédée », « Simon le lépreux ». Dans Marc, 15 mentions sur 154 sont écartées ; les 120 séries restent complètes.
- Le générateur passe en version 8.

**Reste** : 1:19, 3:17 et 10:35 écrivent « fils de Zébédée » sans coller au nom demandé ; ces questions restent posées, avec un fort indice. Des questions de niveau 10 sont trop faciles, surtout les trous à choix.

---

## 27 décembre 2026 — Elie224 (Dev A) : générateur plus rapide sur les grands livres (LUM-053)

**Fait (branche `lum-053-generateur-rapide`, à fusionner après #324)**
- Le test de performance n'avait qu'un livre d'essai de 40 versets. `grands_livres_perf_test.dart` mesure six vrais livres : avant, Marc, Jérémie et Ézéchiel dépassaient les 300 ms par série (jusqu'à 498 ms) ; après, le pire est de 127 ms. Détail dans `docs/qualite/performances.md`.
- Des calculs répétés sont faits une seule fois (`SamePericope`, `oncePerEntity`, premier mot des fins de versets). Aucune question ne change : 1 494 séries des 66 livres, identiques avant et après. Le générateur reste en version 7.
- `DiscoverySeriesGenerator` garde les trois derniers livres lus : le serveur ne relit plus la base à chaque partie.
- `grands_livres_perf_test.dart` relève ses limites sur un ordinateur ralenti, grâce à un calcul témoin. Dans la CI, elles restent fixes.

**Pour Djo145** : `GenerateurHorsFil` crée un générateur par série, donc l'application ne profite pas de ces livres gardés. Le garder d'une série à l'autre serait surtout utile sur le Web.

**Reste** : la mesure sur le POCO X5 5G (150 ms par série, Q6).

---

## 27 décembre 2026 — Elie224 (Dev A) : versets à deux titres écartés de « De quel épisode ? » (LUM-110)

**Fait (branche `lum-110-versets-a-deux-titres`, à fusionner après #323)**
- Nouveau fichier d'annotation `hors_episode.yaml` (verset et raison, format dans `docs/annotation/format.md`) : ses versets ne servent jamais à « De quel épisode ? » et gardent les autres questions.
- `corpus.sqlite` : colonne `verse_annotations.hors_episode`. `SqlCorpusRepository` lit aussi un corpus sans cette colonne : le corpus 0.2.1 embarqué marche sans changement.
- Exode : 87 versets (listes d'objets du tabernacle, lois répétées, pains sans levain).
- Matthieu : 225 versets. Les raisons citent les titres précisés dans la PR #322.

**Vérifié** : base d'essai avec l'Exode corrigé de #321, 130 séries. Sans la liste, 6 questions d'épisode sur 106 portent sur un verset à deux titres ; avec, aucune, et toujours 106 questions d'épisode. Même essai avec Matthieu corrigé de #322 : 21 sur 102 sans la liste, aucune sur 100 avec.

**Reste** : la colonne entrera dans le jeu à la prochaine version du corpus (`data/VERSION`). Les cinq autres livres n'ont pas encore de liste.

---

## 26 décembre 2026 — Elie224 (Dev A) : deux questions à double réponse corrigées (LUM-110)

**Fait (branche `lum-110-homonymes-et-versets-proches`, à fusionner après #320)**
- Quand un verset donne le même nom à deux personnes (« Marie de Magdala et l'autre Marie »), ce nom ne sert plus à « Qui est désigné par… ? » ni à « Vrai ou faux ». Marc 15:40, 15:47 et 16:1 étaient touchés (`singleReferentMentions`).
- « De quel épisode ? » ne propose plus comme mauvaise réponse un épisode qui contient un verset presque identique (`BookVerseChoices.closeTo`) : plus de la moitié des mots en commun, ou 40 % des mots de quatre lettres ou plus.
- Le générateur reste en version 7, qui n'est pas encore sur `main`.

**Reste** : les textes proches par le sens mais pas par les mots (Exode 13:6 et 12:15). « Dans quel chapitre ? » n'écarte que les textes identiques.

---

## 26 décembre 2026 — Elie224 (Dev A) : nouvel échantillon de questions (LUM-110)

**Fait (branche `lum-110-nouvel-echantillon`, depuis `lum-229-trous-noms-nombres`, #314)**
- Les 920 questions de `docs/relectures/questions/` sont refaites avec le générateur 7. Les anciennes dataient d'un générateur dépassé.
- Un verset dont le texte se répète dans le livre (Marc 4:23 et 7:16) ne sert plus à « quel chapitre ? » ni à « quel épisode ? » : il y avait deux bonnes réponses.
- 70 mots de plus ne sont cachés qu'après un déterminant (« nous avons péché », « une foule armée »).
- Pré-lecture : `docs/relecture/lum-110-prelecture.md`.

**À savoir** : la version du générateur reste 7, à fusionner avec #314 ou juste après, avant toute mise en ligne.

**Reste** : une personne doit classer les 920 questions (colonne `classement`), puis `corpus_tools questions-report`.

---

## 26 décembre 2026 — Elie224 (Dev A) : un trou porte sur un nom ou un nombre (LUM-229, D26)

**Fait (branche `lum-229-trous-noms-nombres`, depuis `lum-229-suite-et-verset-suivant`, #311)** : générateur version 7.
- Un trou ne cache plus que des noms propres, des nombres et 3 799 noms communs (`data/lexiques/noms_communs.txt`, `nombres.txt`). Plus de verbe, de mot courant, ni « Éternel », « Dieu », « Seigneur ».
- Un mot aussi verbe ou adjectif (« * » dans la liste) ne compte qu'après un déterminant.
- Mauvais choix du même type : lieu avec lieu, personne avec personne, rang avec rang.
- `MaskableCategory.number` est nouveau dans `lib/model/` : à relire par les deux (D24). Une application plus ancienne lit ce mot comme un nom commun.

**Mesuré** sur le corpus 0.2.1 : 97 % des versets éligibles ont un mot à cacher, 85 % deux, 68 % trois. Chacun des 398 niveaux garde au moins 10 versets.

**À savoir**
- La règle s'applique à la construction du corpus : il faut une nouvelle version du corpus pour qu'elle arrive aux joueurs.
- Sur 50 trous relus, une dizaine se devinent encore par le sens (« trois jours et trois ____ »), contre environ 34 sur 40 avant. L'objectif de #229 (5 sur 50, tous patrons confondus) reste à mesurer.
- Dans un très petit livre (Jonas), un nom propre après « d’ » manque de bons mauvais choix.

**Reste** : la relecture de la liste par une personne, et la nouvelle version du corpus.

---

## 26 décembre 2026 — Elie224 (Dev A) : la suite du verset et le verset suivant (LUM-229, D26)

**Fait (branche `lum-229-suite-et-verset-suivant`, depuis `main`)** : générateur version 6, en une seule fois comme convenu dans #229.
- Deux patrons de plus, sur les 66 livres : « Comment ce verset se termine-t-il ? » et « Quel verset vient juste après celui-ci ? ». Tous les choix sont des textes exacts du même livre.
- La grille prend les poids de D26. Une série n'a plus qu'une réponse « Jésus » à « Qui… ».
- « Qui a dit… » : pas de question si le nom de celui qui parle se lit dans le verset ou son contexte.
- « Qui est désigné par… » : si le mot est dans le nom de la réponse, un autre choix le contient aussi ; sans homonyme dans le livre, pas de question. Même règle pour le vrai ou faux.
- « Remettre dans l'ordre » : un événement du niveau suffit, la même séquence le complète. Les événements d'un autre niveau vont dans `contextVerseIds` : ils ne deviennent pas « vus », et ni l'écran ni le serveur ne les montrent avant la réponse.
- 45 secondes en partie pour « le verset suivant », 30 pour « la suite du verset ».

**Mesuré** sur les sept livres annotés, deux séries par niveau, avant puis après :
- « Remettre dans l'ordre » : 8 questions, puis 116. Tous les livres en ont.
- « Qui est désigné par… » trahie par le nom : 42 sur 83, puis 0 sur 131.
- Sur les 66 livres, aucune série vide.

**Ordre de mise en ligne** : l'application avec #290 d'abord, puis le serveur avec ces patrons, puis l'application qui les crée.

**Reste** : la première partie de D26 (trous sur les noms et les nombres seulement). Elle demande un travail sur le corpus et une liste relue à la main : une autre PR.

---

## 25 décembre 2026 — Djo145 (Dev B) : la matrice repassée sur `main` (LUM-111)

**Fait (branche `lum-111-matrice-tout-fusionne`, depuis `main`)** : le scénario de LUM-094 joué dans Chromium, Firefox et WebKit, une fois tout fusionné, et une série complète dans chacun des 66 livres (Chromium). Aucune anomalie. Détail : `docs/qualite/matrice.md`.

**Reste (le ticket reste ouvert)** : Edge, Safari, les vrais téléphones et tablettes, et une question « remettre dans l'ordre » dans chaque navigateur.

---

## 26 décembre 2026 — Elie224 (Dev A) : guide de maintenance et fiche Google Play (LUM-132, LUM-114)

**Fait (branche `lum-132-maintenance-et-fiche-play`, depuis `main`)**
- `docs/runbooks/maintenance.md` : publier un corpus, corriger une annotation, ajouter un encouragement, sortir une version, répondre aux messages, liste mensuelle.
- `docs/play/fiche.md` : textes de la fiche, images à faire, réponses proposées pour « Sécurité des données » et la classification. Brouillon : rien n'est saisi dans la Play Console.

**Essayé** : corpus 0.2.2 construit deux fois et embarqué à blanc, puis tout remis en place. Le corpus embarqué ne change pas.

**À décider à deux** : première version sans comptes ni jeu à plusieurs (proposé), âge visé, catégorie.

**Trouvé en écrivant, pas corrigé ici**
- Jeu à plusieurs : Google demande un signalement des joueurs et des messages, et des règles acceptées avant d'écrire. Rien trouvé dans le code.
- `apps/server/bin/server.dart` envoie à Sentry l'erreur entière, qui peut citer une adresse électronique.
- La page `/confidentialite` n'existe pas, et « Signaler un problème » n'a pas de destinataire (LUM-108).

**Reste (les deux tickets restent ouverts)** : l'essai à blanc du guide par Djo145, le domaine et l'adresse de contact, le compte Google Play, l'image de présentation et les captures.

---

## 25 décembre 2026 — Djo145 (Dev B) : brouillon du kit des testeurs (LUM-115)

**Fait (branche `lum-115-kit-testeurs`, depuis `main`)** : `docs/beta/kit-testeurs.md` contient les instructions Android et Web, la liste de tâches, un texte pour chacun des 12 canaux et les questions du formulaire de retour. Rien n'est publié.

**Reste (le ticket reste ouvert)** : la relecture à deux, le formulaire à créer, les quatre liens à remplir (LUM-120, LUM-121), l'AAB signé `v0.9.0` (LUM-105) et l'essai du kit de bout en bout. Relire les règles de chaque communauté le jour de l'envoi.

---

## 26 décembre 2026 — Elie224 (Dev A) : les erreurs du serveur sans leur message (LUM-143)

**Fait (branche `lum-143-erreurs-sentry`, depuis `main`)**
- L'API envoyait à Sentry le message entier d'une erreur. Celui de PostgreSQL peut citer une adresse électronique.
- `apps/server/lib/rapports.dart` ne laisse passer que le type de l'erreur, sa pile et la version, comme le filtre de l'application (LUM-107).

**Vérifié** : `test/rapports_test.dart` lit les octets envoyés ; il échoue sans le filtre.

**À savoir** : dans Sentry, une erreur du serveur n'a plus de texte. On la retrouve par son type et l'endroit du code.

---

## 25 décembre 2026 — Djo145 (Dev B) : le bilan compte les versets dans les grands livres (LUM-173)

**Fait (branche `lum-173-bilan-grands-livres`, depuis `main`)**
- Dans un grand livre, une série complète pouvait donner « 0 % avant cette série, 0 % maintenant » (10 livres sur 66 à la première série). Le bilan dit alors « 10 nouveaux versets vus dans cette série. Vous en avez vu 12 sur 2000. »
- Dès que le pourcentage affiché change, la phrase habituelle revient. Rien ne change pour une révision.
- `SeriesReport` porte trois nombres de plus : `newVerses`, `seenVerses`, `eligibleVerses`. Le calcul de la progression ne change pas.

---

## 26 décembre 2026 — Elie224 (Dev A) : derniers noms du lexique (LUM-022)

**Fait (branche `lum-022-derniers-noms`, depuis `main`)** : les 3 077 noms confrontés au texte des versets, et les 799 mots rejetés relus.
- **Types corrigés** : Adar (un mois) passe de « lieu » à « autre » ; Schuach passe de « personne » à « lieu » (le pays de Bildad, 5 emplois sur 7).
- **Vrais noms rejetés à tort, repris** : Narcisse, Hagab, Ira, Dura, Para, Hébreu.
- « Israélite » reste écarté : le reconnaître exclurait Romains 11:1 du jeu.

**Reste (le ticket reste ouvert)** : la signature du relecteur dans `noms_propres.yaml` (`relecteur`, `date`).

---

## 25 décembre 2026 — Djo145 (Dev B) : notre propre serveur STUN (LUM-172)

**Fait (branche `lum-172-stun`, depuis `main`)**, choix fait à deux dans #292 : pas de serveur de Google
- Service `stun` dans `docker-compose.prod.yml` (coturn, `--stun-only`, UDP 3478). Il ne relaie rien et n'écrit pas les adresses des joueurs.
- Le site reçoit son adresse par la variable GitHub `STUN`. Vide aujourd'hui : rien ne change.

**Essayé** : en local, le serveur rend au client sa vraie adresse. **Reste** : ouvrir le port, le DNS et l'essai entre deux réseaux, quand l'instance existera (`docs/runbooks/serveur.md`).

---

## 26 décembre 2026 — Elie224 (Dev A) : l'export du compte est complet (LUM-147)

**Fait (branche `lum-147-export-complet`, depuis `main`)**
- L'export oubliait le prénom, les demandes de camarades, les comptes bloqués, les parties et les réponses données, alors que la politique de confidentialité promet de les rendre. Ils y sont. Des autres joueurs, il ne donne que le prénom.
- Un export demandé juste après la suppression répond 401, et non plus 500.
- Le test de suppression contrôle **toutes** les tables liées à un compte. Il les trouve dans la base : une table ajoutée plus tard doit y avoir une ligne, sinon il échoue.

**Reste (le ticket reste ouvert)** : l'adresse de contact de la page `/supprimer-compte` (LUM-108), le formulaire « Sécurité des données » (LUM-114) et l'écran de consentement Google en production.

---

## 25 décembre 2026 — Djo145 (Dev B) : suites des relectures d'Elie (LUM-154, LUM-167, LUM-169)

**Fait (branche `lum-154-confidentialite`, depuis `main`)**
- Texte de confidentialité : l'adresse IP est montrée dès qu'un joueur parle, même chez ceux qui ne parlent pas. L'ancien texte laissait croire le contraire.
- Réponse non confirmée : le message dit que, si la première est arrivée, c'est elle qui compte.
- Runbook : le cas d'une suppression notée mais échouée dans la base.

---

## 26 décembre 2026 — Elie224 (Dev A) : le déploiement du serveur peut marcher (LUM-148)

**Fait (branche `lum-148-deploiement`, depuis `main`)** : `server.yml` n'avait jamais tourné, et aurait échoué.
- Les tests installaient Dart sans Flutter, l'image ARM64 était construite sur une machine Intel sans émulateur, et le contrôle final n'attendait pas le démarrage.
- `deployer.sh` met une version en service, vérifie que c'est bien elle qui répond, et remet la précédente sinon. Il sert aussi au retour arrière.
- `essai_deploiement.sh` essaie la vraie pile de production sur une machine ARM64 : démarrage, mise à jour, retour arrière, version cassée, port 5432 fermé. Il tourne à chaque pull request qui touche au déploiement.
- Le guide du serveur donne les secrets à créer et la connexion à `ghcr.io`.

**À trancher à deux** : le port 22 réservé aux deux développeurs (LUM-141) empêche GitHub de se connecter en SSH.

**Reste (le ticket reste ouvert)** : l'instance (LUM-141), le domaine (LUM-108) et un vrai déploiement.

---

## 25 décembre 2026 — Djo145 (Dev B) : une base biblique plus légère (LUM-171)

**Fait (branche `lum-171-corpus-compact`, depuis `main`)**
- `maskable_json` devient une seule liste d'entiers, quatre par mot (`d, f, c, s × 100`). La base passe de 26,2 à 18,1 Mo.
- `SqlCorpusRepository` lit les deux formats : les fixtures et le corpus 0.2.1 embarqué marchent sans changement.

**Vérifié** : corpus construit dans les deux formats, 291 871 mots comparés, aucune différence, ni dans les autres colonnes.

**Reste** : le corpus embarqué n'est pas refait ici. Le gain viendra avec la prochaine version : monter `data/VERSION`, `corpus_tools build --check`, puis `tool/embarquer_corpus.dart`. Les relectures de Marc et du lexique y entreront en même temps.

---

## 26 décembre 2026 — Elie224 (Dev A) : le mot de bienvenue après une absence (ENC-01)

**Fait (branche `lum-083-retour-apres-absence`, depuis `main`)** : la banque avait 5 messages pour un retour après 7 jours, mais aucun écran ne les demandait.
- L'accueil en montre un quand rien n'a été joué depuis 7 jours. Il disparaît dès qu'on joue, ou au bout d'une heure, et ne revient pas avant une nouvelle absence. Une personne qui lit la Bible chaque jour sans jouer ne le voit donc qu'une fois.
- Il n'annonce des versets à réviser que si l'accueil propose la révision (5 versets dus dans un livre).

**Reste** : rien ne s'affiche encore, car toute la banque attend sa relecture (LUM-085).

---

## 25 décembre 2026 — Djo145 (Dev B) : le bouton « Maintenir pour parler » (LUM-154b)

**Fait (branche `lum-154-voix-application`, depuis `main` ; a besoin du serveur de LUM-154a)**
- Sous la discussion écrite : on maintient, on parle, on relâche. 30 secondes au plus. Au clavier : Espace ou Entrée. Au lecteur d'écran : un toucher ouvre, le suivant coupe.
- Le micro n'est ouvert que pendant l'appui. L'autorisation est demandée au premier appui, jamais au lancement.
- Une question qui commence, un joueur qui part ou une coupure du réseau ferment le micro et les liaisons. L'application mise en arrière-plan ferme le micro.
- Micro refusé ou liaison impossible : la phrase prévue remplace le bouton, l'écrit reste. Une liaison impossible se retente à la correction suivante.
- Pas de voix dans une partie ouverte à tous, ni avec un joueur qu'on a bloqué : bloquer pendant la partie coupe la liaison aussitôt (relecture d'Elie).
- Nouvelle dépendance : `flutter_webrtc` (MIT). Le texte de confidentialité dit que la voix va d'un appareil à l'autre et montre l'adresse IP.

**Comment** : `lib/partie/voix.dart` décide (testé avec une doublure), `lib/partie/moteur_webrtc.dart` parle à WebRTC. Chacun ouvre sa propre liaison pour parler : pas de renégociation. La description part avec tous ses chemins, donc le message `candidat` du serveur ne sert pas encore.

**Essayé** : dans Chrome, avec le vrai WebRTC et un micro factice, deux joueurs dans la même page. Le son passe dans les deux sens, relâcher éteint le micro, la question ferme tout. Première liaison : environ 3 secondes ; les suivantes sont immédiates.

**À décider à deux : le serveur STUN.** Sans lui, la voix ne marche qu'entre appareils du même réseau Wi-Fi. L'adresse se donne à la construction (`--dart-define=STUN=stun:…`). Un STUN public et gratuit existe chez Google, mais il verrait l'adresse IP des joueurs ; un petit STUN sur notre serveur l'éviterait.

**Poids** : l'application Android (arm64) passe à 43 Mo, dont 12 Mo pour WebRTC ; environ 25 Mo à télécharger, dont 6 pour WebRTC. La limite est de 50 Mo une fois installée, et la base biblique décompressée (25 Mo) s'y ajoute sur le téléphone : à mesurer sur un appareil (LUM-112).

**Reste** : l'essai entre deux vrais appareils. Le ticket reste ouvert.

---

## 26 décembre 2026 — Elie224 (Dev A) : 26 encouragements corrigés, encore inactifs (LUM-085)

**Fait (branche `lum-085-encouragements-corriges`, depuis `main`)** : 26 messages de `banque.yaml` sont réécrits.
- Faux dans certains cas : « le texte dit bien cela » quand la bonne réponse était « Faux », « tous les versets » alors que le jeu n'en retient qu'une partie, « la fin du livre » alors que les niveaux suivent la difficulté.
- Répétés à l'écran ou en double : chaque palier garde 5 messages différents.
- Maladroits une fois le livre écrit : « Un quart du chemin de l'Évangile selon Marc est franchi. »

**Reste** : la relecture elle-même. Les 107 messages sont toujours inactifs, sans `reviewed_by` ni `reviewed_on`. Le relecteur ne doit pas être l'auteur du message.

---

## 25 décembre 2026 — Djo145 (Dev B) : temps restant et réponse non confirmée (LUM-169)

**Fait (branche `lum-169-temps-restant`, depuis `main`)**
- Pendant une partie, « Il reste 14 s » se voit au-dessus de la question, puis de l'attente. Le serveur envoie la durée restante (`resteMs`) : l'horloge du téléphone ne compte pas.
- Le message `question` dit aussi qui a répondu (`repondu`, sans dire si c'est juste). Un joueur qui revient après avoir répondu voit « Réponse envoyée ».
- Une réponse déjà comptée peut être renvoyée, même après la clôture : ni « trop tard », ni changement de score.
- Sans confirmation au bout de 8 secondes, l'écran le dit et on peut renvoyer.
- Une question arrivée en retard n'efface plus sa correction.

**Compatibilité** : l'ancienne application ignore ces champs. La nouvelle, avec l'ancien serveur, n'affiche pas le temps.

---

## 26 décembre 2026 — Elie224 (Dev A) : Exode, points douteux corrigés (LUM-039)

**Fait (branche `lum-039-exode-relecture`)**
- Le Pharaon d'Exode 1 et 2 s'affiche « Pharaon, dans la jeunesse de Moïse » (Exode et Actes) : « au temps de Moïse » désignait aussi celui de la sortie d'Égypte.
- Les deux tables (31:18) passent de la suite du veau d'or à la fin de celle de l'alliance : elles sont données pendant que le veau est fabriqué.
- L'événement de 34:6 reprend les mots du verset. Six titres de passage sont précisés et 35:30-36:7 est coupé en deux.
- 24 versets sensibles de plus (cœur endurci, premiers-nés, esclavage, punitions).
- Second passage, chapitre par chapitre avec Elie224 : 26 titres précisés de plus (« Dieu décrit… » pour les plans du tabernacle, qui se confondaient avec leur fabrication), 45 versets sensibles de plus (149 en tout) et quatre paroles écartées de « Qui a dit ? » (2:18, 2:20, 11:7, 18:6).

**À savoir** : 87 versets conviennent à deux titres et aucun titre ne le règle (13:6-7 et 12:15-20 sur les pains sans levain, les listes d'objets du tabernacle, les lois répétées en 34:18-26). « De quel épisode ? » y reste ambigu : il faudra pouvoir les écarter de ce type de question.

**Reste** : la première relecture humaine complète, puis la seconde. L'Exode reste hors du corpus. « L'Esprit de Dieu » (31:3, 35:31) reste relié au Saint-Esprit (décision d'Elie224).

---

## 25 décembre 2026 — Djo145 (Dev B) : une rafale de messages ne charge plus la base (LUM-168)

**Fait (branche `lum-168-rafale-presence`, depuis `main`)**, d'après la relecture de #291 par Elie
- Pendant une partie, la présence d'un joueur est notée au plus une fois toutes les 5 secondes. L'application envoie son signal toutes les 20 secondes et l'absence se compte à 60 : rien ne change pour les joueurs.

**Reste** : un message écrit lit encore la base avant sa propre limite de débit. À reprendre après la fusion de #291, qui modifie ces lignes.

---

## 26 décembre 2026 — Elie224 (Dev A) : points douteux de Matthieu corrigés (LUM-039)

**Fait (branche `lum-039-matthieu-relecture`, depuis `main`)**
- « Pierre renie Jésus trois fois » sort de la suite des derniers jours : Luc raconte le reniement avant le sanhédrin, Matthieu après.
- Quatre liens trompeurs sont retirés : « Satan » (16:23, dit à Pierre), « Élie » (11:14 et 17:12, à propos de Jean-Baptiste) et « Christ » (24:5, dit par des séducteurs). Ne pas les remettre si `preannoter` les propose de nouveau.
- Cinq titres de passage sont précisés et 17:9 rejoint « La transfiguration ». 10:6 devient sensible, comme 10:5 et 15:24.
- Second passage, chapitre par chapitre (27 décembre) : 22 titres précisés, parce qu'ils convenaient à un autre passage ou oubliaient une partie du texte ; huit versets sensibles de plus (15:26, 16:23, 21:25, 21:26, 23:32, 26:5, 27:21, 28:14), soit 94.

**Reste** : 225 versets qui conviennent à deux titres sont relevés, mais pas encore dans le dépôt : la règle qui les écarte (`hors_episode.yaml`) est dans la PR #324. Marc 7:27 et 8:33 disent la même chose que 15:26 et 16:23 et ne sont pas sensibles : à revoir. Puis la première relecture humaine de tout le livre, puis la seconde. Matthieu reste hors du corpus. À décider : Marc a le même ordre pour le reniement (il est déjà dans le jeu) et le même lien « Satan » en 8:33. Des versets presque identiques (13:42 et 13:50) gardent deux titres possibles : il faudrait une règle dans le générateur. Autre défaut du générateur, vu au tirage : quand un verset nomme deux personnes du même nom (les deux Marie de 27:61), « Vrai ou faux » peut attendre une mauvaise réponse. Marc 15:40, 15:47 et 16:1 ont le même cas et sont dans le jeu.

---

## 25 décembre 2026 — Djo145 (Dev B) : comptes récents et supprimés après une panne (LUM-167)

**Fait (branche `lum-167-comptes-apres-panne`, depuis `main`)**, les deux points « à régler avant la mise en service » du runbook
- L'identifiant d'un nouveau compte se calcule (HMAC de l'identifiant Google, idée d'Elie). Recréé après une panne, il est le même, et ses appareils le reconnaissent.
- Chaque suppression s'écrit d'abord hors de la base : identifiant interne et date, un fichier par jour, gardés 30 jours. Si l'écriture échoue, le compte n'est pas supprimé et la personne peut réessayer.
- `exploitation/resupprimer.sh` retire ces comptes après une restauration. Un compte recréé depuis reste. La CI le joue.
- La `base` rendue aux appareils dépend maintenant aussi du compte : supprimé puis recréé, ses autres appareils renvoient leurs réponses. L'application ne change pas.

**À la mise en service** : une nouvelle variable obligatoire, `SECRET_COMPTES`, à ranger dans le coffre et à ne jamais changer. Voir `docs/runbooks/serveur.md`.

---

## 27 décembre 2026 — Elie224 (Dev A) : une partie entière jouée à chaque PR (LUM-152)

**Fait (branche `lum-152-partie-entiere`, sur `lum-149-recette-j5`)**
- `integration_test/partie_recette_test.dart` joue dix questions à quatre, avec le vrai corpus et la vraie API. Un joueur utilise la vraie application, les trois autres son client réseau. L'un perd le réseau puis revient, un autre quitte la partie. La CI le lance sans appareil par `test/sync/recette_partie_test.dart`.
- Défaut trouvé par ce test et corrigé : après une question à remettre dans l'ordre, les versets de la correction poussaient les scores sous le bas de l'écran. Les scores sont maintenant au-dessus.
- Le serveur d'essai tire ses parties du vrai corpus, avec trois secondes de correction au lieu de huit. Les outils communs aux deux recettes sont dans `integration_test/outils_recette.dart`.

**Reste (le ticket reste ouvert)** : la même partie à la main, entre un vrai téléphone et un navigateur. L'absence de plus d'une minute et le temps écoulé restent couverts par les tests du serveur seulement.

---

## 27 décembre 2026 — Elie224 (Dev A) : la recette de J5 jouée à chaque PR (LUM-149)

**Fait (branche `lum-149-recette-j5`, depuis `main`)**
- `integration_test/j5_recette_test.dart` joue les cinq étapes du ticket dans la vraie application, contre la vraie API : série hors ligne puis connexion, second appareil, retour, déconnexion, suppression. La CI le lance sans appareil par `test/sync/recette_j5_test.dart`.
- Défaut trouvé par ce test et corrigé : pendant les 15 minutes qui suivent la suppression d'un compte, un second appareil encore connecté recevait une erreur 500 en envoyant ses réponses. Le serveur répond maintenant 401, et l'appareil demande tout de suite de se reconnecter, sans rien perdre.

**Reste (le ticket reste ouvert)** : la recette à la main sur un vrai Android et dans Chrome (liste dans `docs/runbooks/serveur.md`), puis, quand l'instance existera, la première sauvegarde, sa restauration et l'essai de l'alerte.

---

## 25 décembre 2026 — Djo145 (Dev B) : la discussion écrite a une limite avant la base (LUM-170)

**Fait (branche `lum-170-debit-discussion`, depuis `main`)**, suite de la remarque d'Elie sur #291
- Au-delà de 60 messages par minute, refusés compris, le serveur répond « Trop de messages » sans lire la base. La limite visible, 10 messages transmis par minute, ne change pas.

---

## 27 décembre 2026 — Elie224 (Dev A) : ce qui manque pour terminer Marc (LUM-033, LUM-035)

**Fait (branche `lum-033-035-marc-fin`, depuis `main`)**
- `corpus_tools annotations check --livre Mark --termine`, la commande donnée par LUM-033 à LUM-039, n'existait pas : elle prenait `--livre` pour un dossier, ne lisait rien et passait au vert. Elle existe maintenant, et un livre ou un dossier introuvable la fait échouer.
- Un livre `termine` doit porter ses quatre relectures, chacune par deux personnes différentes.
- Pour Marc, elle ne trouve plus que deux manques : la seconde relecture des mentions et celle des événements.

**Pour Djo145** : `docs/relecture/marc-mentions-evenements.md` est la fiche de ces deux relectures (77 libellés, 7 mentions tranchées, 21 lignes de noms portés par plusieurs personnes). Trois libellés y sont signalés.

---

## 25 décembre 2026 — Djo145 (Dev B) : la mise en relation des voix, côté serveur (LUM-154a)

**Fait (branche `lum-154-voix-serveur`, depuis `main`)**
- Le canal direct d'une salle relaie `offre`, `reponse` et `candidat`, chacun au seul joueur visé. L'application envoie `{type, a, donnees}` ; l'autre reçoit `{type, de, donnees}`. `donnees` est l'objet WebRTC, transmis tel quel.
- `voix_finie` (`compteId`) part aux autres quand un joueur quitte ou perd son dernier canal.
- Un refus arrive en `voix_refus` (`erreur`, `message`), à part des refus de la discussion écrite.
- Pendant une question, une nouvelle offre est refusée ; une liaison commencée finit de s'établir. Couper le micro revient à l'application (154b).
- Rien n'est écrit en base ni dans les journaux ; un test cherche dans toutes les tables.

**Choix de sécurité** : une liaison directe montre à chacun l'adresse IP de l'autre. Le serveur ne la relaie donc jamais dans une partie ouverte à tous, ni entre deux joueurs dont l'un a bloqué l'autre. Un joueur bloqué paraît seulement « pas joignable ».

**Reste (154b)** : le bouton « Parler », l'autorisation du micro et l'essai sur deux appareils. Le ticket reste ouvert.

---

## 27 décembre 2026 — Elie224 (Dev A) : Marc, troisième passage à approuver (LUM-036, LUM-110)

**Fait (branche `lum-036-marc-second-passage`, à fusionner après #324)**
- Huit versets sensibles de plus, comme leurs parallèles dans Matthieu : 6:25, 7:11, 7:27, 8:16, 8:33, 13:6, 13:21, 14:44 (56 au total).
- Deux liens trompeurs retirés : « Satan » (8:33, dit à Pierre) et « Élie » (9:13, à propos de Jean-Baptiste).
- Deux titres précisés (3:7-12 et 3:31-35), et 124 versets à deux titres dans `hors_episode.yaml`.

**Vérifié** : 260 séries tirées. Questions d'épisode sur un verset à deux titres : 34 sur 221 avant, aucune sur 224 après.

**Reste** : l'accord de Djo145, premier relecteur des titres et des versets sensibles (lignes ☐ de `docs/relecture/marc-pericopes.md`), et la seconde relecture des noms. Rien ne change dans le jeu avant la prochaine version du corpus. Le reniement de Pierre garde sa place dans la suite des événements : à décider.

---

## 25 décembre 2026 — Djo145 (Dev B) : l'application prête pour les nouveaux patrons (LUM-229, D26)

**Fait (branche `lum-229-application`, depuis `main`)**
- Partie à plusieurs : une question d'un patron inconnu, posée par une version plus récente, se joue avec son mode de réponse au lieu de faire échouer l'écran.
- Import d'une sauvegarde intacte qui contient un patron inconnu : le message demande de mettre l'application à jour, et ne dit plus que le fichier est abîmé.

**Déjà bon, maintenant testé**
- Synchronisation : une réponse à un patron inconnu n'est pas perdue. L'appareil la redemande jusqu'à sa mise à jour. En attendant, elle ne compte pas dans la progression affichée.
- Des versets entiers comme choix se lisent et se touchent sur un petit téléphone, texte à 200 %.

**Ordre de mise en service** (relecture d'Elie : dans une partie, c'est le serveur qui tire les questions)
1. Publier l'application avec #290, et laisser aux joueurs le temps de la mettre à jour.
2. Mettre à jour le serveur avec les nouveaux patrons.
3. Publier l'application qui crée elle-même ces questions. Avant l'étape 2, le serveur refuserait leurs réponses ; elles resteraient sur l'appareil et repartiraient à une ouverture suivante.

---

## 27 décembre 2026 — Elie224 (Dev A) : Genèse, titres précisés et versets à deux titres (LUM-038, LUM-110)

**Fait (branche `lum-038-genese-deux-titres`, à fusionner après #324)**
- Neuf titres précisés, parce qu'ils convenaient à d'autres passages : 2:4-17, 10:1-32, 13:14-18, 20:1-18, 26:1-11, 38:1-11, 39:1-6, 39:20-23, 41:37-46.
- Quatre versets sensibles de plus : 18:15, 42:16, 47:19, 47:25 (73 au total).
- 267 versets à deux titres dans `hors_episode.yaml`.

**Vérifié** : base d'essai avec la Genèse, 130 séries. Questions d'épisode sur un verset à deux titres : 9 sur 108 avant, aucune sur 110 après.

**À savoir** : la première relecture (Elie224) a été signée avant ces changements. La Genèse reste hors du corpus (`dans_le_corpus: false`).

**Reste** : la seconde relecture, à faire sur cette version. Avant d'ajouter la Genèse au jeu, mesurer sur un téléphone la préparation d'une série : environ 0,4 s sur l'ordinateur, contre 0,15 s pour Marc.

---

## 25 décembre 2026 — Djo145 (Dev B) : dire que le compte est déconnecté (LUM-166)

**Fait (branche `lum-166-session-perdue`, depuis `main`)**
- `SessionCompte.aReconnecter` : le serveur a fermé la session (jeton expiré ou révoqué, sauvegarde restaurée), sans que le joueur l'ait demandé.
- Sur l'accueil, un bandeau le dit et mène à l'écran Compte. « Plus tard » le ferme jusqu'au prochain démarrage ou à la prochaine coupure.
- L'écran Compte explique pourquoi se reconnecter, au même compte.
- Rien pour quelqu'un qui n'a jamais eu de compte, ni après une déconnexion choisie.

**Vérifié** : `bandeau_reconnexion_test.dart` (refus du serveur, « Plus tard », déconnexion choisie, petit téléphone à 200 %, jour et nuit).

---

## 24 décembre 2026 — Djo145 (Dev B) : tout renvoyer après une restauration (LUM-165)

**Fait (branche `lum-165-base-restauree`)**
- Le serveur donne `base` avec chaque page d'événements : un résumé du numéro d'installation de PostgreSQL et de celui de la base. Il change dès qu'on restaure dans une base neuve, sans rien à régler ni à retenir.
- L'appareil retient cette valeur. Si elle change, il oublie ce qu'il croyait envoyé, remet son curseur à zéro et renvoie tout. Le serveur ignore ce qu'il a déjà.
- Un appareil d'avant ce ticket retient la première valeur vue, sans rien renvoyer.

**À savoir** : le jeton de connexion change à chaque renouvellement. Un appareil dont le jeton a été renouvelé depuis la sauvegarde passe à « Non connecté » et n'envoie rien avant que le joueur se reconnecte (essayé par Elie224). Rien n'est perdu sur l'appareil. Le guide du serveur le dit.

**Vérifié** : `evenements_test.dart` (une vraie seconde base PostgreSQL), `deux_appareils_test.dart` (restauration, numéros remontés par un autre appareil, coupure pendant le renvoi), parcours de bout en bout contre l'API.

**Reste, avant la mise en service** (noté dans `docs/runbooks/serveur.md`)
- Savoir quels comptes ont été supprimés depuis la sauvegarde.
- Un compte créé depuis la sauvegarde revient avec un autre identifiant : son appareil croit à un autre compte. Piste d'Elie224 : calculer l'identifiant à partir du compte Google et d'un secret du serveur.
- Un message visible pour demander de se reconnecter : « Non connecté » ne s'affiche que dans Compte et Paramètres.
## 24 décembre 2026 — Elie224 (Dev A) : mots de savoir dans les versets à trou (LUM-229, première partie)

**Fait (branche `lum-229-mots-de-savoir`, `main` fusionné)**
- Un trou ne porte plus sur un mot écrit ailleurs dans le verset ou le contexte affiché, ni sur un mot banal (« dit », « fait », « ô »…), ni sur une forme élidée.
- Les mauvais choix s'accordent avec le mot à gauche (élision, singulier ou pluriel) et ne répètent pas un mot. Si la catégorie en offre trop peu (« l'Éternel »), ils sont complétés par une autre, de même casse initiale.
- Les formes normalisées ne sont calculées qu'une fois par série : préparation environ deux fois plus rapide que sur `main` pour les Psaumes, la Genèse et Marc, au niveau 1 (sur un PC).
- Générateur en version 5, questions de référence refaites. `tool/echantillon_quiz.dart` écrit l'échantillon à trou de tout le corpus.

**Vérifié** : 12 098 questions à trou sur le corpus 0.2.1, avant et après. Défauts mesurés à 0, autant de questions par patron, aucun niveau sans série. `mots_de_savoir_test.dart`.

**Reste (le ticket reste ouvert)**
- Des verbes sont encore masqués ou proposés : le corpus ne dit pas la nature d'un mot.
- D26 à décider ensemble : suite du verset, verset suivant, répartition des patrons.
- « Qui a dit » : nom visible dans le verset, et trop de réponses « Jésus ».

---

## 24 décembre 2026 — Djo145 (Dev B) : discussion écrite d'une salle (LUM-153)

**Fait (branche `lum-153-discussion`, depuis `main`)**
- Serveur : `{"type": "message", "texte": "…"}` sur le canal direct. Relayé aux joueurs de la salle avec le prénom ; refusé s'il est vide, fait plus de 200 caractères, est le onzième en une minute, ou si une question est ouverte. Le refus ne part qu'à celui qui écrit.
- Rien n'est gardé : ni table, ni mémoire, ni journal. Il n'y a donc rien à effacer à la fin, ni à exporter.
- `nettoyerMessage` (domaine) : une seule ligne, sans caractères invisibles ni marques qui retournent le texte.
- Application : `lib/ui/partie/discussion.dart`, toujours en bas de l'écran, dans la salle d'attente, entre deux questions et sous le classement. Pendant une question, le champ est fermé avec « La discussion reprend après la correction. ». Un texte commencé, refusé ou perdu reste dans le champ.
- Politique de confidentialité : une phrase sur les messages.

**À savoir**
- La correction dure maintenant 8 secondes au lieu de 3 (choix d'Elie224), pour la lire et pour écrire.
- Un joueur bloqué pendant que les deux sont encore dans la salle ne reçoit plus les messages de l'autre, et inversement. Rien ne le lui dit.
- **Parties ouvertes à tous (LUM-161)** : pas de discussion avec des inconnus (accord avec Elie224 dans #265). L'écran la cache si la salle est `libre`, et le serveur la refuse (`fermee`).

**Vérifié** : `messages_partie_test.dart` (vrais canaux WebSocket et PostgreSQL), `discussion_branchee_test.dart` (envoi, refus, silence du serveur, partie ouverte), `discussion_partie_test.dart` (petit téléphone, clavier ouvert, texte à 200 %, jour et nuit).

**Reste** : un essai entre deux vrais appareils, quand le serveur sera déployé.

---

## 24 décembre 2026 — Djo145 (Dev B) : boutons muets au clavier (LUM-164)

**Fait (branche `lum-164-clavier-muet`, depuis `main`)**
- « Nouvelle série », les livres de la table de la Bible, le titre d'un chapitre et la grille des chapitres annoncent maintenant leur focus au lecteur d'écran. Leurs libellés n'ont pas changé.
- Sur grand écran, la table des livres se lit colonne par colonne (Genèse, Exode…), et non plus en zigzag.
- `test/ui/accessibilite_test.dart` : sur chaque écran, un bouton touchable doit pouvoir annoncer son focus.

**À savoir** : ne pas poser `Semantics(excludeSemantics: true)` autour d'un bouton, cela cache aussi son focus. Mettre `semanticsLabel` sur le texte, ou `ExcludeSemantics` sur le contenu du bouton.

---

## 24 décembre 2026 — Djo145 (Dev B) : matrice de navigateurs (LUM-111, première partie)

**Fait (branche `lum-111-matrice`, depuis `main`)**
- `docs/qualite/matrice.md` : parcours complet dans Chrome (trois tailles), Firefox et WebKit, et une série commencée dans chacun des 66 livres.
- Une anomalie trouvée : Firefox ne démarrait pas (#267, corrigé dans #268).

**Reste** : Edge, Safari (Mac et iPhone) et les trois appareils Android, à passer sur de vrais appareils. Le ticket reste ouvert.

---

## 24 décembre 2026 — Djo145 (Dev B) : parties ouvertes à tous (LUM-161)

**Fait (branche `lum-161-salon-ouvert`, depuis `main`)**
- En créant une partie, l'hôte peut l'ouvrir à tous. Elle apparaît dans « Jouer ensemble », et on la rejoint sans code. Par défaut, une partie reste privée.
- Serveur : migration `004_salles_libres.sql` (colonne `libre`), `libre` dans `POST /v1/parties`, et `GET /v1/parties/libres`. La liste montre 20 parties au plus, sans aucun prénom, et seulement celles qui attendent encore quelqu'un et dont l'hôte est connecté.
- Le serveur vérifie toutes les 30 s que chaque canal répond : un téléphone qui perd le réseau ne compte plus comme présent.
- « Jouer ensemble », la création et l'attente expliquent maintenant ce qu'il faut faire.
- La politique de confidentialité dit que le prénom est montré aux joueurs de la même partie.

**À décider avec Elie224** : l'epic #207 avait écarté le jeu avec des inconnus, faute de modération. Ces parties n'ont ni écrit ni voix ; LUM-153 et LUM-154 devront les laisser fermés quand `libre` est vrai.

**Vérifié** : `parties_salon_test.dart` avec PostgreSQL, `salon_partie_test.dart`, suites du serveur et de l'application, analyse, écrans regardés sur téléphone, sur ordinateur et en mode nuit. **Reste** : un essai à deux appareils, quand le serveur sera déployé et la connexion Google prête.

---

## 24 décembre 2026 — Djo145 (Dev B) : camarades, blocage et invitations (LUM-155)

**Fait (branche `lum-155-camarades`, depuis `main`)**
- Serveur : migration `005_camarades.sql` (`liens`, `blocages`, `invitations`), routes dans `lib/api/camarades.dart`, requêtes dans `lib/db/camarades.dart`. Un blocage efface le lien et les invitations, et interdit la même salle dans les deux sens. L'export donne les prénoms des camarades. Supprimer le compte efface tout.
- Le journal du serveur masque aussi l'identifiant du compte dans l'adresse.
- Application : proposer ou bloquer sous le classement ; accepter, refuser, retirer, bloquer et débloquer dans le compte ; inviter ses camarades depuis la salle d'attente ; les invitations reçues en haut de « Jouer ensemble », relues toutes les 30 s.

**Trois écarts avec le ticket**
- Les blocages ont leur propre table, une ligne par sens : si chacun bloque l'autre, lever l'un ne lève pas l'autre.
- On invite depuis la salle d'attente, et non en choisissant les camarades avant de créer la partie.
- Une invitation disparaît dès que la salle n'attend plus ou que son code expire (30 minutes), et non au bout de 24 h : elle ne mènerait nulle part.

**À savoir** : la migration porte le numéro 005 parce que #265 prend le 004. L'ordre de fusion n'a pas d'importance, chaque numéro manquant est appliqué. Une fois #265 fusionnée, la liste des parties ouvertes devra cacher celles d'un joueur bloqué ; en attendant, l'entrée est refusée.

**Vérifié** : `camarades_test.dart` (serveur avec PostgreSQL, et application), suites du serveur et de l'application, analyse, écrans regardés de jour et de nuit. **Reste** : un essai à deux appareils, quand le serveur sera déployé.

---

## 24 décembre 2026 — Djo145 (Dev B) : écrans plus simples (LUM-162)

**Fait (branche `interface-relecture`, depuis `main`)**
- Accueil : « Choisir un livre » devient « Faire un quiz ». La référence du psaume est plus lisible.
- Liste des livres : « Jouer ensemble » est un vrai bouton en haut ; la barre de progression n'apparaît que pour un livre commencé.
- Écran d'un livre : les niveaux verrouillés forment une liste courte, et la façon de les ouvrir n'est dite qu'une fois. Le retour mène à la liste des livres.
- Fonctions que personne n'appelait, retirées : `accueilBienvenue`, `compterJetonsActifs`, `blankBudget`, `withinSeriesBudget`, `withinQuestionBudget`, `requiresTierB`, `LiveJournal.reload`, `unansweredQuestions`.

**Pour Elie224** : cinq de ces fonctions étaient dans `packages/domain` et une dans `apps/server`. Si tu comptais t'en servir, dis-le et je les remets.

**Vérifié** : suite de l'application, analyse, écrans regardés sur téléphone, sur ordinateur et en mode nuit. **Reste** : un essai sur un vrai téléphone.

---

## 24 décembre 2026 — Djo145 (Dev B) : résumés en vidéo (LUM-160)

**Fait (branche `lum-160-videos`, depuis `main`)**
- Une fenêtre joue le résumé animé du livre : depuis la page d'un chapitre (la vidéo qui raconte ce chapitre), depuis l'écran du quiz d'un livre, et depuis la table des livres pour l'Ancien Testament, le Nouveau et toute la Bible.
- `lib/video/videos_bible.dart` : 74 vidéos de « BibleProject - Français ». Les 66 livres sont couverts, chaque chapitre a une vidéo et une seule.
- Sur le Web, le lecteur de YouTube s'affiche dans la fenêtre. Firefox et Safari ne le permettent pas avec l'isolation du site (COEP) : la vidéo s'ouvre dans un onglet. Sur Android, elle s'ouvre dans le navigateur intégré.

**À savoir**
- Rien n'est demandé à YouTube avant « Regarder ». La politique de confidentialité le dit.
- Conditions de BibleProject (bibleproject.com/terms) : intégrer est permis à une application gratuite ; copier ou modifier la vidéo ne l'est pas. Son nom et le lien vers son site doivent rester près de la vidéo.
- Ces résumés sont une explication, pas le texte de la Bible : la fenêtre le dit.

**Vérifié** : `test/ui/video_test.dart` ; lecture réelle dans Chrome avec COOP et COEP. **Reste** : un essai sur un vrai téléphone, et l'accord d'Elie224 sur le contenu des vidéos.

---

## 23 décembre 2026 — Djo145 (Dev B) : clés de Google (LUM-140, partie serveur)

**Fait (branche `lum-140-cles-google`, depuis `main`)**
- `lib/auth/cles_google.dart` : le serveur lit les clés publiées par Google et les garde le temps indiqué. `GOOGLE_CERTS_PEM`, une clé collée à la main, disparaît : elle aurait cessé de marcher au premier changement de clé.
- Clés illisibles : 503 au lieu d'un refus, ou les clés déjà lues si on en a. Seul RS256 est accepté.
- `docs/runbooks/connexion_google.md` : créer le projet Google Cloud, pas à pas.

**À savoir** : `VerificateurGoogle.verifier` est maintenant asynchrone. Le retour de Google sur le Web est choisi avec Elie224 (`response_type=id_token`, trois conditions) : voir D19, qui reste à valider sur un aperçu Cloudflare.

**Vérifié** : tests du serveur ; les clés réelles de Google sont bien lues. Aucun vrai jeton n'a été essayé.

**Reste** : le projet Google Cloud, puis la fenêtre de connexion sur Android et sur le Web.

---

## 23 décembre 2026 — Djo145 (Dev B) : sauvegardes du serveur (LUM-149, première partie)

**Fait (branche `lum-149-sauvegardes`, depuis `main`)**
- `apps/server/exploitation/sauvegarder.sh` : sauvegarde chiffrée, copiée hors du serveur et contrôlée, 30 jours gardés, alerte si elle échoue ou si le disque dépasse 80 %.
- `verifier_restauration.sh` : restaure dans un PostgreSQL jetable et compare le nombre de comptes et d'événements.
- `essai.sh` : les deux à la suite, avec une vieille sauvegarde à purger, une base absente et une archive abîmée. La CI le lance.
- `docs/runbooks/serveur.md` : mise en place, restauration, panne, surveillance, changement des secrets. `docs/runbooks/restaurations.md` attend le premier procès-verbal.
- Déploiement (`server.yml`) : `API_TAG` ne valait que pour `pull`, donc `up -d` n'avait pas d'étiquette. Il est maintenant écrit dans `.env`, et un redémarrage à la main garde la bonne version.

**Vérifié** : `essai.sh` sur la base de développement.

**Reste**
- Tout ce qui demande le serveur : stockage, tâche quotidienne, alerte reçue, première vraie restauration, recette de J5.
- Après une restauration, les réponses envoyées depuis la sauvegarde manquent au serveur, et les appareils ne les renvoient pas : ils les croient synchronisées. À décider ensemble, par exemple en redemandant tout si le serveur annonce un numéro plus petit que celui de l'appareil.

---

## 23 décembre 2026 — Djo145 (Dev B) : relecture de la partie (LUM-152)

**Fait (branche `lum-152-corrections`, depuis `main`)** — #254 était déjà fusionnée, voici ce que la relecture a trouvé.
- Un joueur qui avait attendu plus de 60 s dans la salle était marqué absent dès la première question, sans retour possible. L'absence se compte maintenant à partir du début de la partie.
- Une réponse envoyée trop tard, ou sans réseau, ouvrait l'écran d'erreur de toute l'application. Un message le dit, et on peut renvoyer.
- Une coupure du canal direct ouvrait aussi cet écran. Elle est reprise après 1, 2, 4… 32 secondes au plus. Avant, un canal bloqué relançait sans arrêt, et une panne de réseau arrêtait les reprises.
- Web : le salon passe par le client HTTP de l'application, qui joint le cookie. Sans lui, rafraîchir le jeton échouait et déconnectait la personne.
- Serveur : une erreur de base pendant la veille des parties, ou un message de présence, arrêtait toute l'API. Elle est signalée, et la veille reprend. Si la connexion à PostgreSQL est perdue, l'API s'arrête et Docker la relance.
- Image Docker : `dart compile exe` refuse SQLite, ajouté pour les parties. L'image ne se construisait plus. Elle passe par `dart build cli`, et la CI la construit et la démarre à chaque pull request.
- Relecture d'Elie : une partie abîmée ne bloque plus la veille des autres, et son erreur est signalée une seule fois. Après une coupure, seules `annulee`, `code_inconnu` et `interdit` arrêtent les reprises. Quitter l'écran pendant le chargement des versets n'ouvre plus de canal.

**Vérifié** : une partie commencée dans l'image de production (256 Mo permis, 89 utilisés), tests du serveur, `test/ui/partie_branchee_test.dart`, suite de l'application, analyse.

**Reste** : l'écran ne montre pas le temps qui reste (20 s pour un choix), alors que le serveur l'envoie dans `finLe` et `tempsMs`.

---

## 24 décembre 2026 — Djo145 (Dev B) : Firefox ne démarrait pas (LUM-163)

**Fait (branche `lum-163-demarrage-firefox`, depuis `main`)**
- `lib/data/open_data_layer_web.dart` : l'application n'attend plus que 500 ms la réponse à la demande de stockage persistant. Firefox pose la question à la personne et ne répond qu'après elle : Lumière restait sur « Préparation des versets… ».

**À savoir** : sans réponse, le réglage est « inconnu » et le bandeau « stockage non persistant » ne s'affiche pas. Au démarrage suivant, Firefox répond aussitôt si la personne a choisi entre-temps.

---

## 22 décembre 2026 — Djo145 (Dev B) : connexion et changement de compte (LUM-146)

**Fait (branche `lum-146-connexion`, depuis `main`)**
- `lib/sync/connexion_compte.dart` : se connecter à partir d'un jeton Google, changer de compte, se déconnecter, supprimer le compte. L'écran Compte y est branché.
- Première connexion : tout le journal part, celui du compte arrive, et l'écran annonce le nombre de réponses ajoutées.
- L'appareil retient à quel compte appartient sa progression, même après une déconnexion ou un redémarrage. Un autre compte est refusé : rien n'est envoyé ni reçu. On peut annuler, ou effacer l'appareil après deux confirmations.
- « Oublier la progression » vide maintenant vraiment le journal, les séries et la place dans la Bible. Avant, l'application tente un dernier envoi et prévient s'il reste des réponses qui seraient perdues.
- Compte supprimé : la progression reste sur l'appareil et pourra partir vers un nouveau compte.
- Web : les requêtes joignent le cookie de rafraîchissement ; sans lui, la session aurait fini au bout de 15 minutes.
- `lib/sync/synchroniseur.dart` : le passage de synchronisation, sorti du pilote. Un seul à la fois ; ce qui arrive après une déconnexion n'est pas écrit.

**À savoir**
- Le journal reste en ajout seul (D2) : `DataLayer.effacerProgression` vide tout l'appareil, et aucun événement ne peut être modifié ou retiré seul.
- Un compte supprimé puis recréé avec la même adresse Google est un autre compte pour le serveur. Un second appareil, resté lié à l'ancien, sera donc refusé tant qu'il n'est pas effacé : exporter une sauvegarde avant.

**Vérifié** : `test/sync/compte_parcours_test.dart` (parcours contre une API en mémoire et, dans la CI, contre la vraie API avec PostgreSQL), `test/ui/compte_branche_test.dart`, suite de l'application, analyse.

**Reste** : la fenêtre de Google elle-même (`jetonGoogleProvider`), qui attend le projet Google Cloud (LUM-140), puis un essai sur Android et dans un navigateur ; le lien vers la politique de confidentialité, une fois celle-ci publiée. Le bouton dit d'ici là que la connexion n'est pas prête.

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-152, partie, scores et gagnant

**Fait (branche `cursor/lum-152-partie-4106`, depuis `main`)**
- Migration `003_partie.sql` : questions de la salle, réponses, score, présence (`vu_le`, `absent`, `parti`), phase de la question.
- Au passage `enCours`, le serveur tire 10 questions et les garde avec leur clé. Les joueurs reçoivent `QuestionPublique`, le temps imparti et les scores. `POST /v1/parties/{code}/reponse` corrige avec le validateur, compte 0 ou 1, ignore une seconde réponse, refuse un absent.
- La question se clôt quand chaque présent a répondu, ou quand le temps est écoulé. Alors seulement partent la réponse attendue, les versets, juste ou raté, et le score. Après la dixième clôture, la salle passe `terminee` et le classement est envoyé.
- Un silence de 60 s marque l'absence. Un retour avant 60 s reprend la question en cours. La correction n'écrit rien dans le journal du livre.
- Écran : la question du jeu seul, « Réponse envoyée » sans la clé, le bandeau à la clôture, le rang et le score sur 10, « Retour aux livres ». Seul ou salle annulée : le texte le dit et propose de quitter.

**À savoir** : le serveur lit `corpus.sqlite` ou l'archive `corpus.sqlite.gz`. Sans corpus, une salle ne peut pas démarrer. L'écran envoie un message toutes les 20 s pour rester présent.

**Vérifié** : `apps/server/test/api/parties_jeu_test.dart` et `apps/mobile/test/ui/partie_test.dart`.

**Reste** : le scénario téléphone + navigateur, dès que l'API est déployée et que `API_BASE` est renseigné. LUM-153, LUM-154 et LUM-155 suivent. Le ticket reste ouvert.

---

## 22 décembre 2026 — Djo145 (Dev B) : synchronisation plus fiable (LUM-145)

**Fait (branche `lum-145-synchro-fiable`, partie de `main`)**
- Jetons : la synchronisation et l'écran Compte partagent le même rafraîchissement. Deux demandes en même temps avec le même jeton faisaient révoquer la session par le serveur.
- Session refusée (401) : l'application se dit « Non connecté », mais garde le compte, la file d'envoi et sa place dans la réception. Serveur en panne : la session reste ouverte et l'essai suivant attend son délai.
- Un événement refusé pour son contenu (400 ou 413) ne bloque plus les autres. L'application retire ceux que le serveur nomme dans `idsRefuses` (#250) ; s'il n'en nomme aucun, elle coupe le lot en deux jusqu'à isoler le mauvais, avec 60 refus au plus par passage. L'événement reste à envoyer et repart à la prochaine ouverture.
- Un événement reçu d'une version plus récente de l'application ne bloque plus la réception. Il est redemandé à chaque passage, donc enregistré une fois l'application à jour (`lib/sync/journal_a_envoyer.dart`).

**À savoir** : le découpage reste utile pour un `event_id` qui n'est pas un UUID (sauvegarde importée) et pour un corps trop gros (413) : le serveur ne nomme alors personne.

- Test de bout en bout : `apps/mobile/test/sync/sync_bout_en_bout_test.dart` fait converger deux appareils simulés contre la vraie API (`apps/server/test/serveur_essai.dart`) et PostgreSQL. La CI le lance avec les tests du serveur ; sans `API_ESSAI`, il est passé.

**Vérifié** : `test/sync`, bout en bout, suite de l'application et analyse.

**Reste** : essayer sur de vrais appareils, une fois la connexion Google configurée (LUM-140).

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-151, salon de partie

**Fait (branche `cursor/lum-151-salon-4106`, depuis `main`)**
- Migration `002_parties.sql` : prénom Google sur le compte, tables `salles`, `salle_joueurs` et `salle_creations`.
- API : créer une salle (2, 3 ou 4 places), rejoindre, quitter, baisser les places, lire l'état, WebSocket `/v1/parties/{code}`. Le code a 6 caractères de l'alphabet sans 0, O, 1 ni I. Une salle non démarrée expire après 30 minutes. 10 créations par heure et par compte.
- `data/capacite_parties.json` dit quels niveaux ont assez de versets pour 10 questions. Sinon la création répond `livre_insuffisant` et n'écrit rien.
- Le nom montré est le prénom Google, ou « Joueur ». Le courriel n'est ni dans les réponses ni dans le journal : le code est remplacé par `*` dans le journal.
- Écrans : « Jouer ensemble » depuis la liste des livres, création, attente, rejoindre. Sans compte, y compris par l'adresse directe, le texte demande de se connecter et le lien mène au compte. Un invité peut quitter tant que la salle attend. Une erreur de lecture n'affiche pas « partie annulée ».
- Rejoindre, quitter et baisser les places verrouillent la salle. Deux arrivées simultanées ne prennent pas la même dernière place. Le jeton du WebSocket part dans le premier message, pas dans l'adresse. Un départ ferme le canal de ce joueur. Un 401 rafraîchit le jeton d'accès.

**À savoir** : quand le dernier joueur attendu arrive, ou quand l'hôte baisse les places jusqu'aux présents, la salle passe `enCours`. Le déroulement de la partie est LUM-152.

**Vérifié** : `apps/server/test/api/parties_salon_test.dart` et `apps/mobile/test/ui/salon_partie_test.dart`.

**Reste** : LUM-152, la partie elle-même. Relancer `dart run tool/capacite_parties.dart` dans `apps/server` si le corpus change.

---

## 22 décembre 2026 — Elie224 (Dev A) : lieu proposé à côté d’une filiation (#246)

**Fait (branche `cursor/lum-246-lieu-filiation-4106`, depuis `main`)**
- `preannoter` baisse à 0,5 la confiance d’un `LIEU:` quand « fils de », « fille de », « père de », « mère de », « femme de », « frère de » ou « engendra » est juste avant ou juste après la forme. La mention entre alors dans `a_verifier`.
- Genèse 12:6, Sichem la ville, garde sa confiance. Genèse 41:52 dit « le nom d’Éphraïm » : aucune de ces formules n’y touche la forme, la confiance reste 1. Genèse 50:23, « les fils d’Éphraïm », est le cas que la règle attrape.

**À savoir** : la règle ne change pas l’entité proposée. Elle ne relit pas les mentions déjà `valide` ou `corrige`. Les annotations de la Genèse sont sur `main` depuis LUM-038.

**Vérifié** : `dart format`, `dart analyze`, et les tests de `packages/corpus_tools`. Sur les mentions actuelles de la Genèse : 0 mention sous 0,9 avant la règle, 2 après. Les deux sont Édom en 36:9 et 36:43, encore `LIEU:edom`. Sidon en 10:15 et Séir en 36:20 et 36:21 sont des personnes, donc la règle ne les baisse plus.

**Reste** : relecture humaine des mentions signalées, livre par livre, quand les annotations existent.

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-038, pré-annotation de la Genèse

**Fait (branche `cursor/lum-038-genese-4106`, depuis `main`)**
- `data/annotations/Gen/` : entités et mentions proposées. Le livre reste `en_cours` : aucune mention n’est relue.
- Règles dans `data/regles/regles_preannotation.yaml` : Abram et Abraham, Saraï et Sara, Jacob et Israël, les Lémec, les Hénoc, les deux Nachor.
- La Segond écrit **Lémec**, pas Lamech. Le texte nomme aussi deux autres Hénoc (Genèse 25:4 et 46:9).
- Après la relecture de Djo145 : les homonymes qu’une seule entité écrasait sont séparés. Éphraïm est le fils de Joseph. Sichem, Canaan, Mamré, Madian, Moab, Havila, Dan, Cusch et Béla distinguent la personne et le lieu. Ada, Basmath, Hadad, Jobab, Séba, Uts, Zérach, Aram, Dedan, Ana et Hetsron ont une entité par personne.
- L’apostrophe des identifiants est un tiret : `ada-femme-d-esau`, `nachor-frere-d-abram`, et les six autres du même type.
- Après la règle « fils de » / « engendra » : Sidon en 10:15 est le fils de Canaan, `PERS:sidon` ; la ville reste `LIEU:sidon` en 10:19 et 49:13. Séir en 36:20 et 36:21 est le Horien, `PERS:seir` ; la montagne reste `LIEU:seir`. Édom en 36:9 et 36:43 (« père d’Édom », « chefs d’Édom ») reste `LIEU:edom` tant que le choix personne, peuple ou lieu n’est pas tranché.

**À savoir** : les mentions `propose` n’entrent pas dans le corpus. `palier_b` de la Genèse reste à 0 tant qu’aucune mention n’est validée. Genèse 19:18, « Seigneur » dit par Lot aux visiteurs, est proposé comme Dieu : à corriger à la relecture. En 14:13, une seule mention de Mamré : « chênes de Mamré, l’Amoréen », proposée comme la personne.

**Vérifié** : `corpus_tools preannoter Gen` (2987 mentions, aucune forme sans entité, toutes à 0,9 ou plus) ; `annotations check` ; `preannotation_genese_test.dart`.

**Reste** : relecture des mentions, puis locuteurs, événements, péricopes et versets sensibles, comme pour Marc.

---

## 22 décembre 2026 — Djo145 (Dev B) : LUM-107, rapports de plantage

**Fait (branche `lum-107-rapports-plantage`, partie de `main`)**
- `lib/crash/` : les erreurs non rattrapées partent à Sentry, Android et Web. Le rapport est **recopié champ par champ** (`filtre_rapports.dart`) : type de l'erreur, trace, version, système, navigateur. Jamais le message de l'erreur, qui peut citer une réponse.
- Interrupteur « Envoyer les rapports de plantage » dans les paramètres, activé par défaut, relu à chaque envoi. Dix rapports au plus par ouverture.
- « Provoquer une erreur », dans les outils de test.
- **Sans `SENTRY_DSN` à la compilation, rien ne démarre** et l'interrupteur n'apparaît pas : c'est le cas aujourd'hui.

- Web : une erreur immédiate, sur un bouton touché **avec un lecteur d'écran**, n'affichait ni la page d'erreur ni rien d'autre. Corrigé dans `installerGestionErreurs`.

**À relire, Elie224** : le paquet est `sentry` et non `sentry_flutter` comme dans le ticket ; les raisons et ce qu'on perd sont dans `docs/decisions/Q01-rapports-de-plantage.md`.

**À savoir** : la permission `INTERNET` manquait à la version Android publiée ; le compte et la synchronisation n'y auraient pas marché non plus.

**Reste, avec un compte Sentry** (`docs/runbooks/rapports_plantage.md`) : le secret `SENTRY_DSN`, la règle d'alerte, l'envoi des *source maps* et des symboles, et les trois rapports à vérifier sur Android et sur le Web. LUM-105 passera les deux `--dart-define` dans `release.yml` ; LUM-114 déclare Sentry dans la politique complète.

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-084, banque d'encouragements

**Fait (branche `cursor/lum-084-encouragements-4106`, depuis `main`)**
- `data/encouragements/banque.yaml` : 15 messages pour une question juste, 15 pour une question fausse, 16 pour une série validée, 15 pour une série non validée ; 5 par palier de couverture (10, 25, 50, 75, 100) ; 5 pour le niveau ouvert, le niveau terminé, la révision terminée et le retour après une absence. Tous restent des brouillons inactifs.
- Après la relecture de Djo145 : « ci-dessus » sous la correction, formes du livre avec leur article, palier écrit sans `{pourcentage}`, sans-faute séparé du presque sans faute, révision annoncée pour le lendemain.
- `corpus_tools encouragements check --stats` affiche les volumes par événement.

**À savoir** : une réponse est juste ou fausse (D24). Il n'y a pas de déclencheur pour une question partielle : ces réponses suivent `question_incorrect`. Aucun message n'est relu, donc l'application n'en affiche toujours aucun (PR-3).

**Vérifié** : `corpus_tools encouragements check --stats` ; longueurs du guide éditorial, variables remplacées par leur valeur la plus longue.

**Reste** : LUM-085, relecture par quelqu'un d'autre que l'auteur, puis activation.

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-031c, taux d’acceptation sur Marc

**Fait (branche `cursor/lum-031c-mesure-marc-4106`, depuis `main`)**
- Le pré-annotateur, relancé sur Marc, propose 577 mentions. Comparées à `data/annotations/Mark/mentions.yaml` : 572 ont la même entité, 5 diffèrent. Taux d’acceptation sans correction : 572/577, soit 99 %.
- Les 5 écarts sont les `Seigneur` déjà corrigés : le pré-annotateur propose `PERS:jesus`, la relecture a retenu `PERS:dieu` (Marc 1:3, 5:19, 11:9, 12:11, 13:20).
- Le chiffre est dans `docs/annotation/mesures.md` et verrouillé par `preannotation_test.dart`.

**À savoir** : la mesure suit la première relecture d’Elie224. `livre.yaml` a encore `relecture_mentions.seconde: null`. Si la seconde relecture change une entité, le test et le tableau sont à mettre à jour. Les temps passés par type d’annotation n’ont pas été chronométrés : LUM-037 reste incomplet sur ce point.

**Vérifié** : les 273 tests de `packages/corpus_tools`, dont la comparaison des 577 mentions.

**Reste** : seconde relecture des mentions de Marc (Djo145).

---

## 22 décembre 2026 — Elie224 (Dev A) : corpus de test du validateur (LUM-064)

**Fait (branche `cursor/lum-064-validateur-4106`, depuis `main`)**
- `packages/domain/test/fixtures/validateur_cas.yaml` : 301 cas (réponse attendue, saisie, sévérité, statut, catégorie). Les huit catégories du ticket y sont.
- `packages/domain/test/validateur/corpus_cas_test.dart` : rapport par catégorie. 0 acceptation à tort en homonyme et en négation. 0 refus à tort sur 136 réponses justes.
- Le corpus a montré un trou : le validateur acceptait « Saul » pour « Saül », parce que les deux mots ont la même forme sans accents. Une correspondance exacte sur un nom propre passe maintenant par le lexique. « Jerusalem » reste accepté pour « Jérusalem ».

**À savoir** : aucune saisie réelle de J1 n’a été conservée. Le journal n’exporte pas les réponses tapées. Les cas viennent des règles de la table 4.4 et des exemples de LUM-062 et LUM-063. `packages/domain/tool/gen_validateur_cas.dart` régénère le fichier ; les statuts attendus y sont écrits d’après la table, pas d’après le validateur.

**Vérifié** : `flutter analyze` ; `dart test -x compatibilite` dans `packages/domain` (429 réussis) ; `dart test -t compatibilite` sur la VM.

**Reste** : recueillir de vraies saisies de J1 et les ajouter au corpus.

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-029, échantillons du palier A

**Fait (branche `cursor/lum-029-echantillon-4106`, depuis `main`)**
- `corpus_tools sample` sans `--livre` tire 50 versets (ou tous, si le livre en a moins) pour chacun des 66 livres et écrit `docs/relectures/<Livre>.csv`. Un CSV déjà présent est sauté.
- `corpus_tools sample-report` calcule, par livre, les lignes relues et le taux d'erreur. Au-dessus de 5 % sur un livre entièrement relu, la commande échoue.
- Les 66 CSV sont versionnés, graine 2026, la même que `Mark.csv` déjà présent. Les colonnes `ok ?` et `commentaire` sont vides.

**À savoir** : le taux se calcule sur les lignes relues. Un livre incomplet n'est pas déclaré au-dessus du seuil.

**Vérifié** : `packages/corpus_tools/test/sample_test.dart`, puis le tirage des 66 livres et `sample-report`.

**Reste** : la relecture humaine. Remplir `ok ?` (`oui` ou `non`) et, si `non`, le commentaire. Si un livre dépasse 5 %, corriger la règle LUM-023 ou LUM-024, reconstruire, puis tirer un nouvel échantillon avec une autre graine.

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-110, échantillon de questions

**Fait (branche `cursor/lum-110-questions-4106`, depuis `main`)**
- `corpus_tools questions-sample` écrit `docs/relectures/questions/<Livre>.csv` : 30 questions par patron pour Marc (palier B), 10 questions pour chacun des 65 autres livres. Graine 1. 860 questions.
- `corpus_tools questions-report` calcule les taux par livre et par patron. Les colonnes `classement` et `commentaire` sont vides.

**À savoir** : sur Marc, le générateur de séries ne produit pas 30 questions ORDRE distinctes. Le complément tire alors ORDRE sur les événements de tout le livre, avec les mêmes règles de patron.

**Vérifié** : `packages/corpus_tools/test/questions_relecture_test.dart`, puis le tirage des 66 livres.

**Reste** : la relecture humaine. Classer chaque question `ok`, `mineure` ou `bloquante`. Une erreur bloquante se corrige à sa cause. Le ticket demande moins de 2 % d'erreurs bloquantes après correction.

---

## 22 décembre 2026 — Elie224 (Dev A) : LUM-144, identifiants refusés dans le 400

**Fait (branche `cursor/lum-144-400-ids-4106`, depuis `main`)**
- `POST /v1/evenements` : un lot qui contient un événement invalide reste refusé en entier, et rien n’est enregistré. La réponse `400` ajoute `idsRefuses`, les `event_id` UUID présents sur les événements refusés, dans l’ordre du lot.
- Un élément qui n’est pas un objet, ou un `event_id` absent ou invalide, est refusé sans identifiant. Le `413` d’un lot de plus de 500 événements ne change pas.

**À savoir** : le client sur `main` traite encore tout `400` comme un échec d’envoi. Lire `idsRefuses` est le travail de LUM-145.

**Vérifié** : `apps/server/test/api/evenements_test.dart`.

**Reste** : brancher le client sur `idsRefuses`, pour qu’il retire ces événements et renvoie le reste sans découper le lot.

---

## 22 décembre 2026 — Djo145 (Dev B) : LUM-113, robustesse

**Fait (branche `lum-113-robustesse`, depuis `main` après #232 et #235)**
- Web, deux onglets : un seul est actif, l'autre propose « Continuer ici » et reprend seul quand le premier se ferme (`lib/data/onglet_web.dart`, `lib/providers/onglet.dart`). La couche de données ne s'ouvre que dans l'onglet actif.
- Web, stockage effacé : un message dédié et « Recharger la page ».
- Web, erreurs asynchrones : elles n'affichaient rien, car le moteur Web n'appelle pas `PlatformDispatcher.onError`. `main` passe maintenant par `lancerAvecGarde`.
- `docs/qualite/robustesse.md` : les tests par cas, la liste manuelle et les anomalies. `integration_test/robustesse_test.dart` : arrêt brutal et horloge sur Android.

**À savoir** : dans un test qui ouvre l'application, remplacer `ouvrirDonneesProvider` (ou `coucheDonneesProvider`) par une couche en mémoire ; la vraie base n'aboutit pas sous l'horloge simulée. Sur le Web, une erreur asynchrone jusqu'ici muette remplace désormais la page : rattraper celles qui sont sans gravité.

**Vérifié** : 400 tests et analyse ; Chrome (deux onglets, réseau coupé, stockage effacé) ; émulateur Android (mode avion, application tuée, horloge et fuseau), `robustesse_test.dart` et J1.

**Reste** : Firefox, Safari et un vrai téléphone ; recharger la page sans réseau ne marche pas (pas de service worker).

---

## 22 décembre 2026 — Djo145 (Dev B) : un niveau verrouillé ne s'ouvre plus par son adresse (LUM-096)

**Fait (branche `lum-096-niveau-verrouille`, partie de `main`)**
- `/livre/Mark/niveau/5/serie` ouvrait une série même quand le niveau 5 était verrouillé. L'écran dit maintenant comment ouvrir le niveau, et rien n'est inscrit au journal.
- Une série déjà commencée se reprend toujours, même si son niveau est verrouillé de nouveau après un changement de corpus.

**Vérifié** : `test/series/niveau_verrouille_test.dart`, sur le mini-corpus (Marc 1 à 4).

---

## 22 décembre 2026 — Elie224 (Dev A) : corpus 0.2.1, révision, Leitner, serveur

**Fait (branche `cursor/elie224-bugs-4106`, depuis `main`)**
- `proper_names` : clé `(forme_norm, canonique)`. Saul et Saül restent deux lignes. Corpus `0.2.1` reconstruit et embarqué.
- Révision : les patrons suivent la ligne de grille du verset. Lignes 1 à 3 : pas de TROU_LIBRE. Générateur version `4`.
- ORDRE au niveau 10 de Marc : le patron reste indisponible s'il n'y a pas assez d'événements dans le budget (LUM-048). Les versets des autres niveaux ne sont pas empruntés.
- Projection : Leitner et `seen` seulement si la réponse est acceptée (série encore ouverte, empreinte nouvelle).
- Serveur LUM-143 / LUM-144 : conflit `event_id` → 409 avec `idsEnConflit` et Sentry si `SENTRY_DSN` est défini ; `DATABASE_URL` décodée ; première connexion Google en `INSERT … ON CONFLICT` ; déconnexion Web expire le cookie et passe par la limite IP ; `email_verified` exigé ; CI serveur avec `dart analyze`.
- Client : un 409 marque le reste du lot, écarte les refusés hors file d'envoi, et continue la réception.

**À savoir** : un 409 d'envoi garde le statut d'anomalie et ajoute `idsEnConflit`. Le client marque le reste du lot comme envoyé, garde les refusés dans le journal local hors de la file d'envoi, et continue la réception. Le validateur YAML voyait déjà Saul et Saül ; c'est la table du corpus qui les fusionnait.

**Vérifié** : tests domain, corpus_tools et serveur.

**Reste** : bugs application / sync de Dev B (double validation, niveaux verrouillés par URL, jetons, sauvegarde).

---

## 22 décembre 2026 — Djo145 (Dev B) : LUM-112, poids et démarrage

**Fait (branche `lum-112-poids-et-demarrage`, partie de `lum-104-clavier-et-site`)**
- Site : une page d'attente s'affiche tout de suite, puis l'introduction pendant que le corpus se télécharge. Sur une 4G simulée, l'introduction arrive en 8 s au lieu de 25, et la première question en 29 s au lieu de 47.
- Site : la somme de contrôle du corpus est calculée par le navigateur ; la page ne se fige plus 6 s.
- **Paquet `domain`, à relire par Elie** : `SqlCorpusRepository.levelAnnotations` lit les versets du livre d'abord (`CROSS JOIN`). SQLite parcourait toute la Bible à chaque niveau. Mêmes réponses sur les 398 niveaux du corpus 0.2.0, treize fois plus vite. Un test vérifie le plan de la requête.
- Mesures et objectif Web dans `docs/qualite/performances.md`.

**À décider à deux** : l'application installée pèse environ 55 Mo sur Android, le ticket en demande moins de 50.

**Reste** : démarrage et mémoire sur le POCO X5 5G (commandes dans `performances.md`).

---

## 22 décembre 2026 — Djo145 (Dev B) : LUM-104, clavier, onglet et icône du site

**Fait (branche `lum-104-clavier-et-site`, partie de `lum-101-accessibilite`)**
- Au clavier : 1 à 5 (ou A à E, les lettres affichées) choisit une réponse, 1 et 2 répondent Vrai et Faux, Entrée valide puis continue, Échap propose d'abandonner la série ou revient au livre (`lib/ui/widgets/raccourcis_clavier.dart`). Les chiffres se lisent à la place de la touche : ils marchent sans Majuscule sur un clavier français.
- Remise en ordre : Entrée ne valide qu'un ordre déjà modifié, pour qu'un appui de trop après « Question suivante » ne compte pas une réponse.
- Corrigé : deux appuis rapides sur « Question suivante » sautaient une question, et deux sur « Valider » pouvaient inscrire deux réponses.
- Corrigé : Entrée ne continuait qu'après la première question. Flutter reprenait le bouton « Valider » pour « Question suivante », et il ne prenait le focus qu'une fois.
- Après relecture : si une réponse ne s'enregistre pas, la question peut être validée de nouveau, et la réponse ne s'inscrit jamais deux fois (`SessionSerie.valider`).
- Site : titre « Lumière », page en français, description, couleurs de fond du thème pendant le chargement, icônes (un livre ouvert) à la place de celles de Flutter. `test/web/page_test.dart` les vérifie.
- La largeur de 720 px et les colonnes du catalogue étaient déjà faites (`test/ui/responsive_test.dart`).

**À savoir** : Vrai et Faux répondent tout de suite au clavier, comme au toucher ; un mauvais chiffre ne se rattrape donc pas, alors qu'un choix se change avant « Valider ». L'icône est une proposition ; l'identité de l'application, avec l'icône Android, se décide à deux dans LUM-106.

**Vérifié** : suite de l'application (523 tests), analyse et formatage ; Chrome en 1440 x 900, deux séries jouées au clavier jusqu'au bilan ; scénario J1 sur l'émulateur Android. Ces essais réunissaient aussi le corpus 0.2.0 (#235). J1 a échoué une fois, au tout premier essai après le démarrage de l'émulateur, puis réussi six fois de suite. Le journal de cet échec n'a pas été gardé : cause inconnue, à surveiller.

**Reste** : Safari sur un vrai iPhone (clavier, zoom au focus).

---

## 22 décembre 2026 — Djo145 (Dev B) : LUM-101, accessibilité

**Fait (branche `lum-101-accessibilite`, partie de `lum-102-introduction-a-propos`)**
- `test/ui/accessibilite_test.dart` passe chaque écran et les 7 patrons de question, jour et nuit : cibles de 48 dp, libellés, contraste AA ; puis à 200 %, rien ne déborde ni n'est coupé (avec les vraies polices).
- Lecteur d'écran : la réponse choisie s'annonce, le trou se dit « Mot manquant », « 3/7 » se dit « Question 3 sur 7 », chaque flèche de la remise en ordre nomme son élément et la nouvelle place s'annonce.
- Ordre de lecture corrigé dans les cartes : le verdict avant la réponse attendue, le nom du niveau avant son détail.
- Après « Valider », le curseur de TalkBack va au verdict ; à la question suivante, à la position dans la série. Avant, il repartait en haut de l'écran.
- À 200 % : les étiquettes du catalogue passent sous le nom du livre, les titres passent sur deux lignes (`barreTitre` ; ils ne se resserrent que si cela ne suffit pas), « Abandonner » devient une croix.
- « 1 versets vus » corrigé en « 1 verset vu ».
- Après relecture : le verdict et la position ne sont plus une zone annoncée (`liveRegion`) que sur le Web. Sur Android, le curseur y est placé, et ils auraient pu être dits deux fois.

**Vérifié** : suite de l'application et analyse ; J1 sur l'émulateur ; système Android à 200 % ; avec TalkBack et ses gestes, sur l'émulateur : parcours d'une question, choix, validation, verdict, question suivante. Le journal de TalkBack montre que « Juste ! » et « Question 2 sur 10 » sont dits une seule fois.

**Reste** : écouter TalkBack sur un vrai téléphone, sur une série entière ; un lecteur d'écran sur le Web (NVDA ou VoiceOver). Le placement du curseur (`FocusSemanticEvent`) n'existe que sur Android et iOS.

---

## 22 décembre 2026 — Djo145 (Dev B) : LUM-102, introduction, paramètres et « À propos »

**Fait (branche `lum-102-introduction-a-propos`, depuis `main` après #230 et #231)**
- Introduction en trois pages (`/intro`), au premier lancement seulement : le principe, la révision (délais lus dans `leitnerIntervalsDays`), aucun compte. Le routeur y mène depuis `/` tant que la préférence `introVue` manque ; un lien direct vers une autre adresse s'ouvre sans elle.
- « À propos » (`/a-propos`, et `/parametres/a-propos`) : les mentions des deux fiches `LICENCE.md`, les versions de l'application et du corpus, les licences, la politique de confidentialité.
- Paramètres : taille du texte (s'ajoute au réglage de l'appareil, jusqu'au double), recommencer un livre après deux confirmations (PROG-12), « Signaler un problème ».
- Repris de `sauvegarde-local-13-decembre`, adapté aux préférences et au style de `main`.

**À savoir** : la version affichée (`versionApplication`) est écrite dans le code ; un test échoue si elle diffère de `pubspec.yaml`. Une installation déjà en place verra l'introduction une fois, après la mise à jour. La CI rouge de cette PR venait du formatage de `scene_accueil.dart`, arrivé avec #230 et corrigé par #233.

**Vérifié** : suite de l'application et analyse ; Chrome et émulateur Android ; scénario J1.

**Reste** : l'interrupteur des rapports de plantage arrive avec LUM-107 ; `adresseSignalement` est vide, donc le courriel s'ouvre sans destinataire tant que l'adresse de contact n'est pas choisie (LUM-108).

---

## 22 décembre 2026 — Djo145 (Dev B) : LUM-100, exporter et importer sa progression

**Fait (branche `lum-100-sauvegarde`, depuis `main` après #224 à #227)**
- Paramètres, section « Sauvegarde » : « Exporter ma progression » donne `lumiere-sauvegarde-AAAA-MM-JJ.json.gz` (feuille de partage sur Android, téléchargement sur le Web) ; « Importer une sauvegarde » fait l'union avec le journal et dit combien de réponses sont ajoutées.
- Un fichier abîmé ou étranger, ou d'une version inconnue, est refusé avec son propre message, sans rien écrire (`lib/sauvegarde/sauvegarde.dart`).
- Le bandeau du stockage Web conseille de nouveau l'export.
- Repris de `sauvegarde-local-13-decembre`, avec trois changements : seules les réponses sont comptées, le Web télécharge au lieu de partager, le refus d'une version inconnue est testé.
- Dépendances ajoutées : `archive` et `file_picker`.

**Vérifié** : suite de l'application et analyse. Aller-retour Web → Android : mêmes événements, Marc à 1 % et 3 versets à revoir des deux côtés ; le fichier exporté par Android contient les mêmes événements.

**Reste** : essai sur un vrai téléphone ; les séries en cours ne sont pas dans la sauvegarde, seulement les réponses et l'historique.

---

## 22 décembre 2026 — Djo145 (Dev B) : un vent doux sur l'accueil (sans ticket pour l'instant)

**Fait (branche `accueil-vent`, depuis `main`)**
- Un seul vent lent traverse la scène, de gauche à droite : les branches cèdent, les cimes des arbres du pré bougent, la lumière court sur l'herbe, le pollen dérive (`rafale` dans `shaders/accueil.frag`).
- Des herbes, des graminées et des marguerites, modélisées dans Blender, bordent la pierre et plient depuis la racine (`assets/images/accueil/herbes.webp`, 233 Ko). Elles sont refaites par `tool/scene_accueil/herbes_blender.py` (voir le README du dossier).
- Quand l'appareil demande moins d'animations, la scène reste immobile, comme avant.

**Vérifié en local** : `flutter test` complet, 337 réussis ; `flutter analyze` propre ; scénario J1 et plongeon vers `/bible` sur l'émulateur Android ; Chrome en 1440 x 900, sans erreur. Coût du shader presque inchangé sur une RTX 3060 (médiane de 1,5 ms par image contre 1,35).

**Reste** : mesurer la fluidité sur un vrai téléphone d'entrée de gamme.

---

## 17 décembre 2026 — Djo145 (Dev B) : lire la Bible en entier (sans ticket pour l'instant)

**Fait (branche `lecture-bible`, après `redesign`, PR #216)**
- `/bible` : table des 66 livres (Segond 1910), « Reprendre » sur le dernier chapitre lu (`shared_preferences`, clé `bible.derniereLecture`).
- `/bible/:livre/:chapitre` : lecture sur papier de vieille Bible (lettrine, numéros de versets, titre du livre au chapitre 1) ; livre ou chapitre inconnu → « Page introuvable ».
- Feuilletage en 3D jusqu'au livre choisi (`lib/ui/bible/pile_de_feuillets.dart`, `lib/bible/feuilletage.dart`) ; tranches dorées selon la place dans la Bible (`lib/bible/plan_bible.dart`). Chapitre suivant ou précédent : glissement, tranche, boutons, flèches du clavier.
- Tout le texte vient du corpus (`CorpusRepository.chapterVerses`) ; l'interface du paquet `domain` n'est pas modifiée.

**Vérifié en local** : `flutter test` complet, 337 réussis ; `flutter analyze` propre ; scénario J1 et parcours complet (accueil, plongeon, table, feuilletage jusqu'à Ruth 1) sur l'émulateur Android.

**Reste** : créer le ticket si on garde la fonctionnalité ; double page sur grand écran ; recherche et accès direct à un verset ; texte sélectionnable.

---

## 17 décembre 2026 — Djo145 (Dev B) : redesign (audit d'interface, identité, mode nuit, accueil en relief)

**Fait (branche `redesign`, après `lum-095-catalogue`, PR #215)**
- Audit d'interface, points 1 à 6 et 11 à 14 : accueil sans pages en construction, correction en vert et rouge avec coche et croix, contenu limité à 720 px et centré sur ordinateur (`LargeurLisible`), catalogue en 2 ou 3 colonnes, « Réponse attendue » gardée seulement quand elle apprend quelque chose, titre « Marc, niveau 1 ».
- Identité (LUM-106, **décision commune à prendre**) : jour couleur papier de vieille Bible (`#FBF2E8`) et or de la tranche, nuit brun chaud jamais noir (`lib/app/theme.dart`, contrastes dans `test/app/theme_test.dart`). Versets en Literata, interface en Lumiere Sans (Andika renommée, licence OFL).
- Mode nuit (LUM-102) : comme l'appareil, jour ou nuit, gardé dans `shared_preferences` (`lib/providers/apparence.dart`).
- Accueil : photo fournie par Djo145 rendue en relief par `shaders/accueil.frag` (profondeur sur 16 bits dans `relief.png`), avec le vrai Psaume 119:71-120 sur les pages. Images refaites par `tool/scene_accueil/preparer_scene.py` (voir son README). « Lire la Bible » plonge dans la page puis ouvre `/bible`, qui arrive avec `lecture-bible`.

**Vérifié en local** : `flutter test` complet, 287 réussis ; `flutter analyze` propre ; Chrome (390 x 844 et 1440 x 900, jour et nuit) et émulateur Android (Impeller).

**Reste** : décider l'identité avec Elie224 ; renommer peut-être « Choisir un livre » (quiz) en « Jouer avec un livre » ; audit points 7 à 10 et 15 ; la flèche retour de `/livre/:id` mène à `/` au lieu de `/livres`.

---

## 14 décembre 2026 — Djo145 (Dev B) : LUM-095, catalogue des livres

**Fait (branche `lum-095-catalogue`, après `lum-047-049-qui-vf-precis`)**
- `/livres` liste les 66 livres par catégorie (8), dans l'ordre canonique. Chaque livre a son nom, une barre de progression et son pourcentage, le badge « Couvert » à 100 %, et « N à revoir » quand des versets sont à revoir aujourd'hui.
- `lib/livre/catalogue.dart` : `construireCatalogue`, une fonction pure. Le pourcentage est celui de l'écran du livre (`bookProgress`, arrondi à l'inférieur). Un livre jamais commencé est à 0 % sans rien lire dans le corpus : seuls les livres commencés chargent leurs faits.
- `catalogueProvider` (`providers/livre.dart`) est invalidé par `EcranSerie` à **chaque réponse** enregistrée, comme l'écran du livre.
- Lecteur d'écran : chaque ligne se lit « Marc : 26 % des versets vus » ; les catégories sont des en-têtes.
- Le scénario J1 fait défiler la liste jusqu'à Marc, qui n'est plus visible sans défiler.

**Vérifié en local**
- `test/ui/catalogue_test.dart` (12 tests) : journal factice (0, 50, 75 et 100 %, verset à revoir le lendemain d'une réponse fausse), vue (catégories, barres, « Couvert », « 3 à revoir », toucher, lecteur d'écran), et les 66 livres du corpus embarqué dans l'ordre canonique.
- `flutter test` complet : 211 réussis ; `flutter analyze` propre ; J1 réussi sur l'émulateur Android.
- Chrome : la liste s'affiche, Marc passe à 1 % après une série, et une série de la Genèse (versets à trou seulement) se joue.

---

## 14 décembre 2026 — Djo145 (Dev B) : questions QUI et vrai/faux précises (LUM-047, LUM-049), générateur 3

Suite de la revue des 50 questions (`docs/relecture/lum-094-50-questions.md`, section « Suite donnée »).

**Fait (branche `lum-047-049-qui-vf-precis`, après `corpus-compresse`)**
- `who.dart` : l'énoncé QUI d'une mention cite le mot : « Qui / Quel lieu / Quel peuple est désigné par « Seigneur » dans ce verset ? » (`whoWord`). Pas de question quand le mot est le nom de la réponse, à l'article près (`formIsDisplayName`).
- `true_false.dart` : l'affirmation cite la parole (« c'est Jésus qui dit « … » ») ou le mot (« dans ce verset, « Jean » désigne Jean-Baptiste »). `generateTrueFalse` prend donc `start` et `end`, comme `generateWho`.
- Jamais opposés dans une question : Jésus, Dieu et le Saint-Esprit ; Israël et les Juifs (`nonOpposableGroups`, `notOpposable`).
- Typographie : virgule après une apposition (`nameBeforeQui`), citation sans la virgule finale (`quoteForPrompt`), pas de second point après une phrase finie (`endsSentence`).
- `evenements.yaml` : « Gadaréniens » et « syro-phénicienne », les mots de la Segond (identifiants inchangés).
- `generatorVersion` passe à **3** ; références de `test/golden/` régénérées.

**Vérifié en local** : patrons et références, 65 réussis ; `dart analyze` propre ; 200 questions QUI et vrai/faux tirées sur tout Marc (corpus 0.1.2 local) et relues. Application : `flutter test`, 199 réussis (`generateur_hors_fil_test` a dépassé son délai de 30 s pendant que la suite du domaine tournait en même temps ; seul, il passe). Scénario J1 réussi sur l'émulateur Android (installation neuve, corpus compressé).

**Pour Elie224** : relire le choix des groupes jamais opposés, et dire s'il en faut d'autres.

---

## 14 décembre 2026 — Djo145 (Dev B) : corpus embarqué compressé (CORP-09)

**Pourquoi** : le corpus 0.1.2 (Marc relu) fait 26 206 208 octets, à 8 Kio de la limite de 25 Mio par fichier de Cloudflare Pages. Le prochain livre annoté ne passait plus.

**Fait (branche `corpus-compresse`)**
- L'asset est `apps/mobile/assets/corpus/corpus.sqlite.gz` : **6 194 323 octets** pour une base de 26 177 536 (corpus 0.1.1, inchangé). Le manifeste décrit toujours la base **décompressée** : l'empreinte SHA-256 est vérifiée après décompression.
- Android : `installCorpus` décompresse (`dart:io`) avant de vérifier et d'installer `corpus-<version>.sqlite`, une fois par version comme avant.
- Web : `_verifiedCorpus` décompresse avec `DecompressionStream` (natif au navigateur). Si le serveur envoie le fichier avec `Content-Encoding: gzip`, le navigateur l'a déjà décompressé : on le reconnaît à sa signature (`isGzip`), rien n'est décompressé deux fois. Une archive abîmée est traitée comme un corpus altéré : redemandée une fois, puis refusée.
- `corpus_tools` : `build` écrit aussi `build/corpus.sqlite.gz`, et **la limite de 25 Mio porte sur ce fichier** (`tailleMaxCorpus`, CORP-09 mis à jour dans la feuille de route). `tool/embarquer_corpus.dart` et `tool/build_mini_corpus.dart` écrivent le `.gz` et suppriment l'ancien `.sqlite`. La compression est la même sur toutes les machines (pas de date, système « inconnu » dans l'en-tête) : le fichier embarqué ne change pas selon qui le construit.

**Vérifié en local**
- `apps/mobile` : `flutter test` complet, 199 réussis (3 nouveaux : gzip installé, archive tronquée refusée, signature) ; `flutter analyze` propre. `corpus_tools` : analyse propre.
- Chrome (WebAssembly, COOP et COEP, profil neuf) : le `.gz` est téléchargé et décompressé, une série de Marc va jusqu'au bilan.
- Émulateur Android (installation neuve) : scénario J1 et `integration_test/mise_a_jour_corpus_test.dart` réussis. `corpus_tools` : 266 réussis, 1 ignoré.

**Pour Elie224** : relire le choix de CORP-09 (limite sur le fichier compressé). Avec la compression, embarquer le corpus 0.1.2 ne coûte plus que 6 Mo au dépôt.

---

## 12 décembre 2026 — Djo145 (Dev B) : LUM-034 et LUM-036, première relecture de Marc

**Fait (branches `lum-034-locuteurs-marc` puis `lum-036-pericopes-marc`, parties de `perf-journal-vivant`)**
- **Locuteurs** (`data/annotations/Mark/locuteurs.yaml`) : les 401 propositions sont relues. Il reste 347 paroles : 249 validées, 98 corrigées.
  - Les morceaux d'une même parole que le pré-annotateur séparait (« Suivez-moi, et je vous ferai pêcheurs » / « d'hommes. ») sont réunis : sinon le patron QUI posait « Qui a dit : "d'hommes." ? ».
  - 2 locuteurs changés (6:14 Hérode, 6:24 Hérodias), 5 paroles raccourcies (elles débordaient sur le récit), 11 paroles ajoutées dont le locuteur est nommé (Jean-Baptiste, Jaïrus, Pierre, Bartimée, Judas, Pilate, et la voix de 1:11 et 9:7 attribuée à Dieu).
  - 28 paroles gardées avec `exclu_qui: true` : locuteur sans entité (foule, scribe, centenier…), citation de l'Écriture dite par Jésus, morceau trop court. **Attention** : quand le commentaire donne un « locuteur réel », le champ `entite` (proposition d'origine) est faux. Le format n'a pas d'autre moyen de garder une parole sans entité ; le build les ignore.
- **Péricopes** (`pericopes.yaml`) : les 145 coupures proposées sont réunies en 90 épisodes titrés, sans trou de 1:1 à 16:20. **Versets sensibles** (`sensibles.yaml`, nouveau) : 31.
- `annotations check` : 0 erreur, y compris avec `statut: termine` (laissé à `en_cours` jusqu'aux secondes relectures).
- **Documents de relecture** dans `docs/relecture/` : `marc-locuteurs.md`, `marc-pericopes.md`, et `lum-094-50-questions.md` (50 questions du vrai générateur, avec six remarques).

**Vérifié en local avec ces annotations (corpus 0.1.2, non commité)**
- `corpus_tools build --check` : reproductible, **26 206 208 octets, soit 8 Kio sous la limite de 25 Mio**. Le prochain livre annoté ne passera pas : il faut découper ou compresser le corpus avant LUM-038.
- Application : les **7 patrons** sortent sur Marc (le test « 6 des 7 patrons » de `outils_test_test.dart` est à mettre à jour quand le corpus sera embarqué) ; le reste de la suite passe ; scénario J1 réussi sur l'émulateur.
- Le corpus 0.1.2 n'est **pas embarqué** : j'attends la seconde relecture pour ne pas ajouter 25 Mo au dépôt deux fois.

**Pour Elie224**
- Seconde relecture des deux fichiers (les documents de `docs/relecture/` sont faits pour ça).
- **Générateur**, vu dans la revue des 50 questions : « c'est Dieu qui parle » est jugé faux quand Jésus parle ; « Qui est désigné ici ? » ne dit pas de quel mot il s'agit, et s'emploie pour un lieu ; « Géraséniens » dans un libellé d'événement alors que le texte dit « Gadaréniens ».

**Suite** : seconde relecture, puis `echo 0.1.2 > data/VERSION`, `dart run corpus_tools build --check`, `dart run tool/embarquer_corpus.dart`, et mise à jour du test des patrons.

---

## 12 décembre 2026 — Djo145 (Dev B) : PERF-01 et PERF-02 branchés dans l'application, #200 vérifiée

**#200 (corpus 0.1.1 embarqué) vérifiée en local sur `f6c9295`**
- `apps/mobile` : `flutter test` complet, 188 réussis ; `corpus_tools` : 262 réussis ; analyses propres.
- Scénario J1 (`integration_test/j1_tranche_verticale_test.dart`) rejoué sur l'émulateur Android avec le corpus plein : réussi. Chrome (WebAssembly, COOP et COEP) : le corpus de 25 Mo se télécharge, une série de Marc va jusqu'au bilan, les 10 niveaux sont là.

**Fait (branche `perf-journal-vivant`, partie de la branche de la #200)**
- **PERF-01** : `apps/mobile/lib/data/journal_vivant.dart`. `JournalVivant` est le magasin d'événements de l'application (`DataLayer.events`) et s'appuie sur `LiveJournal` : le journal est lu et projeté une fois, puis chaque ajout met l'état à jour. L'écran du livre, l'accueil (révisions proposées) et l'ouverture d'une série lisent cet état ; plus de `all()` ni de `byBook()` pendant une série.
  - Les encouragements montrés n'ont pas de livre, donc `UserState` ne les garde pas : `JournalVivant.encouragementsMontres()` les tient en mémoire (avant, `all()` à chaque réponse dès que la banque ne serait plus vide).
  - Le bilan rejoue toujours le journal du livre (avec et sans la série), par l'exécuteur ; ses événements viennent de la mémoire.
  - Les paliers sont ajoutés un par un : `LiveJournal.appendAll` relit tout le journal, à garder pour l'import et la synchronisation.
  - `chargerEtatLivre` n'a plus besoin de l'exécuteur (plus de projection) : le paramètre est retiré.
- **PERF-02** : une série terminée ou abandonnée est retirée du magasin juste après l'inscription de sa fin au journal. Si l'application s'arrête entre les deux, la série restée est retirée à l'ouverture suivante d'une série du même livre.
  - `purgeFinished()` n'est **pas** appelée : dans l'application, le JSON gardé dit toujours « en cours » (c'est le journal qui porte l'état), elle ne retirerait donc rien.
- Tests : `test/data/journal_vivant_test.dart` (une seule lecture du journal pour une série, une reprise, l'écran du livre et le bilan ; même état que le journal rejoué, y compris avec une horloge reculée ; redémarrage ; séries retirées).
- Mesure (poste de bureau) : projection initiale de 10 000 événements en 130 ms, une fois au démarrage et sur le fil d'interface ; ensuite 10 ajouts en 1 ms.

**Pour Elie224** : si le démarrage devient lent sur un gros journal, il faudrait un constructeur `LiveJournal` qui reçoit un état déjà projeté, pour projeter dans un isolat.

---

## 11 décembre 2026 — Elie224 : corpus plein embarqué + palier B Marc dans le build

**Fait (branche `cursor/embarquer-corpus-plein-4106`)**
- `corpus_tools build` lit désormais `data/annotations/` (palier B) : mentions / locuteurs / péricopes `valide`|`corrige`, tous les événements, `exclu_qui` omis (pas de colonne en base).
- Marc : `palier_b = 1`, **577** mentions, **77** événements, **83** entités. Locuteurs et péricopes encore `propose` → hors base (LUM-034 / LUM-036).
- Version corpus **0.1.1** ; `build --check` OK ; taille **24,96 Mo** (marge ~36 Kio sous 25 Mo).
- Asset `apps/mobile/assets/corpus/` = corpus plein (plus le mini-provisoire). Outil : `dart run tool/embarquer_corpus.dart`.

**Pour Djo145**
- Rejouer le scénario J1 / LUM-094 sur le corpus plein (10 niveaux Marc, patron ORDRE possible via événements).
- Relecture LUM-034 (locuteurs) et LUM-036 (péricopes) pour débloquer QUI / péricopes en base.
- Cloudflare Pages : fichier à ~25 Mo pile — surveiller l’upload ; si rejet, héberger le sqlite hors Pages.
- Brancher `LiveJournal` / `purgeFinished` dans l’UI (PERF côté domain déjà sur `main`).

---

## 10 décembre 2026 — Djo145 (Dev B) : LUM-094, tranche verticale (partie application)

**Fait (branche `lum-094-tranche-verticale`, partie de `lum-103-deploiement-web`)**
- **Le vrai générateur est branché** : `generateurProvider` rend `DiscoverySeriesGenerator` (découverte et révision) à travers `GenerateurHorsFil`. Plus aucun générateur factice dans l'application.
- **Outils de test** (écran Paramètres, seulement en debug ou avec `--dart-define=LUMIERE_DIAGNOSTIC=true`, donc sur les aperçus Web mais jamais en production) :
  - « Avancer d'un jour » : décale l'horloge de l'application (`horlogeProvider`), pour voir venir les révisions sans attendre ;
  - « Ligne de grille » 1 à 10 : impose une ligne de la grille à tous les niveaux, pour voir les patrons des niveaux que le mini-corpus n'a pas.
- **Deux défauts trouvés par le scénario et corrigés** dans `VueQuestion` :
  - après la réponse, le retour et le bouton « Question suivante » pouvaient rester sous le bas de l'écran sur une question longue : la page défile maintenant jusqu'à eux, et revient en haut à la question suivante ;
  - deux questions à saisie de suite : la seconde gardait le champ de la première et perdait la frappe. Le champ est maintenant neuf à chaque question.
- **Scénario J1 automatisé** : `apps/mobile/integration_test/j1_tranche_verticale_test.dart` (choix de Marc, série de 10 avec 6 réponses fausses, fermeture puis reprise à la question 4, bilan et pourcentage, un jour plus tard la révision est proposée sur l'accueil et se lance). Réussi sur l'émulateur Android (API 36). Dans Chrome (WebAssembly), une série entière jouée à la main par script jusqu'au bilan ; le scénario lui-même n'y a pas été lancé.

**Pas fait, et pourquoi**
- **Le corpus embarqué reste le mini-corpus** (Marc 1 à 4, 2 niveaux). Le vrai corpus construit par `corpus_tools` n'a pas encore le palier B pour Marc (entités, locuteurs, événements, péricopes : PR #166 d'Elie224, non fusionnée), et il reste à décider comment embarquer 25 Mio.
- Conséquences : 6 patrons sur 7 visibles (le patron « ordre » attend les événements de Marc) ; la banque d'encouragements est vide ; les niveaux 3 à 10 n'existent pas encore dans l'application.
- La « fermeture brutale » du scénario détruit l'application dans le test, elle ne tue pas le processus Android : à refaire à la main sur un téléphone.
- La revue de 50 questions à la main et les tests sur de vrais appareils restent à faire. Le ticket n'est donc **pas terminé**.

**Suite** : avec Elie224, fusionner le palier B de Marc puis embarquer le vrai corpus ; rejouer le scénario J1 dessus ; revue des 50 questions.

---

## 10 décembre 2026 — Djo145 (Dev B) : LUM-103, déploiement Web sur Cloudflare Pages

**Fait (branche `lum-103-deploiement-web`, partie de `lum-093-calculs-hors-fil`)**
- `.github/workflows/deploiement-web.yml` : construit le site (`flutter build web --release --wasm --no-web-resources-cdn`) et le publie sur Cloudflare Pages. Aperçu à chaque pull request (`pr-<numéro>`), aperçu `main` à chaque fusion, production à chaque tag `v*`. Après la publication, il vérifie par `curl` les en-têtes COOP et COEP, une adresse profonde et le type du WebAssembly.
- `apps/mobile/web/_headers` et `_redirects`.
- `docs/DEPLOIEMENT-WEB.md` : la mise en place (compte, projet, jeton, secrets) et les tests manuels.
- **Rien n'est encore en ligne** : le projet Cloudflare et les deux secrets GitHub restent à créer (`docs/DEPLOIEMENT-WEB.md`). Sans eux, le workflow ne fait rien et ne met aucune pull request en échec. Il n'a donc jamais tourné.
- **Vu en local dans Chrome** (version WebAssembly, servie avec COOP et COEP) : la page est isolée, les deux bases de Drift sont dans OPFS (rien dans IndexedDB), `/livre/Mark` rechargée s'ouvre, aucune requête ne part hors du site. Les fichiers `_headers` et `_redirects` eux-mêmes ne sont lus que par Cloudflare : à confirmer au premier aperçu.
- À savoir : Cloudflare Pages refuse tout fichier de plus de 25 Mio, et le corpus complet fait 24,85 Mio (le workflow échoue avec un message clair au-delà).

**Suite** : créer le projet Cloudflare et les secrets, puis tests manuels sur Android et iPhone ; LUM-094 avec Elie224.
## 11 décembre 2026 — Elie224 : restack #196 (LUM-093) sur `main`

**Fait** : conflits après merge #188→#194 résolus (versions LUM-093 + clé `calculEnCours` + PASSATION).

**Suite** : merger #196 puis #197 / #198.

---

## 10 décembre 2026 — Djo145 (Dev B) : LUM-093, calculs hors du fil d'interface

**Fait (branche `lum-093-calculs-hors-fil`, partie de `lum-099-revision`)**
- `apps/mobile/lib/calcul/` :
  - `Executeur` : lance un calcul (fonction de premier niveau + argument, comme `compute`). Android : `Isolate.run`. Web : pas d'isolat, le calcul attend le prochain tour de la boucle d'événements puis tourne dans le fil d'interface. `ExecuteurDirect` pour les tests.
  - `chargerInstantane` : tout ce que le corpus sait d'un livre, lu une fois et gardé en mémoire. Le générateur fait une lecture par verset (723 requêtes pour une série de Marc) ; sur l'instantané, plus aucune.
  - `GenerateurHorsFil` : lit le livre une fois, puis construit chaque série par l'exécuteur. Même série que le générateur appelé directement (GEN-01), vérifié en découverte et en révision.
- `executeurProvider`, `calculEnCoursProvider` (état de chargement) et `IndicateurCalcul` (barre fine sous la barre du haut de l'écran de série, annoncée aux lecteurs d'écran).
- Projections complètes passées par l'exécuteur : état du livre, révisions proposées sur l'accueil, ouverture d'une série, bilan.
- **`packages/domain`, générateur (code d'Elie224, à relire)** : `DiscoverySeriesGenerator(corpus, {pause})`. `pause`, si elle est donnée, est appelée entre deux questions ; sur le Web l'application s'en sert pour rendre la main. Sans elle, rien ne change ; avec elle, la série est la même (testé).
- `generateurProvider` passe déjà par `GenerateurHorsFil`, mais sa fabrique donne encore le faux générateur : LUM-094 change `fabriqueGenerateur` et la version, rien d'autre.
- Tests : `test/calcul/` (instantané, mêmes séries dans un autre isolat et par étapes, exécuteur, état de chargement, projections), `test/ui/indicateur_calcul_test.dart`, `integration_test/perf_serie_test.dart`.
- Les tests de widgets tournent sur une horloge simulée : ils remplacent `executeurProvider` par `ExecuteurDirect` (pas de vrai isolat).

**Mesures (vrai corpus complet `build/corpus.sqlite`, poste de bureau)**
- Une série de Marc directement sur SQLite : 400 ms, 723 requêtes. Lecture de l'instantané : 160 ms, une fois par livre.
- Calcul seul d'une série : **190 ms pour Marc, 530 ms pour les Psaumes** (VM) ; 260 ms et 620 ms dans Chrome. D'un bloc dans le fil d'interface, c'est un gel visible : l'isolat est nécessaire.
- Tout ce coût vient d'**un seul motif, `fillBlankChoice`** : environ 27 ms par question sur Marc, 85 ms sur les Psaumes (il grandit avec le livre). Les autres motifs prennent moins d'1 ms. Sur les Psaumes, c'est au-dessus du budget de 50 ms par question de GEN-10, que LUM-053 mesure sur un petit corpus de démonstration. **À voir avec Elie224.**

**Critère d'acceptation (aucune image de plus de 50 ms)**
- **Android** : `integration_test/perf_serie_test.dart` sur l'émulateur (Pixel, API 36, mode debug, corpus embarqué Marc 1 à 4) : 8 séries construites en 574 ms pendant une animation, 93 images, médiane 21 ms, **pire image 25 ms, aucune au-dessus de 50 ms**. La capture de la frise DevTools sur l'appareil de référence reste à faire (pas d'appareil physique sur ce poste).
- **Web : non tenu pour l'instant.** Le découpage entre deux questions ramène le gel d'une série de Marc de 260 ms à des étapes de 35 à 54 ms dans Chrome sur un poste de bureau (100 ms pour les Psaumes) : au-dessus de 50 ms sur un téléphone. Une étape, c'est une question `fillBlankChoice` ; on ne peut pas la couper de l'extérieur. Deux suites possibles, à décider : alléger ce motif dans le générateur (profite aussi à Android), ou un web worker dédié comme le prévoit le ticket.

**Suite** : décider avec Elie224 de la suite pour le Web (motif `fillBlankChoice` ou web worker), puis LUM-094 et LUM-103.

---

## 10 décembre 2026 — Elie224 (Dev A) : correctifs audit SQL/perf (côté domain)

**Fait (branche `cursor/sql-empty-in-lexique-4106`, PR #195)**
- `SqlCorpusRepository.verses([])` : retour immédiat (évite `IN ()`).
- `properNames()` : cache par instance de dépôt.
- **PERF-01** : `LiveJournal` — `UserState` en mémoire, `append` via `applyEvent` (plus de `all()` à chaque réponse).
- **PERF-02** : `SeriesStore.delete` / `purgeFinished` + `persistSeries` (JSON série retiré après fin/abandon).
- Ping Djo (#188) : SEC-01 SHA-256 Web, SQL-03 `customSelect`, SEC-02 `user_version`.

**CI GitHub** : **suspendue** (quota Actions / pas de budget). La porte qualité = **tests locaux** (`dart test` / `flutter test` / analyze). Pas d’attente de check verte pour avancer ni pour merger (décision Elie224, 11 déc.).

**Suite pour Elie224** : #188→#194 fusionnées ; merger #196→#198 après restack ; brancher `LiveJournal` dans l’UI.

**Pour Djo145** : brancher `LiveJournal` / `purgeFinished` dans l’app.

---
## 10 décembre 2026 — Djo145 (Dev B) : LUM-092, corrections de l'audit d'Elie224 (SEC-01, SEC-02, SQL-03)

**Fait (branche `lum-092-donnees-web`, PR #188)**
- **SEC-01, intégrité du corpus** : `checkCorpusBytes` (`lib/data/corpus_assets.dart`) compare les octets à l'empreinte SHA-256 du manifeste (et à sa taille) **avant** toute ouverture, sur le Web comme sur Android. Sinon `CorpusIntegrityException` : rien n'est installé. Un manifeste sans empreinte est refusé aussi.
- **Web, trois défauts trouvés en vérifiant** :
  - Drift n'ouvre une base qu'à sa première requête : le corpus n'était téléchargé qu'à la première lecture, après l'accueil. Il est maintenant téléchargé et vérifié pendant l'écran de chargement ;
  - un téléchargement en échec laissait une base **vide** du même nom, gardée aux démarrages suivants. Le corpus est maintenant téléchargé avant la création de la base, et la base ouverte est contrôlée (`meta.corpus_version` = manifeste) ; une base vide ou d'une autre version est supprimée et refaite une fois ;
  - la sonde de Drift ne voit pas les bases d'IndexedDB sans `databaseName` : les anciennes versions du corpus n'étaient pas supprimées dans ce stockage. Elles le sont maintenant (`indexedDB.databases()`).
  - Un fichier refusé est redemandé une fois à une adresse que le cache ne connaît pas (`?sha256=…`).
- **SEC-02, corpus jamais ouvert en écriture (Android)** : le numéro de schéma de Drift est inscrit dans les octets par `installCorpus`, une fois, avant l'écriture du fichier. `openCorpusDatabase` n'ouvre plus qu'avec `PRAGMA query_only`. Une copie installée par une version précédente (sans ce numéro) est refaite.
- **SQL-03** : `DriftSqlReader` refuse (`checkReadOnlySql`) tout ce qui n'est pas **une** lecture (`SELECT` ou `WITH`), sans `;`, sans commentaire, sans chaîne écrite dans le texte, avec autant de `?` que de paramètres. Règle d'équipe écrite dans sa documentation : SQL figé, valeurs en paramètres.
- Tests : `test/data/android_corpus_copy_test.dart`, `test/data/mise_a_jour_corpus_test.dart`, `test/data/drift_stores_test.dart`.
- **Vu dans Chrome** (version compilée) : corpus tronqué → écran d'erreur, aucune base laissée ; corpus rétabli → un seul téléchargement, puis aucun au démarrage suivant ; base vide laissée par l'ancien code → supprimée et refaite ; nouvelle version du corpus → l'ancienne base est supprimée.
- **Non refait** : le test d'intégration sur l'émulateur Android. L'ouverture Android est couverte par les tests sur la VM (même code SQLite natif).
- PERF-01 et PERF-02 : traités par Elie224 dans #195 (`LiveJournal`, `purgeFinished`). À brancher dans l'application une fois #195 fusionnée.

---

## 9 décembre 2026 — Elie224 (Dev A) : LUM-065 compatibilité des modèles

**Fait (branche `cursor/lum-065-compatibilite-4106`, sur `main` après #168)**
- `test/compatibilite/modeles_compatibles_test.dart` : 1 000 séries (100 × 10 lignes), mini-corpus + `corpus.sqlite` (VM), Jean 3:16 (fils/Fils/fls vs Esprit).
- CI : `dart test -p vm,chrome -t compatibilite` ; timeout job 45 min ; `-x compatibilite` sur le `dart test` domain.
- #168 (LUM-063) fusionnée après CI + relecture.

**Suite pour Elie224** : relecture Djo de LUM-065 ; fusionner #169 si CI verte ; #170 CONFLICTING côté Djo ; ensuite LUM-037 / LUM-094.

**Pour Djo145** : relire LUM-065 ; restack #170 ; prioriser LUM-064 / banque active (LUM-084–085) pour remplacer la banque de secours du test.

---
## 2026-12-09 — LUM-048 ORDRE (correctif revue Djo #178)

- `generateOrder` déduplique les libellés d’une suite (D24) ; filet `items` uniques.
- `generatorVersion` → `2`.
- Test `libellés en double` dans `ordre_test.dart`.
- Filet `DiscoverySeriesGenerator` + goldens : sur tip #186 (LUM-050+).


Ce fichier dit **où en est le projet** et **qui reprend quoi**. On le met à jour à la fin de chaque session de travail, dans la même pull request que le travail fait. Le plus récent est en haut.

**Règles de passation**
1. On ne laisse jamais un ticket « à moitié » sans le dire ici : ce qui est fait, ce qui reste, sur quelle branche.
2. Le travail part toujours dans une pull request ; l'autre développeur la relit **avant** la fusion (c'est aussi la « relecture croisée » demandée par plusieurs tickets).
3. Avant de commencer, on lit la dernière entrée de ce fichier, puis on vérifie dans le ticket que ses dépendances (« Dépend de ») sont terminées.
4. L'ordre de travail de chacun est dans `docs/Lumiere-Tickets.md`, section 1, « Ordre conseillé en J1 ».

---
## 9 décembre 2026 — Elie224 (Dev A) : correctif ORDRE (revue Djo #178)

**Fait (branche `cursor/lum-053-perf-ci-4106`, tip #186)**
- `generateOrder` : un libellé unique par suite (D24) ; `null` si ambigu.
- `DiscoverySeriesGenerator` : filet `questionProblems` avant d’accepter une question.
- `generatorVersion` → `2` ; goldens régénérés (dont `order.json`).

**Suite pour Elie224** : attendre restack `#156` sur `main` ; LUM-065 ensuite.

**Pour Djo145** : revalider #178 / tip #186 après ce correctif.

---
## 9 décembre 2026 — Elie224 (Dev A) : revue locale + CI tip 053

**Fait**
- Revue croisée Elie/Djo + batterie de tests tip `#184` (domain 172/143, golden, perf, mobile).
- Props Glados marquées `@TestOn('vm')` (Random JS refuse max=0).

**Suite pour Elie224** : relecture PRs Djo `#152`–`#168` ; LUM-065 dès que 063/071/083 branchables.

**Pour Djo145** : fusionner `#130`→`#150`, résoudre `#156`, relire `#166` et échantillon `#171`→`#184`.

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-053, perf générateur

**Fait (branche `cursor/lum-053-perf-4106`, sur LUM-052)**
- Seuils GEN-10 dans `parametres` ; `measureSeriesGeneration` ; `dart test -t perf`.
- `apps/mobile/integration_test/perf_generateur_test.dart` + `docs/qualite/performances.md` (VM ≈ 22 ms/série).

**Suite pour Elie224** : bloqué sur Djo pour LUM-065 (063/071/083) et LUM-094 ; LUM-037 après 033–036.

**Pour Djo145** : relecture chaîne générateur ; prioriser 071→073 et validateur/encouragements pour débloquer 065.

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-052, tests golden du générateur

**Fait (branche `cursor/lum-052-golden-4106`, sur LUM-051)**
- 100 questions/patron dans `test/golden/*.json` ; `dart test -t golden`.
- `tool/update_golden.dart` refuse si `generatorVersion` n’a pas changé.

**Suite pour Elie224** : LUM-053 (perf, P1/J2) ou intégration ; relecture VF quand 036 est prêt.

**Pour Djo145** : relecture de la chaîne générateur (#171→#182).

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-051, séries de révision

**Fait (branche `cursor/lum-051-revision-4106`, sur LUM-050)**
- `DiscoverySeriesGenerator` gère aussi `SeriesKind.review` (GEN-09) : dus ≥ `REVISION_MIN`, longueur ≤ 10, autre patron si possible, empreintes jamais resservies.
- Tests `test/series/revision_test.dart` (fixtures ; LUM-073 fournit les dus en prod).

**Suite pour Elie224** : LUM-052 (golden) ; relecture VF quand 036 est prêt.

**Pour Djo145** : LUM-073 (Leitner) pour brancher les dus ; relecture #181 / #182.

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-050, séries de découverte

**Fait (branche `cursor/lum-050-decouverte-4106`, sur LUM-049)**
- `DiscoverySeriesGenerator` : candidats du niveau − vus, longueur de grille, redistribution GEN-08, contexte GEN-07, ≥2 trous/série.
- Grille : `patternWeightsForRow`, `seriesLengthForRow`, `fillPatternForRow`.
- Tests `test/series/decouverte_test.dart` + `test/proprietes/serie_prop_test.dart`.

**Suite pour Elie224** : LUM-051 (révision, après LUM-073) ; relecture VF quand 036 est prêt.

**Pour Djo145** : fusionner la chaîne d’annotations #143→#150 (restackée) puis la chaîne générateur #171→#180 ; relecture croisée de LUM-050.

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-049, patron VF

**Fait (branche `cursor/lum-049-vf-4106`, sur LUM-046)**
- `generateTrueFalse` : verset exact (D24), affirmation locuteur/mention, 50/50 selon la graine.
- Faux : autre entité même type, non homonyme, proximité 4.3 ; interdit si `sensible`.
- Tests `test/patterns/vf_test.dart` : passage exact, sensible, homonymes, 45–55 % sur 1 000.

**Suite pour Elie224** : LUM-050 (séries, après 027) ; relecture 50 questions VF quand 036 est prêt.

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-046, patron EPISODE

**Fait (branche `cursor/lum-046-episode-4106`, sur LUM-048)**
- `generateEpisode` : titres de péricopes, distracteurs selon 4.3, indisponible sans péricopes.
- Tests `test/patterns/episode_test.dart`.

**Suite pour Elie224** : LUM-049 (VF, après 036) ou LUM-050 (séries de découverte).

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-048, patron ORDRE

**Fait (branche `cursor/lum-048-ordre-4106`, sur LUM-047)**
- `generateOrder` : 3–5 événements d’une même séquence, écarts 4.3, mélange non identité.
- Supports = versets clés uniquement ; indisponible sans palier B / trop peu d’événements.
- Tests `test/patterns/ordre_test.dart` : ligne 4 (3) et ligne 10 (5).

**Suite pour Elie224** : LUM-046 (EPISODE, après 036), LUM-049 (VF, après 036), LUM-050.

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-047, patron QUI

**Fait (branche `cursor/lum-047-qui-4106`, sur LUM-045)**
- `generateWho` : variantes locuteur (« Qui a dit… ? ») et mention (« Qui est désigné ici ? »).
- Distracteurs même type, proximité 4.3, exclusion des noms affichés identiques et de `exclu_qui`.
- Passage = verset exact (D24) ; choix = noms affichés désambiguïsés.
- Tests `test/patterns/qui_test.dart` : Marc 8:29 (Pierre), Jean-Baptiste vs Jean apôtre.

**Suite pour Elie224** : LUM-048 (ORDRE), puis LUM-046 (EPISODE, après 036).

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-045, patron CHAPITRE

**Fait (branche `cursor/lum-045-chapitre-4106`, sur LUM-044)**
- `generateChapter` : énoncé avec forme génitive du livre, distracteurs par écarts 4.3, réduction du nombre de choix, indisponible si 1 chapitre.
- Tests `test/patterns/chapitre_test.dart` : Jude indisponible, Marc lignes 1 et 9, livre court.

**Suite pour Elie224** : LUM-047 / LUM-048 / LUM-046 (après 036) selon l’ordre J1.

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-044, patron TROU_LIBRE

**Fait (branche `cursor/lum-044-trou-libre-4106`, sur LUM-043)**
- `generateFillBlankTyped` : même masquage que TROU_CHOIX, réponse `TypingAnswerKey` (formes acceptées + sévérité de grille).
- Masquage partagé dans `fill_blank_shared.dart`.
- Tests `test/patterns/trou_libre_test.dart` : structure, sévérité lignes 4/6/9, reconstitution exacte du verset.

**Suite pour Elie224** : LUM-045 (CHAPITRE).

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-043, patron TROU_CHOIX

**Fait (branche `cursor/lum-043-trou-choix-4106`, sur LUM-042)**
- `generateFillBlankChoice` : trous pondérés, distracteurs par proximité (grille 4.3), mélange déterministe.
- Grille `gridRowSettings`, vivier `buildDistractorPool`, distance d'édition.
- Tests `test/patterns/trou_choix_test.dart` (déterminisme, choix, catégories, proximité 1/6/9, 1 000 graines).
- Grille de relecture `docs/relectures/trou_choix_Mark.csv` (50 questions Marc 1–4, `questionProblems` vide).

**Suite pour Elie224** : LUM-044 (TROU_LIBRE) ou LUM-045 (CHAPITRE).

---
## 9 décembre 2026 — Elie224 (Dev A) : LUM-042, graine / PRNG / empreinte

**Fait (branche `cursor/lum-042-prng-4106`, sur LUM-041)**
- `packages/domain/lib/generator/` : `Prng` (Mulberry32, 32 bits masqués), `seriesSeed` / `questionSeed` (GEN-02), `generatorVersion = '1'`.
- Empreinte : déjà `questionFingerprint` (LUM-040 / D24) — non dupliquée.
- Tests : `test/determinisme/prng_test.dart` (10 000 valeurs de référence, χ², VM+Chrome) ; `test/proprietes/prng_prop_test.dart` (glados).
- CI : étape `dart test -p vm,chrome -t determinisme`.

**Suite pour Elie224** : LUM-043 (TROU_CHOIX), puis LUM-045.

---

## 9 décembre 2026 — Elie224 (Dev A) : LUM-041, accès au corpus

**Fait (branche `cursor/lum-041-acces-corpus-4106`, sur `lum-040-domaine`)**
- `SqlCorpusRepository` + `SqlReader` dans `packages/domain/lib/corpus/` (lecture du schéma 3.4 d via `package:sqlite3` en tests ; Drift viendra en LUM-091/092).
- Fixture `packages/domain/test/fixtures/mini_corpus.sqlite` : Marc 1 à 4 (149 versets), **générée par le vrai pipeline** (`PalierA.reduire` + `construireCorpus`). Régénérer : `cd packages/corpus_tools && dart run tool/build_fixture_mini_corpus.dart`.
- Batterie commune `test/corpus/corpus_contract_test.dart` : `InMemoryCorpus.markSample` et `SqlCorpusRepository` passent les mêmes tests.

**Pour Djo145** : relecture de la PR ; le mini-corpus provisoire de LUM-008 pourra basculer sur cette fixture (LUM-094).

**Suite pour Elie224** : LUM-042 (PRNG / empreinte), puis LUM-043 / LUM-045.

---

## 9 décembre 2026 — Elie224 (Dev A) : restack chaîne annotation + LUM-016

**Fait**
- Rebase de `lum-023`…`lum-028` sur `lum-031-preannotation` (après LUM-032) : conflits de #144 résolus.
- `lum-016-corpus` restackée sur le nouveau `lum-028-echantillon` : construction LUM-016 + `data/livres.yaml` (LUM-014) + correctifs de revue, en gardant les commandes LUM-032.

**Suite** : fusionner #143 → #150 dans l’ordre ; puis LUM-050.
---

## 9 décembre 2026 — Djo145 (Dev B) : LUM-074, cas limites de la progression

**Fait (branche `lum-074-cas-limites`, partie de `lum-063-validation`)**
- `packages/domain/lib/progress/series_lifecycle.dart` :
  - `SeriesStore` (interface) et `InMemorySeriesStore` (tests) : la série est enregistrée **entière**, questions comprises, dès son démarrage ; Drift viendra avec LUM-091 et LUM-092 ;
  - `seriesStarted()` (avec la graine et le nombre de questions), `seriesCompleted()`, `seriesAbandoned()`, `bookReset()` : les événements, construits au même endroit ;
  - `resumeIndex()` et `unansweredQuestions()` : reprise sur la première question sans réponse (PROG-10) ;
  - `ResetConfirmation` : la double confirmation de la remise à zéro (PROG-12), pour l'écran des paramètres.
- `test/progression/cas_limites_test.dart` : les 8 cas limites de la section 11 de la feuille de route, plus la double confirmation.

---

## 9 décembre 2026 — Djo145 (Dev B) : LUM-063, validateur des réponses

**Fait (branche `lum-063-validation`, partie de `lum-062-noms-propres`)**
- `packages/domain/lib/validator/lexical_answer_validator.dart` : `LexicalAnswerValidator`, l'implémentation d'`AnswerValidator` (LUM-040), construite avec le `ProperNameLexicon` du corpus.
  - Choix, remise en ordre, vrai ou faux : simple comparaison.
  - Saisie : chaque trou est évalué séparément ; juste seulement si tous les trous le sont (D24), avec `correctBlanks` trou par trou. Ordre des mots ignoré en sévérité souple, exigé en normale et stricte.
  - Garde-fous, à toutes les sévérités : négation ajoutée ou absente, nom propre en trop.
  - Retour : réponse attendue, mots manquants, mots en trop, versets de référence.
- `test/validateur/validation_test.dart` : les cas du ticket, plus la bonne réponse de chaque question du faux générateur.
- Le validateur est complet (LUM-060 à 063). Reste LUM-064 : le corpus de 300 cas annotés.

---

## 10 décembre 2026 — Djo145 (Dev B) : LUM-099, série de révision

**Fait (branche `lum-099-revision`, partie de `lum-096-ecran-livre`)**
- `SessionSerie.ouvrirRevision` : reprend la révision en cours, sinon exige 5 versets dus (PROG-09), puis demande au générateur une série `review` sur ces versets, sans reposer une question déjà posée (GEN-09). Découverte et révision partagent le même déroulement (réponses au journal, reprise, abandon).
- `packages/domain`, `seriesReport` : pour une révision, les versets qui avancent d'une boîte, ceux qui sont acquis (dernière boîte) et ceux qui reviennent en boîte 1. `seriesEncouragementContexts` envoie « révision terminée » au lieu de « série validée ».
- `VueBilan` : bilan propre à la révision (« Révision terminée », score, lignes des boîtes ; ni seuil ni pourcentage du livre, qu'une révision ne change pas). Pour une découverte, une ligne dit combien de versets manqués seront à revoir.
- `EcranSerie.revision` remplace l'écran provisoire. Si la révision ne peut pas s'ouvrir, l'écran dit pourquoi : pas encore 5 versets à revoir, ou pas de nouvelle question à poser sur ces versets.
- Accueil : un bouton par livre qui a une révision à proposer (« Marc : 10 versets à revoir »), en plus du bouton de l'écran livre.
- Tests : `test/series/revision_session_test.dart`, `test/ui/revision_test.dart`, `test/ui/bilan_test.dart` ; `domain` : groupe « révision : les boîtes » de `test/progression/bilan_serie_test.dart`.
- **Vu dans Chrome** (vrai corpus de Marc, horloge avancée de 2 jours après une série manquée) : l'accueil et l'écran livre proposent « 10 versets à revoir », et l'écran de révision s'ouvre.
- **Limite jusqu'à LUM-094** : le générateur provisoire (`FakeSeriesGenerator`) n'a que 7 questions, toutes déjà posées quand une révision devient possible. Dans l'application, la révision affiche donc « Pas de nouvelle question à poser sur ces versets pour l'instant. Ils restent à revoir. ». Une révision jouée de bout en bout n'est vérifiée que par les tests (générateur de test). À revoir dans le navigateur dès que le vrai générateur est branché.

**Suite** : LUM-094 avec Elie224 (vrai générateur dans `generateurProvider`), puis LUM-093 et LUM-103.

---

## 10 décembre 2026 — Djo145 (Dev B) : LUM-096, écran livre

**Fait (branche `lum-096-ecran-livre`, partie de `lum-098-retour-bilan`)**
- `apps/mobile/lib/livre/etat_livre.dart` : l'état d'un livre pour son écran, calculé avec les règles du domaine (LUM-072, LUM-073), rien n'est recalculé dans l'interface : état de chaque niveau, série à continuer, dernière série (score, validée, non validée ou abandonnée), séries validées, versets à revoir.
- `lib/ui/livre/vue_livre.dart` : progression (« 10 versets vus sur 138 (7 %) »), une carte par niveau avec une icône et un mot (lisibles sans les couleurs), « Continuer » ou « Nouvelle série », et pour un niveau verrouillé « Validez 2 séries du niveau précédent pour l'ouvrir. ». Le bouton de révision n'apparaît qu'à partir de 5 versets dus (PROG-09) ; il mène à l'écran de révision, encore provisoire (LUM-099).
- `etatDuLivreProvider` : l'écran livre relit son état dès qu'une série change le journal (début, réponse, fin, abandon).
- Tests : `test/ui/livre_test.dart` (un test par état de niveau), `test/livre/etat_livre_test.dart`, et `test/app/routes_test.dart` qui tourne maintenant sur des données en mémoire.
- **Vu dans Chrome** (vrai corpus de Marc) : livre → série → bilan → retour au livre, qui affiche « En cours », « Dernière série : 0/7, non validée. » et « 7 % ».
- À savoir : avec l'extrait de test (`InMemoryCorpus.markSample`), le niveau 1 a moins de 10 versets ; il est donc « terminé » d'emblée (PROG-07). C'est la règle, pas un défaut.

**Suite** : LUM-099 (révision), puis LUM-094 avec Elie224 (vrai générateur, maintenant dans `main`).

---

## 10 décembre 2026 — Djo145 (Dev B) : LUM-098, retour, bilan et encouragements

**Fait (branche `lum-098-retour-bilan`, partie de `lum-097-ecran-question`)**
- `packages/domain` :
  - `progress/series_report.dart` : `seriesReport` (score, seuil de la ligne de grille, validée ou non, pourcentage du livre avant et après, paliers nouveaux, niveaux ouverts ou terminés), `milestoneEvents` (un `MilestoneEvent` par palier : un palier n'est célébré qu'une fois), `seriesEncouragementContexts` (palier le plus haut, niveau ouvert, série, niveau terminé) ;
  - `progress/book_facts.dart` : `loadBookFacts` tire les `BookFacts` du corpus ;
  - `CorpusRepository.encouragements()` (**interface modifiée, à relire par Elie224**) et `BankEncouragementEngine.published` : la banque publiée dans le corpus ;
  - contrôle de la banque : **60 caractères** sous une question, **140** ailleurs, variables remplacées par leur valeur la plus longue (guide éditorial § 2), pour les messages actifs.
- `apps/mobile` : `CarteRetour` (statut lisible sans les couleurs : coche ou croix et un mot, annoncés aux lecteurs d'écran ; réponse attendue, mots manquants ou en trop, verset et référence, encouragement), `VueBilan` (score, seuil, pourcentage avant et après, palier, niveaux, 2 encouragements au plus). `SessionSerie` inscrit `EncouragementShownEvent` et `MilestoneEvent` ; à la reprise, le score compte les réponses déjà données et une série entièrement répondue se termine.
- **La banque publiée est vide** : les 10 messages de `data/encouragements/banque.yaml` sont des brouillons inactifs (LUM-084, LUM-085). L'application n'affiche alors **aucun** message, jamais un texte non relu. Le brouillon `question_incorrect_01` fait 61 caractères : à raccourcir à la rédaction.
- Tests : `test/ui/retour_test.dart`, `test/ui/bilan_test.dart`, `test/series/bilan_session_test.dart` ; `domain` : `test/progression/bilan_serie_test.dart`.
- **Vu dans Chrome** (version compilée, vrai corpus de Marc) : une série entière jouée jusqu'au bilan (« 0/7 », « Série non validée », seuil, « Marc : 0 % avant cette série, 7 % maintenant »), retour de chaque mode avec l'icône et la phrase.

**Suite** : LUM-099 (révision), LUM-096 (écran livre), puis LUM-094 avec Elie224 (vrai générateur).

---

## 10 décembre 2026 — Djo145 (Dev B) : LUM-097, écran question

**Fait (branche `lum-097-ecran-question`, partie de `lum-092-donnees-web`)**
- `apps/mobile/lib/ui/question/` : `VueQuestion` (progression « 3/7 », passage avec ses trous, versets de contexte en gris, référence cachée jusqu'à la réponse, retour après la réponse avec le verset entier et sa référence) et les 4 modes : `ReponseChoix` (A, B, C, D, puis Valider), `ReponseSaisie` (un champ par trou, sans correction automatique, Entrée valide), `ReponseOrdre` (glisser-déposer et boutons ↑ ↓), `ReponseVraiFaux` (deux grands boutons).
- `apps/mobile/lib/series/session_serie.dart` : `SessionSerie` démarre ou **reprend** la série de découverte (LUM-074), inscrit chaque réponse au journal **au moment de la validation**, puis la fin ou l'abandon. Profil local unique avant J5 (D1).
- `lib/providers/jeu.dart` : générateur **provisoire** = `FakeSeriesGenerator` (comme le prévoit le ticket) ; le vrai générateur d'Elie224 le remplacera dans LUM-094. Validateur = `LexicalAnswerValidator` avec le lexique du corpus.
- `EcranSerie` relié (Abandonner avec confirmation). Le bilan détaillé vient avec LUM-098.
- Tests : `test/ui/question_*_test.dart` (4 modes, toucher et clavier) et `test/series/session_serie_test.dart`. Vu dans Chrome sur une version compilée (série de Marc, texte exact).
- `--platform chrome` : bloqué sur ce poste (problème connu, l'iframe de test ne démarre pas) ; à lancer par Elie224 dans son environnement.

---

## 9 décembre 2026 (soir) — Djo145 (Dev B) : LUM-092, couche de données Web

**Fait (branche `lum-092-donnees-web`, partie de `lum-091-donnees-android`)**
- `apps/mobile/web/` : `sqlite3.wasm` (publication `sqlite3-3.9.3`, même version que le paquet, SHA-256 vérifié) et `drift_worker.js` (compilé depuis `tool/drift_worker.dart`). Procédure de mise à jour dans `apps/mobile/README.md`.
- `lib/data/open_data_layer_web.dart` : corpus en base `corpus-<version>` du navigateur, téléchargé une seule fois avec suivi de progression, anciennes versions supprimées ; base `lumiere-utilisateur` ; demande de stockage persistant. Le numéro de schéma est inscrit dans l'en-tête du corpus (`withUserVersion`) : Drift n'y écrit rien.
- Interface : écran de chargement avec barre de progression (Web), bandeau unique si le stockage persistant est refusé, diagnostic dans les paramètres (debug ou `--dart-define=LUMIERE_DIAGNOSTIC=true`).
- **Vérifié dans Chrome** (version compilée, Chrome sans fenêtre piloté) : OPFS avec COOP/COEP, IndexedDB sans ; corpus lu (Marc 4:39, texte exact) ; journal conservé d'un lancement du navigateur à l'autre. **Hors ligne : ne démarre pas** (pas de service worker de cache) ; documenté, à décider avec LUM-103.
- Reste à faire à la main : **Firefox et Safari** (macOS, iPhone) ; le test `integration_test/web_persistance_test.dart` se lance avec `flutter drive -d chrome` et chromedriver.

---

## 9 décembre 2026 — Djo145 (Dev B) : LUM-091, couche de données Android

**Fait (branche `lum-091-donnees-android`, partie de `lum-074-cas-limites`, avec `lum-090-squelette` fusionnée)**
- `apps/mobile/assets/corpus/` : le mini-corpus (LUM-008) et son manifeste, au format de `build/manifest.json`. `corpus_tools/tool/build_mini_corpus.dart` les écrit ; un test vérifie qu'ils sont identiques à la fixture de `domain`.
- `apps/mobile/lib/data/` :
  - `corpus_installer.dart` : copie le corpus des assets en `corpus-<version>.sqlite` seulement si sa version change (fichier temporaire renommé à la fin), puis supprime les anciennes versions ; `user.sqlite` n'est jamais touché ;
  - `corpus_database.dart` : le corpus ouvert **en lecture seule** dès la connexion (`PRAGMA query_only`), lu par `SqlCorpusRepository` (domain) via `DriftSqlReader` ;
  - `user_database.dart` : `user.sqlite` sur Drift (tables `events` et `series`), en arrière-plan (`NativeDatabase.createInBackground`), schéma versionné dans `drift_schemas/` ;
  - `drift_stores.dart` : `DriftEventStore` (journal en ajout seul) et `DriftSeriesStore` (séries entières, LUM-074) ;
  - `open_data_layer.dart` : `openDataLayer()`, avec un export conditionnel (Android ici, Web dans LUM-092) ; fournisseur Riverpod `coucheDonneesProvider`.
- Tests : `test/data/` (copie du corpus, magasins Drift, mise à jour du corpus, lecture seule, migration) et `integration_test/mise_a_jour_corpus_test.dart`, **réussi sur l'émulateur Android** (Pixel, API 36).
- Pour un nouveau schéma de `user.sqlite` : augmenter `schemaVersion`, écrire la migration, puis `dart run drift_dev make-migrations` dans `apps/mobile`.

**Suite** : LUM-092 (couche de données Web).

---

## 9 décembre 2026 — Djo145 (Dev B) : LUM-074, cas limites de la progression

**Fait (branche `lum-074-cas-limites`, partie de `lum-063-validation`)**
- `packages/domain/lib/progress/series_lifecycle.dart` :
  - `SeriesStore` (interface) et `InMemorySeriesStore` (tests) : la série est enregistrée **entière**, questions comprises, dès son démarrage ; Drift viendra avec LUM-091 et LUM-092 ;
  - `seriesStarted()` (avec la graine et le nombre de questions), `seriesCompleted()`, `seriesAbandoned()`, `bookReset()` : les événements, construits au même endroit ;
  - `resumeIndex()` et `unansweredQuestions()` : reprise sur la première question sans réponse (PROG-10) ;
  - `ResetConfirmation` : la double confirmation de la remise à zéro (PROG-12), pour l'écran des paramètres.
- `test/progression/cas_limites_test.dart` : les 8 cas limites de la section 11 de la feuille de route, plus la double confirmation.

---

## 9 décembre 2026 — Djo145 (Dev B) : LUM-063, validateur des réponses

**Fait (branche `lum-063-validation`, partie de `lum-062-noms-propres`)**
- `packages/domain/lib/validator/lexical_answer_validator.dart` : `LexicalAnswerValidator`, l'implémentation d'`AnswerValidator` (LUM-040), construite avec le `ProperNameLexicon` du corpus.
  - Choix, remise en ordre, vrai ou faux : simple comparaison.
  - Saisie : chaque trou est évalué séparément ; juste seulement si tous les trous le sont (D24), avec `correctBlanks` trou par trou. Ordre des mots ignoré en sévérité souple, exigé en normale et stricte.
  - Garde-fous, à toutes les sévérités : négation ajoutée ou absente, nom propre en trop.
  - Retour : réponse attendue, mots manquants, mots en trop, versets de référence.
- `test/validateur/validation_test.dart` : les cas du ticket, plus la bonne réponse de chaque question du faux générateur.
- Le validateur est complet (LUM-060 à 063). Reste LUM-064 : le corpus de 300 cas annotés.

---

## 9 décembre 2026 — Djo145 (Dev B) : LUM-062, noms propres et noms voisins

**Fait (branche `lum-062-noms-propres`, partie de `lum-061-distance`)**
- `packages/domain/lib/validator/proper_names.dart` : `ProperNameLexicon`, construit à partir de `CorpusRepository.properNames()`. `accepts()` / `check()` : une faute au plus sur un nom propre ; accents, majuscules et ponctuation ignorés ; variantes acceptées sans faute ; **anti-confusion** (refus si la saisie est aussi proche d'un autre nom) ; deux noms qui ne diffèrent que par l'accent (Saul, Saül) : taper exactement l'autre est refusé.
- `test/validateur/noms_propres_test.dart`, sur le vrai `data/lexiques/noms_propres.yaml` sans les entrées `a_verifier` : les critères du ticket et 20 paires de noms voisins extraites automatiquement.

**Pour Elie224 (corpus, avant la tranche verticale)** :
- la table `proper_names` de `corpus.sqlite` contient encore les entrées `a_verifier` (« Heureux », « Pause », « O », « Amen » en `personne`) : à exclure, comme pour l'éligibilité ;
- sa clé `forme_norm` fusionne Saul et Saül (le roi disparaît) : proposition, clé `(forme_norm, canonique)` ;
- « Marthe » est encore `a_verifier` dans le lexique : à valider (relecture J2).

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-061, distance et seuils

**Fait (branche `lum-061-distance`, partie de `lum-060-saisie`)**
- `packages/domain/lib/validator/distance.dart` : `typoDistance()` (Damerau-Levenshtein, variante « alignement de chaînes optimal », sur les caractères Unicode), `typoTolerance(sévérité, mot attendu)` et `isWithinTolerance()`.
- `parametres.dart` et `docs/parametres.md` : `typoToleranceBySeverity` (souple 0/1/2, normal 0/1/1, strict 0/0/1 pour ≤ 4, 5 à 8, ≥ 9 lettres), `shortWordMaxLength`, `mediumWordMaxLength`, `properNameMaxTypos` (1, pour LUM-062).
- Tests : `distance_test.dart` (moise/mosie = 1, abraham/abram = 2, symétrie et bornes sur 1 000 paires), `seuils_test.dart` (chaque cellule, à chaque bord).

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-060, normalisation de la saisie

**Fait (branche `lum-060-saisie`, partie de `lum-083-selection`)**
- `packages/domain/lib/validator/typed_input.dart` : `TypedInput` découpe une réponse tapée sur les espaces et les apostrophes, normalise chaque morceau avec `normaliser()` (la même fonction que le corpus), garde la saisie d'origine et la forme affichée de chaque mot. `meaningfulForms` retire les mots vides mais garde toujours les négations.
- `lexicons.dart` : copie de `data/lexiques/mots_vides.txt` et `negations.txt` (le validateur tourne dans l'application, sans accès à `data/`) ; `test/validateur/lexicons_test.dart` échoue si un fichier change sans la copie.
- `test/validateur/typed_input_test.dart` : 40 cas.

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-083, sélection des encouragements

**Fait (branche `lum-083-selection`, partie de `lum-073-leitner`)**
- `packages/domain/lib/encouragements/selection.dart` : `BankEncouragementEngine`, l'implémentation d'`EncouragementEngine` (LUM-040), selon les 7 étapes de la section 4.6 b :
  - seuls les messages actifs **et relus** sont utilisés ; un message n'est admissible que si ses conditions sont vraies et que toutes ses variables ont une valeur ;
  - les 5 derniers messages affichés pour ce déclencheur sont écartés ; s'il ne reste rien, un message générique (sans condition) sert de repli ;
  - choix par `stableHash(eventId)` (FNV-1a, même résultat sur la VM et dans Chrome) ;
  - `selectForEvents()` : 2 messages au plus, dans l'ordre palier, niveau ouvert, série, niveau terminé ;
  - `shownEvent()` : l'événement à enregistrer après l'affichage.
- `bankProblems()` exige maintenant un message actif générique pour chaque déclencheur qui a des messages actifs (repli, ENC-05).

**Pour LUM-084** : chaque déclencheur a besoin d'au moins un message générique relu, sinon le build échoue.

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-073, révision Leitner

**Fait (branche `lum-073-leitner`, partie de `lum-072-niveaux`)**
- `packages/domain/lib/progress/leitner.dart` : `applyLeitner()` (appelé par la projection), `revisionQueue()`, `dueItems(livre, maintenant)`, `isReviewAvailable()` (au moins 5 versets dus).
  - Faux, en découverte ou en révision : boîte 1, à revoir le lendemain. Juste en révision : boîte suivante (1, 3, 7, 14, 30 jours) ; sortie après la boîte 5. Juste en découverte : pas de révision.
  - Échéances calculées depuis `occurredAt` ; la révision ne change ni le pourcentage ni les niveaux ; une remise à zéro vide la file.
- `journal_progress_tracker.dart` : `JournalProgressTracker`, l'implémentation de l'interface `ProgressTracker` de LUM-040 (versets vus, progression, état d'une série, révision, nouveaux paliers).
- `test/progression/leitner_test.dart` : simulation sur 60 jours (échéances aux jours 1, 4, 11, 25 et 55, puis sortie), échec en boîte 4, heure de l'appareil, aucun effet sur la couverture.

**Pour Elie224** : LUM-051 (séries de révision) peut lire `dueItems()` et `RevisionItem.lastPatternId` / `lastFingerprint` (GEN-09).

**Suite pour Djo145** : LUM-083 (sélection des encouragements), puis le validateur (LUM-060 à 063) et la couche de données (LUM-091, 092).

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-072, niveaux et validation des séries

**Fait (branche `lum-072-niveaux`, partie de `lum-071-projections`)**
- La projection suit maintenant chaque série (`SeriesRecord` : type, niveau, rang, issue, réponses par empreinte ; seule la première réponse à une question compte ; une série terminée ne change plus).
- `packages/domain/lib/progress/levels.dart` : `seriesScore()`, `reachesThreshold()` (60/70/75 %, en entiers), `seriesStateOf()`, `isExhausted()` (moins de 10 versets nouveaux, 5 pour un livre à un seul niveau), `bookProgress()` (niveaux ouverts, épuisés, séries validées, état du livre), `levelStates()` (verrouillé, ouvert, en cours, terminé), `canStartDiscoverySeries()` et `discoverySeriesInProgress()` (une seule série de découverte à la fois par niveau).
- `test/progression/niveaux_test.dart` : chaque transition.

**Point à trancher avec Elie224 (GEN-04)** : un niveau est épuisé quand il reste moins de 10 versets nouveaux (5 pour un livre à un seul niveau). Ces derniers versets ne sont alors jamais servis en découverte, et la plupart des livres ne peuvent jamais atteindre 100 %. Proposition : quand il reste moins que le minimum, le générateur les ajoute à la dernière série possible du niveau (ou sert une dernière série courte). À décider dans LUM-050.

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-071, projections

**Fait (branche `lum-071-projections`, partie de `lum-081-encouragements`)**
- `packages/domain/lib/progress/` :
  - `user_state.dart` : `UserState` et `BookState` (versets vus avec date et niveau de la première réponse, paliers déjà affichés, et tous les événements du livre) ;
  - `projection.dart` : `projectJournal()` (tout le journal) et `applyEvent()` (incrémental). Un événement arrivé en retard fait rejouer son livre : le résultat reste identique. `exactPercentage()`, `pendingMilestones()` (paliers franchis, sans `MilestoneEvent`), `coverageProgress()`.
- Règles : tous les versets supports sont vus, juste ou faux (D12) ; le contexte n'est jamais marqué ; seuls les versets éligibles comptent (D4) ; pourcentage exact, affiché arrondi à l'inférieur ; une remise à zéro ignore les événements antérieurs du livre, sans effacer le journal.
- Tests : `test/progression/projection_test.dart` et `test/proprietes/projection_prop_test.dart` (600 journaux aléatoires à graine fixe, comme `allocation_prop_test.dart`, plutôt que glados).

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-081, format de la banque d'encouragements

**Fait (branche `lum-081-encouragements`, partie de `lum-070-journal`)**
- `data/encouragements/banque.yaml` : format commenté en tête (clés en anglais, D24 : `id`, `trigger`, `conditions`, `text`, `reviewed_by`, `reviewed_on`, `active`). Contient les 10 exemples de la section 4.6, en **brouillons inactifs** : aucun n'est relu, donc aucun ne s'affiche. Un message par déclencheur au moins.
- `packages/domain/lib/encouragements/` :
  - `bank.dart` : `EncouragementMessage` et `EncouragementConditions` ;
  - `render.dart` : `renderEncouragement()` remplace les variables de la liste fermée (ENC-03) et applique la typographie du guide éditorial (apostrophe ’, espaces insécables). Variable inconnue → erreur ; variable sans valeur → erreur (jamais d'accolade à l'écran) ;
  - `bank_checks.dart` : `bankProblems()` (id en double, variable inconnue, message actif non relu, conditions incohérentes).
- `corpus_tools encouragements check` (aussi dans la CI) et `corpus_tools build` : échec si la banque a un problème ; seuls les messages actifs entrent dans la table `encouragements` de `corpus.sqlite`.

**Suite** : rédiger les messages (LUM-084), les faire relire par quelqu'un d'autre que l'auteur (LUM-085), puis la sélection (LUM-083). Le guide éditorial (PR #154) parle encore de `relu_par`, `relu_le` et `actif` : à mettre à jour dans sa branche.

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-070, journal en ajout seul

**Fait (branche `lum-070-journal`, partie de `lum-008-mini-corpus`)**
- `packages/domain/lib/journal/event_store.dart` : l'interface `EventStore` — `append`, `appendAll` (idempotents : un `eventId` déjà présent est ignoré), `all`, `byBook`. **Aucune méthode de modification ni de suppression.** Ordre de lecture : date, puis `eventId` ; il ne dépend pas de l'ordre d'arrivée. `appendAll` sert aussi à l'import d'une sauvegarde (union des journaux, CLI-05).
- `event_id.dart` : `newEventId()`, UUID v4 aléatoire (`Random.secure`).
- Chaque événement porte maintenant les versions du corpus et du générateur (le ticket le demande ; seul `AnswerEvent` les avait dans LUM-040).
- `lib/testing/in_memory_event_store.dart` : `InMemoryEventStore`, pour les tests.
- `test/journal/event_store_test.dart` : passe aussi dans Chrome.

**Suite** : l'implémentation Drift viendra avec LUM-091 et LUM-092 ; les projections (LUM-071) lisent `EventStore.byBook`.

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-008, mini-corpus provisoire

**Fait (branche `lum-008-mini-corpus`, partie de `lum-040-domaine`)**
- `packages/domain/test/fixtures/mini_corpus_provisoire.sql` et `.sqlite` : Marc 1 à 4 (149 versets, 138 éligibles), au schéma de la section 3.4 d.
  - **Rien n'est recopié à la main** : le texte, les mots masquables, la notoriété, la difficulté et le lexique viennent du vrai `corpus.sqlite`. Les niveaux 1 à 5 deviennent le niveau 1, les niveaux 6 à 10 le niveau 2.
  - Palier B, en exemple : 3 entités, 3 mentions, 2 locuteurs, une péricope par chapitre (titres de la Segond) et un événement par chapitre (citations exactes). Positions calculées sur le texte.
  - Pour le refaire : `dart run corpus_tools build` (avec `data/livres.yaml`, PR #151), puis dans `packages/corpus_tools` : `dart run tool/write_mini_corpus_sql.dart` et `dart run tool/build_mini_corpus.dart`. Le `.sqlite` est reproductible à l'octet près.
- `packages/domain/lib/corpus/` : `SqlCorpusRepository`, le seul endroit qui traduit les tables du corpus en modèles, sur une petite interface `SqlReader`. L'application la fournira avec Drift (LUM-091, LUM-092) ; les tests, avec `sqlite3`. Il servira aussi pour le vrai corpus.
- Tests :
  - `mini_corpus_schema_test.dart` : tables, colonnes, index et clés du manifeste identiques au bloc SQL de la section 3.4 d. Il vérifie aussi `build/corpus.sqlite` quand il existe (c'est le cas : même schéma).
  - `sql_corpus_repository_test.dart` : lecture complète, positions et citations exactes.
  - `corpus_tools/test/mini_corpus_test.dart` : les 149 versets sont identiques à la source USFM.

**Reste** : le critère « se charge dans l'application, sur Android et dans Chrome » sera vérifié avec la couche de données (LUM-091, LUM-092), qui fournira le `SqlReader` sur Drift.

---

## 7 décembre 2026 — Djo145 (Dev B) : LUM-040, contrat du domaine

Elie224 a confié LUM-040 à Djo145. Les choix sont dans la fiche **D24**, à valider par Elie224 dans la PR.

**Fait (branche `lum-040-domaine`, partie de `lum-016-corpus`)**
- `packages/domain/lib/model/` : tous les modèles de la section 8, immuables, avec `==`, `copyWith` et JSON (`freezed` et `json_serializable`, clés en `snake_case`, dates en UTC). Code généré committé ; pour le régénérer : `fvm dart run build_runner build` dans `packages/domain` (sous Windows, ajouter `< /dev/null` dans Git Bash, sinon la commande attend).
- `question_checks.dart` : `questionProblems()`, le garde-fou de vérité. Le passage reconstitué avec la bonne réponse doit redonner **exactement** le verset ; une seule bonne réponse ; mode cohérent avec le patron.
- `questionFingerprint()` : empreinte GEN-03, indépendante des mauvais choix.
- `lib/ports/` : `CorpusRepository`, `SeriesGenerator`, `AnswerValidator`, `ProgressTracker`, `EncouragementEngine` (noms anglais, D24).
- `lib/testing/` : `InMemoryCorpus.markSample()` (Marc 1.1–3 et 4.35–41, texte copié par le lecteur USFM) et `FakeSeriesGenerator` (une question par patron, chacune sur un verset différent). À importer avec `package:domain/testing/testing.dart`.
- `lib/config/parametres.dart` et `docs/parametres.md` : tous les paramètres de la section 15.
- `.github/CODEOWNERS` : les deux développeurs sur `lib/model/` et `lib/ports/`.
- Documents mis à jour pour D24 (réponse juste ou fausse, VF sur une affirmation à propos du verset exact) : feuille de route (VAL-05, PROG-06, PROG-09, ENC-01, patron VF) et tickets (sections 4.4 à 4.6, LUM-040, 049, 063, 065, 072, 073, 084).

**Pour Elie224**
- Valider D24, en particulier le **nouveau VF** (LUM-049) : le verset n'est plus jamais modifié.
- `CorpusRepository` reste à compléter si LUM-041 a besoin d'autres requêtes.

**Suite pour Djo145** : LUM-008 (mini-corpus), puis LUM-070 et LUM-081.

---

## 8 décembre 2026 — Elie224 (Dev A) : LUM-033, LUM-035, LUM-015 (sans attendre Djo)

**Branche** : `cursor/lum-033-mentions-marc-4106` (partie de `lum-014-livres`).

**Fait**
- **LUM-033 (#33)** : les 577 mentions de Marc ne sont plus en `propose` — 572 `valide`, 5 `corrige`. Première relecture **Elie224** (2026-12-08). Cas tranchés sous 0,9 : `Seigneur` en 1:3, 5:19, 11:9, 12:11, 13:20 → `PERS:dieu` ; 11:3 → `PERS:jesus` ; `Simon` 1:36 → `PERS:simon-pierre`.
- **LUM-035 (#35)** : `evenements.yaml` — **77** événements (≥ 60), 5 séquences (`ministere-en-galilee`, `revelation-et-chemin`, `montee-a-jerusalem`, `semaine-a-jerusalem`, `passion-et-resurrection`). Première rédaction Elie224.
- **LUM-015 (#16)** : les 10 chapitres d'échantillon sont cochés dans `data/source/versification.md` (comptage des ancres Wikisource Segond 1910 = table). `corpus_tools check` : 0 anomalie.
- Contrôle : `corpus_tools annotations check` vert (livre encore `en_cours` : locuteurs / péricopes / sensibles pas validés).

**Reste**
- **Djo145** : seconde relecture LUM-033 (consigner son nom dans `livre.yaml` → `relecture_mentions.seconde`) et relecture des libellés LUM-035.
- **LUM-034 / LUM-036** : dépendent de LUM-032 (Djo) + validation des propositions locuteurs/péricopes.
- **LUM-031c** : mesure après seconde relecture de 033.
- **LUM-006** : reste l'UI projet GitHub (Auto-add, champs Priority/Size/Jalon, Blocked by) — pas automatisable ici sans droits projet.
- **LUM-041+** : toujours bloqué par LUM-040 (Djo).

**Suite pour Elie224** : attendre 040 pour 041 ; sinon aider la validation 034/036 dès que 032 est fusionnable.

---

## 5 décembre 2026 — Djo145 (Dev B) : relectures, LUM-014, 003, 090, 080 et 032

**Fait**
- **Relectures de la chaîne** :
  - approuvées : #130, #132, #133, #135, #136, #137, #138, #139, #140, #143, #146, #147, #148, #149, #150 ;
  - **changements demandés** :
    - **#142** : les entrées `a_verifier` sont consommées comme validées (« Heureux », « Pause »…), et « Fils » en début de phrase est classé titre divin ;
    - **#144** : les motifs `liste` et `genealogie` excluent Mc 10:35, 14:41, 15:33, Gn 2:2, Gn 4:1… ;
    - **#145** : les fragments « aujourd », « hui » et « quelqu », et les composés « est-ce », « lui-même », sont masquables.
- **Décision proposée (#139)** : Père, Fils, Esprit et Saint sont des titres divins **seulement hors début de phrase**.
- **LUM-014 (#15)** : `data/livres.yaml` (66 livres) et `test/livres_yaml_test.dart`, PR #151 sur `lum-016-corpus`. Le build `--check` passe avec les 66 livres : 31 170 versets, **24,8 Mo pour une limite de 25 Mo**.
- **LUM-007 (#9)** : poste de Djo145 prêt, `fvm flutter doctor -v` sans erreur (Flutter 3.50.1, SDK Android 36, émulateur `Pixel_API_36`). Sortie postée sur #9 : Elie224 peut fermer le ticket.
- **LUM-003 (#3)** : PR #152. Q6 : le POCO X5 5G de Djo145, un milieu de gamme, donc seuils divisés par deux (25 ms, 150 ms, 1,5 s). Q7 : 60/70/75 % et 2 séries validés.
- **LUM-090 (#76)** : PR #153, sur `main`. Squelette de l'application : Riverpod (avec générateur), go_router et les 8 routes, localisation en français, thèmes clair et sombre (couleur provisoire jusqu'à LUM-106), écran d'erreur global avec « Signaler ». 17 tests. L'application a été lancée sur l'émulateur Android et dans Chrome. Avec Flutter 3.50, les délégués de traduction doivent venir de `material_ui` (voir la PR).
- **LUM-080 (#69)** : PR #154, sur `main`. `docs/guide_editorial.md`. Il reste à le faire valider par Elie224 et par un relecteur extérieur.
- **LUM-032 (#32)** : PR #155, sur `lum-031-preannotation`. Pré-annotateurs des locuteurs (paroles `\wj`, puis verbes de parole) et des péricopes. Les propositions de Marc sont au statut `propose`. Le format reçoit un champ `statut`, facultatif, pour les péricopes.

**En attente**
- Elie224 : corriger #142, #144 et #145, puis fusionner la chaîne dans l'ordre. #151 vient après #150.
- LUM-040 (#41) ensemble : lundi 7 décembre au soir, heure à confirmer par Elie224.
- Elie224 : relire #152, #153, #154 et #155, et lancer `fvm flutter test --platform chrome` dans `apps/mobile` (bloqué sur le poste de Djo145, même pour un test vide).

**Suite pour Djo145** : LUM-040 lundi, puis 008 → 070 → 081 → 060… Presque tous les tickets de Dev B en J1 attendent LUM-040. Ceux qui ne l'attendaient pas sont faits (003, 007, 014, 080, 090, 032), sauf LUM-035 (événements de Marc, un travail de contenu à faire avec le relecteur).

---

## 5 décembre 2026 — Elie224 (Dev A) : revue de LUM-023 à LUM-016

**Corrigé (branche `lum-016-corpus`)**
- `data/lexiques/mots_vides.txt` : « sont » manquait, alors que toutes les autres formes d'« être » et d'« avoir » y sont (« est », « ont », « furent »…). Il apparaissait donc parmi les mots masquables (Marc 2:9). Les nombres d'éligibles, de niveaux et de mots masquables bougent légèrement.
- `docs/relectures/Mark.csv` regénéré (même graine, 2026) avec le lexique corrigé.
- `corpus_tools sample` lit maintenant le texte et les lexiques comme le corpus (`lireVersetsCorpus`, `LexiquesPalierA`), au lieu d'une copie du code.
- Le script qui a produit `data/source/openbible/correspondance_kjv.tsv` est versionné : `packages/corpus_tools/tool/correspondance_kjv.py` (il était resté hors du dépôt). Il redonne exactement la table actuelle.
- Commentaire de `masquablesEnJson()` corrigé : le corpus utilise le format court de `masquablesCorpusJson()`.
- Simplification, sans changement de comportement :
  - `palier_a.dart` gagne `textesVersets()`, `statutsEligibilite()` et `LexiquesPalierA.masquables()` ;
  - les commandes `noms-propres`, `annotations check`, `preannoter`, `eligibilite` et `sample` s'en servent, au lieu de relire chacune les fichiers USFM et les lexiques à sa façon ;
  - les tests `eligibilite`, `masquables`, `notoriete`, `allocation` et `sample` aussi ;
  - une ligne de plus de 80 caractères coupée dans `annotations.dart` et dans `bin/corpus_tools.dart`.

---

## 4 décembre 2026 (nuit) — Elie224 (Dev A) : LUM-016 (sans data/livres.yaml)

**Fait (branche `lum-016-corpus`, partie de `lum-028-echantillon`)**
- **LUM-016** : `fvm dart run corpus_tools build [--check]` écrit `build/corpus.sqlite` et `build/manifest.json`.
  - `lib/corpus/schema.dart` : le schéma de la section 3.4 d, recopié tel quel.
  - `lib/corpus/livres.dart` : lecture de `data/livres.yaml` au format du ticket LUM-014 (id, nom_court, nom_long, forme_nominale, forme_genitive, testament, categorie, rang). Le corpus ne contient que les livres de ce fichier : Marc seul suffit en J1.
  - `lib/corpus/construction.dart` : insertions dans l'ordre canonique, aucune date, `VACUUM` ; contrôle des clés étrangères ; manifeste (version, SHA-256, taille, livres, versets, éligibles, version de l'allocation).
  - `lib/annotation/palier_a.dart` : la chaîne LUM-023 à LUM-027 en un seul endroit, utilisée par `build` et par les commandes `eligibilite`, `notoriete`, `difficulte` et `allocation`.
  - `data/VERSION` : `0.1.0`.
  - `maskable_json` au format compact `[{d, f, c, s}]` (début, fin incluse, catégorie, score au centième) : la forme se déduit du texte. Sans cela, le fichier aurait dépassé 25 Mo. Section 3.4 d mise à jour.
  - CI : étape `build --check` et publication de `corpus.sqlite` en artefact, dès que `data/livres.yaml` existe.
- Tests `build_reproducible_test.dart` et `build_content_test.dart`, avec des métadonnées provisoires des 66 livres (`test/support/livres_provisoires.dart`, pour les tests seulement).
- Nouvelle dépendance : `sqlite3` (SQLite fourni par le paquet) ; `crypto` passe en dépendance normale.

**Reste** :
- `data/livres.yaml` (LUM-014, Djo145) : dès qu'il existe, `build` produit le vrai corpus.
- Palier B : les tables existent mais restent vides tant qu'aucun livre n'est `termine` (Marc est `en_cours`, LUM-033). L'import des entités, mentions, locuteurs, événements et péricopes viendra avec ces relectures.

**Suite pour Elie224** : LUM-040 avec Djo145 (contrat du domaine), qui débloque LUM-041 et LUM-042.

---

## 4 décembre 2026 (nuit) — Elie224 (Dev A) : LUM-028

**Fait (branche `lum-028-echantillon`, partie de `lum-027-allocation`)**
- **LUM-028** : `packages/corpus_tools/lib/annotation/echantillon.dart` et la commande `fvm dart run corpus_tools sample --livre X --n 50 --graine Y [--forcer]`.
  - Écrit `docs/relectures/<livre>.csv` (UTF-8 avec BOM, séparateur `;`) : id, texte, éligible, motif, mots masquables, puis « ok ? » et « commentaire » à remplir.
  - Tirage reproductible avec un générateur xorshift32 écrit dans le projet (l'algorithme de `Random` de Dart n'est pas garanti d'une version à l'autre) ; n versets, ou tous si le livre en a moins (LUM-029).
  - Refuse d'écraser un fichier existant sans `--forcer`.
  - Mode d'emploi pour les relecteurs : `docs/relectures/README.md`.
- Test `packages/corpus_tools/test/sample_test.dart` : même graine donne le même échantillon (avec des valeurs figées), nombre de lignes égal à n, CSV (BOM, en-tête, champs protégés), 50 versets de Marc.

**Suite pour Elie224** : LUM-016 dès que LUM-014 (Djo145) est livré ; relance faite sur #15.

---

## 4 décembre 2026 (nuit) — Elie224 (Dev A) : LUM-027

**Fait (branche `lum-027-allocation`, partie de `lum-026-difficulte`)**
- **LUM-027** : `packages/corpus_tools/lib/annotation/allocation.dart` (ANN-ALLOC-1 à 4).
  - `nbNiveaux = clamp(floor(N_éligibles / 30), 1, 10)` ; paramètres `versetsMinParNiveau` et `grilleLivreUnique` dans `parametres.dart` et `docs/parametres.md`.
  - Tri par (difficulté croissante, ordre du verset dans le livre), puis tranches contiguës de tailles égales à un près ; quand la division ne tombe pas juste, les premiers niveaux ont un verset de plus.
  - Ligne de grille `round(1 + (i − 1) × 9 / (n − 1))`, ligne 3 pour un livre à un seul niveau.
  - `versionAllocation = 1`, `niveauParVerset()` : prêts pour LUM-016, qui écrira `verse_annotations.level`, `level_allocation` et la version dans le manifeste (le point 4 du ticket se fait donc à la construction de la base).
- Commande `fvm dart run corpus_tools allocation` : rapport `build/rapport_allocation.md` (niveaux, lignes de grille, tailles par livre).
- Tests : `test/allocation_test.dart` (exemples du ticket sur les données réelles, somme des tranches, déterminisme, écart de taille au plus 1, lignes de grille) et `test/proprietes/allocation_prop_test.dart` (N de 1 à 2 000 : aucun verset perdu ni dupliqué).

**Suite pour Elie224** : LUM-016 (construction de `corpus.sqlite`), qui rassemble LUM-023 à LUM-027.

---

## 4 décembre 2026 (nuit) — Elie224 (Dev A) : LUM-026

**Fait (branche `lum-026-difficulte`, partie de `lum-025-notoriete`)**
- **LUM-026** : `packages/corpus_tools/lib/annotation/difficulte.dart`. Difficulté = 0,6 × (1 − notoriété) + 0,25 × longueur + 0,15 × densité de noms propres, entre 0 et 1.
  - Longueur : rang centile du nombre de mots porteurs de sens du verset dans son livre (0 = le plus court, 1 = le plus long), comme la notoriété.
  - Densité : part de noms propres parmi les mots porteurs (données de LUM-023).
  - Poids `diffPoidsNotoriete`, `diffPoidsLongueur`, `diffPoidsNoms` dans `packages/domain/lib/config/parametres.dart` et `docs/parametres.md`. Ils doivent être positifs et faire 1 (vérifié à l'exécution).
- `centileParLivre()` (dans `notoriete.dart`) sert maintenant à la notoriété et à la longueur.
- Commande `fvm dart run corpus_tools difficulte` : rapport `build/rapport_difficulte.md` (min, médiane, max et les 3 versets les plus faciles de chaque livre).
- Test `packages/corpus_tools/test/difficulte_test.dart` : bornes 0 et 1, monotonie (plus de notoriété donne moins de difficulté ; plus long ou plus de noms propres donne plus de difficulté), poids invalides refusés, calcul sur un petit exemple.

**Suite pour Elie224** : LUM-027 (allocation des versets par niveau).

---

## 4 décembre 2026 (nuit) — Elie224 (Dev A) : LUM-025

**Fait (branche `lum-025-notoriete`, partie de `lum-024-masquables`)**
- **LUM-025** : notoriété des versets à partir des références croisées d'OpenBible.info (licence CC-BY).
  - Source figée dans `data/source/openbible/` : `cross_references.txt` (344 799 références, données du 30 novembre 2026), `SHA256SUMS`, `LICENCE.md` (licence, attribution, empreinte de l'archive). L'archive `cross-references.zip` reste ignorée par Git.
  - `correspondance_kjv.tsv` : 1 383 identifiants KJV ramenés à la Segond (titres des psaumes, limites de chapitre différentes). Les chapitres à division de verset différente sont listés dans `LICENCE.md`, pour LUM-015 en J2.
  - `packages/corpus_tools/lib/annotation/notoriete.dart` : notoriété brute = somme des votes positifs vers le verset (une plage compte pour chacun de ses versets) ; notoriété finale = rang centile parmi les versets éligibles du livre, entre 0 et 1, ex aequo au rang moyen.
  - Surcharges : `data/regles/notoriete_surcharges.yaml` (le Notre Père, Matthieu 6:9-13, à 0,99).
  - Commande `fvm dart run corpus_tools notoriete` : rapport `build/rapport_notoriete.md` (les 5 versets les plus cités de chaque livre).
  - Test `packages/corpus_tools/test/notoriete_test.dart` : parsing, plages, votes négatifs, correspondance, bornes 0 et 1, surcharges, somme SHA-256 ; Jean 3:16 et Genèse 1:1 dans les 5 % supérieurs de leur livre.
- Attribution pour LUM-102 (écran « À propos ») : « Références croisées : OpenBible.info, licence CC-BY. » (constante `attributionOpenBible`).

**Suite pour Elie224** : LUM-026 (difficulté), puis LUM-027 (allocation des niveaux).

---

## 4 décembre 2026 (soir) — Elie224 (Dev A) : LUM-024

**Fait (branche `lum-024-masquables`, partie de `lum-023-eligibilite`)**
- **LUM-024 (#23)** : `packages/corpus_tools/lib/annotation/masquables.dart`. Pour chaque verset éligible, les mots porteurs de sens (ni mots vides, ni négations), chacun avec :
  - sa forme affichée, sa forme normalisée, sa catégorie (`nom_propre`, `titre_divin`, `autre`) ;
  - sa position (index du premier et du dernier caractère) et son rang (`occurrence`), qui distingue deux mots identiques ;
  - son score : nom propre +3, titre divin +2, rareté dans le livre façon IDF de +0 à +2, au moins 5 lettres +1.
- Tri par score décroissant, puis par position. `masquer()` et `remplir()` pour les trous ; `masquablesEnJson()` donne le futur `maskable_json` de LUM-016.
- Exemple, Marc 4:39 : réveillé, calme, Tais-toi, cessa, menaça, Silence, grand, vent, vent, mer, dit.
- Test `packages/corpus_tools/test/masquables_test.dart` : l'ordre attendu sur Marc 4:39, les deux « vent », ni mots vides ni négations, catégories et bonus. Sur toute la Segond, chaque verset éligible a au moins un mot, et masquer puis remplir redonne le texte exact.

**Suite pour Elie224** : LUM-025 (notoriété, OpenBible.info) : il faudra télécharger l'archive des références croisées, comme pour la Segond.

---

## 4 décembre 2026 (soir) — Elie224 (Dev A) : LUM-023

**Fait (branche `lum-023-eligibilite`, partie de `lum-031-preannotation`)**
- **LUM-023 (#22)** : `packages/corpus_tools/lib/annotation/eligibilite.dart` et commande `corpus_tools eligibilite`.
  - Un verset n'est pas éligible s'il a moins de 4 mots porteurs de sens (`trop_court`), si plus de la moitié de ses mots porteurs sont des noms propres (`noms_propres`), ou s'il correspond à un motif de généalogie, de liste ou de dénombrement (`genealogie`, `liste`, `denombrement`) : « engendra », âges (« vécut … ans »), « fils de … fils de », « Voici les fils de », « X mourut ; et Y régna à sa place », « … mille … cents », etc.
  - Chaque verset a un statut et, s'il est exclu, un motif.
  - `data/regles/derogations_eligibilite.yaml` : dérogations avec commentaire obligatoire. Jean 11:35 (« Jésus pleura. ») est forcé éligible ; 10 versets de généalogies et de listes de 1 Chroniques que les motifs ne voient pas sont forcés non éligibles.
  - `build/rapport_eligibilite.md` : statistiques livre par livre (en attendant le rapport de build de LUM-016).
- **Paramètres** : `packages/domain/lib/config/parametres.dart` (`eligMinMots = 4`, `eligMaxNomsPropres = 0,5`) et `docs/parametres.md`, créés ici. **LUM-040 les complète** avec les autres paramètres.
- **Résultats** : environ 92 % des versets sont éligibles. Les généalogies sont exclues à plus de 90 % : Genèse 5, 10, 11:10-32 (Genèse 11:1-9 est le récit de Babel, qui reste éligible), 36, et 1 Chroniques 1 à 9 (avec les 10 dérogations : 371 versets exclus sur 407 ; les récits de ces chapitres, comme la prière de Jaebets, restent éligibles).
- Test `packages/corpus_tools/test/eligibilite_test.dart`.

**À faire plus tard** : LUM-029 (relecture des exclusions par échantillon).

**Suite pour Elie224** : LUM-024 (mots masquables).

---

## 4 décembre 2026 (soir) — Elie224 (Dev A) : LUM-031a et 031b

**Fait (branche `lum-031-preannotation`, partie de `lum-022-noms-propres-66-livres`)**
- **LUM-031 (#31)** : `packages/corpus_tools/lib/annotation/preannotation.dart` (moteur, 031a) et commande `corpus_tools preannoter Mark`.
  - Pour chaque forme du lexique trouvée dans un verset, les candidates sont les entités qui ont cette forme dans leur nouveau champ `formes` (ajouté au format de LUM-030, et contrôlé par `annotations check`).
  - Une seule candidate : confiance 1. Plusieurs : les règles de `data/regles/regles_preannotation.yaml` départagent (déclencheurs `mots` ou `entites` dans une fenêtre de ±N versets, `suivi_de`, `precede_de`, `toujours`). Confiance = (1 + score) / somme des (1 + score).
  - Héritage : une mention qu'aucune règle ne départage reprend, dans le même chapitre, l'entité de la dernière mention de la même forme résolue avec au moins 0,9.
  - Sortie : `data/annotations/Mark/mentions.yaml` (statut `propose` ; les décisions déjà prises par un relecteur sont gardées) et `build/a_verifier_Mark.csv`.
- **Règles de Marc (031b)** : Jean (Baptiste ou apôtre), Jacques (4 personnes), Simon (5), Marie (3), Joses (2), Philippe (3), Seigneur (Dieu ou Jésus). `data/annotations/Mark/entites.yaml` : 83 entités avec leurs formes.
- **Résultat sur Marc** : 577 mentions, dont 570 avec une confiance d'au moins 0,9. Les 7 cas à vérifier sont de vraies ambiguïtés : « le Seigneur » en 1:3, 5:19, 11:3, 11:9, 12:11 et 13:20, et « Simon » en 1:36.
- **Lexique** : 18 faux noms qui apparaissaient dans Marc (« Allez », « Oui », « Rabbi », « Hosanna »…) sont passés dans `rejetes`. L'heuristique qui les avait laissés passer est corrigée. Le test des livres validés vérifie maintenant toutes les formes présentes dans le texte.
- Test `packages/corpus_tools/test/preannotation_test.dart` : moteur sur des cas écrits à la main, puis Marc 1:4, 1:19, 6:14, 15:40, un cas douteux listé à part, durée, stabilité, sortie conforme au contrôle de LUM-030.

**Reste** : LUM-031c (mesure) après la relecture des mentions de Marc par LUM-033.

**Suite pour Elie224** : LUM-023 (règles d'éligibilité des versets).

---

## 4 décembre 2026 (soir) — Elie224 (Dev A) : LUM-022, Marc validé

- **Marc validé à 100 %** (critère J1 de LUM-022, #21) : relecteur **Djo145**, le 4 décembre 2026. C'est inscrit dans `relecture.valides` de `noms_propres.yaml`.
- Décisions : **Père, Fils, Esprit et Saint sont des titres divins** (ajoutés à `titres_divins.txt`, retirés de `a_trancher`).
- Restent à trancher pour les 66 livres : Agneau, Oint, Rocher, Juste, Roi, Maître, Parole, Puissant, Fort, **Aï** et **On** (conflit avec les mots vides « ai » et « on »).
- Tests : « Marc validé, avec relecteur et date » et « livres validés : plus rien à trancher ni à vérifier ».
- **LUM-031 est débloqué** (pré-annotateur des entités, sur Marc).

---

## 4 décembre 2026 (fin d'après-midi) — Elie224 (Dev A) : LUM-022, premier jet des 66 livres

**Fait (branche `lum-022-noms-propres-66-livres`, partie de `revue-j1-1`)**
- **LUM-022 (#21)** : `data/lexiques/noms_propres.yaml` couvre maintenant **toute la Bible**, et plus seulement Marc. Il contient 3 206 noms (2 542 personnes, 439 lieux, 213 peuples, 12 « autres »), 663 candidats rejetés (mots vides, verbes, noms communs en tête de vers) et 15 cas **à trancher**.
- **Classement automatique** d'après le contexte dans tout le texte : « fils de X », « le roi X », « X engendra » donnent une personne ; « ville de X », « pays de X », « désert de X » donnent un lieu ; les terminaisons -ites, -iens, -éens, -ins donnent un peuple. Le champ `note` donne les indices. Les choix faits à la main pour Marc sont gardés. Sans indice, le type par défaut est « personne » : les villes des listes de Josué (« Kabtseel, Éder, Jagur… ») sont donc souvent classées « personne » et marquées `a_verifier`. Sur un échantillon de 58 noms connus, 26 lieux sur 29 et 25 personnes sur 29 sont bien classés.
- **1 837 noms marqués `a_verifier`** : peu d'indices, indices contradictoires, mot qui existe aussi en minuscule, nom vu seulement en début de phrase, formes regroupées (Égypte et Egypte, Lévite et Lévites…). Saül et Saul restent séparés.
- **Titres divins** (`titres_divins.txt`) : Éternel, Dieu, Seigneur, Christ, Jésus-Christ, Très-Haut, Tout-Puissant, Saint-Esprit, Esprit-Saint, Messie, Emmanuel, Sauveur, Créateur.
- **Anges et puissances**, de type « autre » : Michel, Gabriel, Satan, Béelzébul, Bélial, Abaddon, Apollyon.
- **À trancher** : 13 titres possibles (Père, Fils, Esprit, Saint, Agneau, Oint, Rocher, Juste, Roi, Maître, Parole, Puissant, Fort) et 2 conflits avec les mots vides : **Aï** (la ville ; normalisé, il donne « ai », un mot vide) et **On** (la ville d'Égypte ; « on » est un mot vide).
- Le test « relecture signée » exige désormais aussi qu'il ne reste aucun `a_verifier`.

**Pour relire** : commencer par Marc (J1), puis livre par livre (les entrées sont rangées par livre de première apparition). Pour chaque entrée douteuse, corriger le type si besoin, puis retirer `a_verifier`.

---

## 4 décembre 2026 (fin d'après-midi) — Elie224 (Dev A) : revue de tout le travail du jour

**Corrigé (branche `revue-j1-1`, partie de `lum-030-format-annotations`)**
- **Bug du parseur (LUM-011)** : une ligne qui commençait par un marqueur de caractère (`\wj …`) ou par une note (`\x …`) était refusée comme « marqueur inconnu ». Elle continue maintenant le verset en cours. La Segond actuelle n'a pas ce cas, mais une mise à jour d'eBible.org aurait pu casser la lecture. Test ajouté.
- **Bug du contrôle des annotations (LUM-030)** : « Jean » était compté dans « Jean-Baptiste », car le trait d'union n'était pas traité comme une partie du mot. Une mention fausse pouvait donc passer le contrôle. Test ajouté.
- **LUM-013** : 30e cas de normalisation ajouté (« tout en majuscules »), comme le demande le ticket.
- **CI** : `actions/checkout@v5` à la place de `v4` (Node 20 est obsolète).
- **Documentation** : `packages/corpus_tools/README.md` liste les commandes et les dossiers (exigé par la définition de « Done ») ; les descriptions de `pubspec.yaml` sont en français. `docs/runbooks/installation_poste.md` : phrase devenue fausse retirée (LUM-004 est fait), rappel de `fvm flutter pub get` après chaque `git pull`, vérification des tests et de l'analyse.

**Corrigé dans GitHub**
- #11 (LUM-010) et #5 (LUM-002) : critères d'acceptation cochés.
- #4 (LUM-001) : mention « À propos » notée sur LUM-102 (#88), comme demandé par le ticket ; critères cochés, sauf la validation par Djo145.

**Reste à faire (personne d'autre ne le fera)**
- **Djo145** : relire après coup #126, #127, #128 et #131 (fusionnées sans relecture) ; relire la chaîne #130 → #140 dans l'ordre ; valider Q6 et Q7 (#3) ; installer son poste (#9) ; LUM-014.
- **Elie224** : vérifier les 10 chapitres dans Wikisource (LUM-015, #137) ; relire LUM-022 (#139) avec un relecteur ; LUM-006 (#8, projet GitHub) ; déplacer dans le projet les tickets en cours de relecture vers « In review » (#6, #12, #13, #14, #16, #19, #20, #21, #30).
- **Point de rencontre à planifier : LUM-040 (#41), à faire ensemble.** Presque tous les tickets de Djo145 en dépendent (LUM-008, 070, 081…), et LUM-041 à 044 de Dev A aussi. Sans lui, Djo145 sera bloqué juste après LUM-090.
- **LUM-014 (Djo145)** dépend de LUM-012, qui n'est pas encore dans `main` : attendre la fusion de #133, ou partir de la branche `lum-012-osis`.
- **Question pour le binôme** : « aucune » (féminin de « aucun ») et « nulle » ne sont pas dans les négations, car le ticket LUM-020 fixe une liste de 10 mots. Faut-il les ajouter ? Si oui, il faut modifier le ticket et le test.

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-030

**Fait (branche `lum-030-format-annotations`, partie de `lum-022-noms-propres-marc`)**
- **LUM-030 (#30)** : format des annotations du palier B documenté dans `docs/annotation/format.md`, avec un exemple complet sur Marc 1:1-11 dans `docs/annotation/exemple/Mark/` (entités, mentions, locuteurs, événements, péricopes, versets sensibles).
- Un dossier par livre dans `data/annotations/<OSIS>/`, avec un `livre.yaml` (`statut: en_cours` ou `termine`) en plus des six fichiers du ticket.
- Commande `corpus_tools annotations check [dossier]` (`lib/annotation/annotations.dart`) : versets, entités, formes (mot entier, occurrence), rangs, péricopes, statuts. Ajoutée à la CI (étape « Contrôle des annotations »).
- Choix : les péricopes d'un livre `en_cours` peuvent avoir des trous (annotation progressive) ; la couverture complète n'est exigée que pour un livre `termine`.
- Test `packages/corpus_tools/test/annotations_check_test.dart` : un cas fautif par type d'erreur, plus l'exemple de la documentation et `data/annotations/`.

**Suite pour Elie224** : LUM-031 (pré-annotateur des entités), qui dépend aussi de la relecture de LUM-022.

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-022, premier jet pour Marc

**Fait (branche `lum-022-noms-propres-marc`, partie de `lum-021-noms-propres`)**
- **LUM-022 (#21)**, premier jet **à relire** : `data/lexiques/noms_propres.yaml` classe les 96 candidats de Marc. On y trouve 39 personnes, 22 lieux, 4 peuples et 7 « autres » (Satan, Béelzébul, Légion, Iscariot, Cananite, Boanergès, Pâque). Il y a aussi 14 candidats rejetés, chacun avec sa raison, et 4 candidats **à trancher**.
- `data/lexiques/titres_divins.txt` : Éternel, Dieu, Seigneur, Christ, Jésus-Christ, Très-Haut, Tout-Puissant, Saint-Esprit, Esprit-Saint.
- **À trancher par le relecteur** : Père, Fils, Esprit, Saint (majuscule de respect : titres divins ou non ?).
- `packages/corpus_tools/lib/lexiques/noms_propres_lexique.dart` : lecture et validation du YAML (`yaml` passe en dépendance normale de `corpus_tools`).
- Test `packages/corpus_tools/test/noms_propres_yaml_test.dart` : schéma, aucune forme en double, chaque forme présente dans le corpus, chaque candidat de Marc classé. Le test « relecture signée » est ignoré tant que le relecteur n'a pas signé. Le test d'intersection de LUM-020 (mots vides et noms propres) s'exécute maintenant.

**Reste pour fermer LUM-022 pour J1** : relire chaque ligne avec un relecteur, trancher les 4 cas, remplir `relecteur` et `date` dans le YAML. Pour J2 : les 65 autres livres.

**Suite pour Elie224** : LUM-030.

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-021

**Fait (branche `lum-021-noms-propres`, partie de `lum-015-integrite`)**
- **LUM-021 (#20)** : `packages/corpus_tools/lib/annotation/noms_propres.dart`. Un candidat est un mot à majuscule **hors début de phrase** (début de verset, ou après `.`, `!`, `?`, `:`, `…`, guillemet ou parenthèse ouvrants). Les noms composés restent entiers (`Jésus-Christ`) ; l'apostrophe sépare (`d’Israël` donne `Israël`).
- Commande `corpus_tools noms-propres` (dans `packages/corpus_tools`) : écrit `build/noms_propres_candidats.csv` avec les colonnes `forme, occurrences, en_minuscule, suggestion, variantes_orthographe, variantes_proches, exemple, extrait`.
- Aides pour la relecture (LUM-022) : `en_minuscule` (« Pierre » et « pierre ») et `suggestion` (« mot vide : rejeter » pour « Et », « Car »… qui commencent un vers poétique). Variantes en deux colonnes : `variantes_orthographe` (signal fort : mêmes lettres sans accents, comme Saül et Saul, Égypte et Egypte, ou simple pluriel, comme Lévite et Lévites) et `variantes_proches` (signal faible : une lettre de différence, pour les noms de 6 lettres ou plus, comme Barsabas et Barsabbas). La distance 2 demandée par le ticket a été écartée : elle signalait les deux tiers de la liste, car les noms bibliques se ressemblent (Aaron, Ardon, Arnon, Saron…).
- Test `packages/corpus_tools/test/noms_propres_extraction_test.dart`.

**Suite pour Elie224** : LUM-022 (relecture des candidats, avec un relecteur), puis LUM-030.

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-015

**Fait (branche `lum-015-integrite`, partie de `lum-020-mots-vides`)**
- **LUM-015 (#16)**, avancé de J2 à maintenant (il ne dépend que de LUM-012).
- `data/source/versification_reference.txt` : nombre de versets de chaque chapitre des 66 livres, construit à partir du texte. Les nombres de chapitres sont aussi dans `CodeLivre.chapitres` (`osis_codes.dart`), repris de la section 3.4 f (1 189 au total).
- Commande `corpus_tools check` (`cd packages/corpus_tools` puis `fvm dart run corpus_tools check`) : livres manquants, nombres anormaux de chapitres ou de versets, lacunes, versets vides, doublons, caractères hors liste. Écrit `build/rapport_integrite.md` et échoue sur toute anomalie non justifiée.
- `data/source/versification.md` : écarts connus avec d'autres versifications (Joël 3 chapitres, Malachie 4, 3 Jean 15 versets, titres de psaumes, Actes 28:29, 1 Samuel 6:19) et section « Anomalies acceptées » (vide : le texte n'a aucune anomalie).
- Test `packages/corpus_tools/test/integrity_test.dart`.

**Reste pour fermer LUM-015** : vérifier par échantillonnage, dans le fac-similé de Wikisource, les 10 chapitres listés dans `versification.md` (cocher avec nom et date). C'est une vérification humaine.

**Suite pour Elie224** : LUM-021 (extraction des noms propres).

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-020

**Fait (branche `lum-020-mots-vides`, partie de `lum-013-normalisation` : fusionner #132, #133 et #135 d'abord)**
- **LUM-020 (#19)** : `data/lexiques/mots_vides.txt` (liste française standard, plus les mots fréquents et peu porteurs de sens de la Segond : « car », « voici », « alors », « ainsi »…) et `data/lexiques/negations.txt` (les 10 négations du ticket). Un mot par ligne, normalisé, trié.
- Volontairement **absents** des mots vides : les négations (dont « point »), « plus » (« ne… plus ») et « or » (le métal, fréquent dans la Segond).
- `packages/corpus_tools/lib/lexiques/lexique.dart` : `lireLexique()` refuse un mot non normalisé ou en double.
- Test `packages/corpus_tools/test/lexiques_test.dart`. Le test d'intersection avec les noms propres et les titres divins est écrit ; il est **ignoré** tant que LUM-022 n'a pas créé `noms_propres.yaml` et `titres_divins.txt`, puis s'exécute tout seul.

**Rappel de l'ordre de Dev A** (section 1) : 020 → 021 → 022 (relecture) → 030 → 031 → 023… LUM-014 est à Djo145.

**Suite pour Elie224** : LUM-021 (extraction des noms propres).

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-013

**Fait (branche `lum-013-normalisation`, partie de `lum-012-osis` : fusionner #131, #132 et #133 d'abord)**
- **LUM-013 (#14)** : `normaliser()` et `formeAffichee()` dans `packages/domain/lib/text/normaliser.dart` (dépendance `unorm_dart`), exportées par `package:domain/domain.dart`. Le validateur utilisera **la même** fonction.
- `corpus_tools` dépend maintenant de `domain`. `packages/corpus_tools/lib/text/verset_corpus.dart` : `VersetCorpus` (identifiant, ordre, texte NFC, texte normalisé).
- Tests : `packages/domain/test/text/normaliser_test.dart` (29 cas nommés, plus formes décomposées et idempotence), lancés sur la VM **et dans Chrome** (étape ajoutée à la CI) ; `packages/corpus_tools/test/verset_corpus_test.dart` (toute la Segond : déjà en NFC, forme normalisée uniquement en `a-z`).

**Suite pour Elie224** : LUM-020 (mots vides). LUM-014 (métadonnées des livres) est à **Djo145**, à livrer avant que Dev A arrive à LUM-016.

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-012

**Fait (branche `lum-012-osis`, partie de `lum-011-parseur` : fusionner #131 puis #132 d'abord)**
- **LUM-012 (#13)** : table des 66 livres (rang, code USFM, code OSIS) dans `packages/corpus_tools/lib/books/osis_codes.dart`, reprise de la section 3.4 f.
- Identifiants `Livre.chapitre.verset` (`Mark.4.39`) et ordre numérique (`41004039`) dans `packages/corpus_tools/lib/ids/verse_ids.dart`.
- Registre `data/source/ids_retires.txt` (vide pour l'instant) : un identifiant qui y figure ne peut plus être attribué.
- Test `packages/corpus_tools/test/ids_test.dart` : unicité, format, stabilité entre deux exécutions, 66 codes couverts sur toute la Segond.

**Suite pour Elie224** : LUM-013 (normalisation du texte, dans `packages/domain`).

---

## 4 décembre 2026 (après-midi) — Elie224 (Dev A) : LUM-011

**Fait (branche `lum-011-parseur`, partie de `lum-010-segond` : fusionner #131 d'abord)**
- **LUM-011 (#12)** : parseur USFM dans `packages/corpus_tools/lib/usfm/` (`usfm_parser.dart`, `raw_verse.dart`). Il produit des `RawVerse(livreUsfm, chapitre, verset, texte)`.
- Marqueurs gérés, relevés dans les 66 fichiers de fraLSG : `\w` et `\+w` (attributs Strong retirés), `\wj`, `\qs`, `\it`, `\ord` (texte gardé) ; `\x … \x*` et `\f … \f*` ignorés ; `\s1`, `\r`, `\ms1`, `\mr`, `\b` et toute l'introduction avant `\c 1` ignorés. Tout autre marqueur fait échouer la lecture, avec le fichier et la ligne.
- Résultat sur la Segond : 31 170 versets, un par balise `\v`, 66 livres. Les titres de psaumes font partie du verset 1, comme dans la Segond.
- Tests : `usfm_parser_test.dart` (extraits écrits à la main, un par règle) et `usfm_known_verses_test.dart` (66 livres lus, dix versets de référence dont Jean 3:16).

**Suite pour Elie224** : LUM-012 (#13) et LUM-013, qui dépendent de LUM-011.

---

## 4 décembre 2026 (début d'après-midi) — Elie224 (Dev A) : LUM-010

**Fait (branche `lum-010-segond`)**
- **LUM-010 (#11)** : archive USFM de fraLSG téléchargée le 4 décembre 2026 (fichiers datés du 30 octobre 2026), décompressée dans `data/source/fraLSG/usfm/` : 66 livres, chacun trouvé une fois par sa balise `\id`, plus 4 annexes d'eBible.org.
- `data/source/fraLSG/SHA256SUMS` (70 fichiers) et empreinte de l'archive dans `LICENCE.md`.
- Test `packages/corpus_tools/test/source_integrity_test.dart` : sommes identiques, aucun fichier non listé, 66 livres du canon.
- `.gitattributes` : `usfm/` gardé octet pour octet ; `.gitignore` : l'archive `.zip` n'est pas versionnée.

**En attente** : #130 (décision D23, qui ferme LUM-004) attend l'approbation de Djo145.

**Suite pour Elie224** : LUM-011 (#12, parseur USFM), sur une branche partie de `lum-010-segond` tant que cette PR n'est pas fusionnée.

---

## 4 décembre 2026 (après la reprise de LUM-004) — Elie224 (Dev A) : protection de `main`

**Constat** : la règle « Protection main » est créée dans GitHub, mais **GitHub ne l'applique pas** : le dépôt est privé et l'organisation est au plan gratuit. Test fait avec la PR #129 (faute de formatage volontaire) : l'intégration continue échoue bien, mais la fusion reste possible.

**Décision D23** (`docs/decisions/D23-protection-main-par-convention.md`) : on reste privé et gratuit, et la protection devient une **règle d'équipe** :
1. jamais de push direct sur `main`, tout passe par une pull request ;
2. on ne fusionne qu'avec l'intégration continue **verte** ;
3. on ne fusionne qu'après **l'approbation de l'autre développeur** ;
4. jamais de push forcé ni de suppression de `main`.

**À faire par Djo145** : lire D23 et l'approuver dans la pull request qui l'ajoute. C'est le dernier critère de LUM-004 (#6).

**LUM-004** : tout le reste est fait. Le ticket se ferme quand cette PR est approuvée et fusionnée.

---

## 4 décembre 2026 (midi) — Elie224 (Dev A) a repris LUM-004

Djo145 étant indisponible, **Elie224 a repris LUM-004 (#6)** pour ne pas bloquer la suite. Djo145 relit la pull request.

**Fait (branche `lum-004-monorepo`, partie de `lum-001-captures` : fusionner #127 d'abord)**
- Espace de travail Dart à la racine (`pubspec.yaml` avec `workspace:`) : `packages/domain`, `packages/corpus_tools`, `apps/mobile` (Android et Web, `org.godschildren`, paquet `lumiere`).
- Flutter figé en **3.50.1** dans `.fvmrc`. Chacun fait `fvm install` à la racine du dépôt.
- Analyse stricte (`strict-casts`, `strict-raw-types`, `strict-inference`), `.gitattributes` (fins de ligne LF), `.gitignore`.
- Intégration continue `.github/workflows/ci.yml` : formatage, analyse, tests des trois paquets.
- Modèles de pull request et de ticket dans `.github/`.
- Tests de fumée : `packages/domain/test/smoke_test.dart`, `packages/corpus_tools/test/smoke_test.dart`, `apps/mobile/test/smoke_test.dart`.

**Reste pour fermer LUM-004 (à faire dans GitHub, par un administrateur)**
- Protéger `main` : Settings → Rules → Rulesets → nouvelle règle sur `main` : pull request obligatoire, **1 approbation**, contrôle « Formatage, analyse et tests » obligatoire.
- Vérifier qu'une pull request mal formatée est bloquée (critère d'acceptation).

**Ce qui est débloqué**
- Pour Djo145 : LUM-008 et LUM-090 (après LUM-040), et l'installation de ton poste avec `fvm install` à la racine.
- Pour les deux : **LUM-040 (#41)**, à faire ensemble.
- Pour Elie224 : **LUM-010** (télécharger la Segond), dès la fusion.

---

## 4 décembre 2026 (fin de matinée) — Elie224 (Dev A)

**Fait (branche `lum-001-captures`, pull request à relire par Djo145)**
- **LUM-001 (#4)** : captures d'écran des deux pages d'eBible.org ajoutées dans `docs/preuves/`. Le ticket se ferme à la fusion.
- **LUM-007 (#9)** : poste d'Elie224 installé, `fvm flutter doctor -v` sans aucun problème (Flutter 3.50.1, Dart 3.14.0), sortie jointe au ticket. Section « Problèmes connus sous Windows » ajoutée à `docs/runbooks/installation_poste.md` : **à lire avant d'installer ton poste**.

**Inchangé pour Djo145** : l'ordre de l'entrée précédente (Q6 et Q7, ton poste, puis LUM-004).

**Suite pour Elie224** : LUM-006 (#8), puis LUM-010 dès que LUM-004 est fusionné.

---

## 4 décembre 2026 — Elie224 (Dev A) → Djo145 (Dev B)

**Fait et fusionné sur `main` (PR #126)**
- `README.md`, `docs/Lumiere-Tickets.md`, `docs/Feuille-de-route-v2.md`.
- **LUM-001 (#4, ouvert)** : fiche `data/source/fraLSG/LICENCE.md` et relevé `docs/preuves/fraLSG.md`. Le texte est dans le domaine public, sans condition. Reste : les deux captures d'écran (Elie224).
- **LUM-002 (#5, fermé)** : registre `docs/decisions/`, décisions D1 à D17, D20 et D21 (D7 remplacée par D15).
- **LUM-003 (#3, rouvert)** : fiches Q1 à Q9. Q1 à Q5, Q8 et Q9 sont décidées. **Q6 et Q7 sont seulement proposées** : la PR a été fusionnée sans relecture, il reste donc à les valider.
- **LUM-007 (#9, ouvert)** : guide `docs/runbooks/installation_poste.md`. Reste : chacun installe son poste et joint la sortie de `fvm flutter doctor -v` au ticket.

**À faire par Djo145, dans cet ordre**
1. Cloner le dépôt, lire ce fichier et le ticket LUM-000 (#1). Relire après coup les fiches de `docs/decisions/` ; signaler en commentaire de #126 tout désaccord.
2. **LUM-003** : branche `lum-003-q6-q7`. Valider Q6 (indiquer le téléphone Android réellement disponible) et Q7 dans leurs fiches, passer leur statut à « Décidé ». PR avec « Closes #3 », relue par Elie224.
3. **LUM-007** : installer ton poste avec le guide, joindre ta sortie de `fvm flutter doctor -v` à #9.
4. **LUM-004 (#6)** : monorepo, `.fvmrc`, intégration continue, protection de `main`. **C'est le ticket qui débloque tout le reste** (LUM-008, LUM-010, LUM-040, LUM-090). La protection de `main` (relecture obligatoire) évitera qu'une PR soit fusionnée sans relecture.
5. Prévenir Elie224 dès que LUM-004 est fusionné : on fait **LUM-040 (#41) ensemble**.

**À faire par Elie224 en parallèle**
- ~~Ajouter les deux captures d'écran de LUM-001~~ (fait).
- **LUM-006 (#8)** : configurer le projet GitHub (Auto-add, champs, « Blocked by »), à la main dans l'interface de GitHub.
- ~~**LUM-007** : installer son poste~~ (fait).
- Relire la PR de Djo145 pour Q6 et Q7.
- Dès LUM-004 fusionné : **LUM-010** (télécharger la Segond), puis la chaîne du corpus (section 1 du document des tickets).

**Points d'attention**
- Ne pas commencer LUM-010 ni LUM-040 avant que LUM-004 soit fusionné : le dépôt n'a pas encore de structure.
- La version de Flutter sera fixée par Djo145 dans `.fvmrc` (LUM-004). Elie224 fait ensuite `fvm install`.
- La branche `lum-001-002-003-007-cadrage` est fusionnée : elle peut être supprimée.
