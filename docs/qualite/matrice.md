# Matrice d'appareils et de navigateurs (LUM-111)

Le même parcours sur chaque cible. Une anomalie = un ticket. Dernier passage : 24 décembre 2026.

## Résultats

| Cible | Résultat | Remarque |
| --- | --- | --- |
| Chrome 159, ordinateur (1280 × 844) | Réussi | |
| Chrome 159, taille téléphone (390 × 844) | Réussi | Fenêtre réduite, pas un vrai téléphone |
| Chrome 159, taille tablette (820 × 1180) | Réussi | Fenêtre réduite, pas une vraie tablette |
| Firefox 162, taille téléphone (390 × 844) | Réussi après correction | L'application ne démarrait pas : #267 |
| WebKit 27.2 sous Windows (390 × 844) | Réussi | Moteur de Safari, mais **pas Safari** |
| Edge, ordinateur | À faire | Par Elie224, qui l'a sur sa machine |
| Safari, macOS | À faire | |
| Safari, iPhone | À faire | |
| Chrome, Android | À faire | |
| Android d'entrée de gamme (2 à 3 Go) | À faire | |
| Android récent | À faire | |
| Tablette Android | À faire | |

Firefox et WebKit sont les versions fournies avec Playwright 1.66.1. La version essayée réunit `main` et les PR #257, #258, #259, #261, #263, #265, #266 et #268 : à repasser une fois tout fusionné.

## Parcours

1. Première ouverture : introduction, puis accueil.
2. Liste des livres, corpus installé.
3. Livre de Marc, « Nouvelle série », trois réponses.
4. Rechargement de la page : la série reprend à la question 4.
5. Fin de la série et bilan.
6. Bible : Genèse 1, puis page suivante.
7. Mode nuit, gardé après un rechargement.
8. Vidéo d'un chapitre.
9. Second onglet : « Lumière est ouverte dans un autre onglet ».

**Les 66 livres** : dans Chrome (390 × 844), une série commence dans chacun et sa première question s'affiche. Les séries n'ont pas été jouées jusqu'au bout, sauf dans Marc.

**Reste à jouer pour #99** (le scénario de LUM-094, étendu aux 66 livres), sur toutes les cibles :

- une série avec au moins 5 erreurs, puis la révision proposée le lendemain ;
- la hausse du pourcentage du livre ;
- les 7 types de questions ;
- des séries jouées jusqu'au bout dans les autres livres que Marc.

## Différences entre navigateurs

| | Chrome | Firefox | WebKit |
| --- | --- | --- | --- |
| Stockage choisi | OPFS | OPFS | IndexedDB |
| Vidéo | Dans la fenêtre | Nouvel onglet | Nouvel onglet |
| Stockage persistant | Répond seul | Demande à la personne | Répond seul |

WebKit refuse OPFS pendant ces essais ; il faut voir ce que choisit le vrai Safari. Firefox a signalé une fois une erreur du moteur de Flutter (clic trop rapproché du précédent, envoyé par le script), sans effet visible.

## Sur un vrai appareil, regarder aussi

- la fluidité de l'accueil et du feuilletage de la Bible ;
- le clavier devant les questions à saisir ;
- le lecteur d'écran (TalkBack, VoiceOver) ;
- la progression après une fermeture complète de l'application.

Le jeu à plusieurs entre deux appareils attend le déploiement du serveur.
