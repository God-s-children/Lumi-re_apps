# Matrice d'appareils et de navigateurs (LUM-111)

Le même parcours sur chaque cible. Une anomalie = un ticket. Dernier passage : 25 décembre 2026, sur `main` (62c8acc).

## Résultats

| Cible | Résultat | Remarque |
| --- | --- | --- |
| Chrome 159, ordinateur (1280 × 844) | Réussi | |
| Chrome 159, taille téléphone (390 × 844) | Réussi | Fenêtre réduite, pas un vrai téléphone |
| Chrome 159, taille tablette (820 × 1180) | Réussi | Fenêtre réduite, pas une vraie tablette |
| Firefox 162, taille téléphone (390 × 844) | Réussi après correction | L'application ne démarrait pas : #267 |
| WebKit 27.2 sous Windows (390 × 844) | Réussi | Moteur de Safari, mais **pas Safari** |
| Edge 159, ordinateur (1280 × 844) | Réussi | Par Elie224 le 27 décembre, sur `main` (b2f3c22) : les 9 étapes du parcours |
| Safari, macOS | À faire | |
| Safari, iPhone | À faire | |
| Chrome, Android | À faire | |
| Android d'entrée de gamme (2 à 3 Go) | À faire | |
| Android récent | À faire | |
| Tablette Android | À faire | |

Firefox et WebKit sont les versions fournies avec Playwright 1.66.1. Les résultats du tableau datent du 24 décembre, sauf Edge ; le passage du 25, une fois tout fusionné, est décrit plus bas.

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

## Passage du 25 décembre : le scénario de LUM-094

Version Web optimisée de `main`, taille téléphone (390 × 844), jouée par un script à travers l'arbre d'accessibilité.

| Étape | Chromium | Firefox | WebKit |
| --- | --- | --- | --- |
| Série de Marc jusqu'au bout, 9 erreurs sur 10 | Réussi | Réussi | Réussi |
| Page rechargée à la question 4 : même question | Réussi | Réussi | Réussi |
| Bilan, et pourcentage de Marc de 0 à 1 % | Réussi | Réussi | Réussi |
| Le lendemain : 9 versets à revoir, révision jouée jusqu'au bout | Réussi | Réussi | Réussi |
| Types de questions vus | 7 sur 7 | 7 sur 7 | 7 sur 7 |

- **Les 66 livres** : dans Chromium, une série jouée jusqu'au bout et son bilan dans chacun. Aucune erreur.
- **« Le lendemain »** : l'horloge du navigateur est avancée de 26 heures.
- **Types de questions** : obtenus en imposant la ligne de la grille dans les outils de test, au niveau 1 de Marc.
- **« Remettre dans l'ordre »** : vu au niveau 4 de Marc, dans un second passage du 25 décembre ([détail](https://github.com/God-s-children/Lumi-re_apps/issues/99#issuecomment-8069839445)). Ce passage a aussi rejoué les niveaux 2 à 4, la Bible, le mode nuit et le second onglet. La lecture de la vidéo n'a pas été relancée.
- **Pas encore vus ici** : « Comment ce verset se termine-t-il ? » et « Quel verset vient juste après ? », ajoutés le 27 décembre.

**Reste à jouer pour #99** : les cibles « À faire » du tableau, et les deux nouveaux types de questions dans chaque navigateur.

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
