# LUM-110 : pré-lecture des 920 questions (générateur 7)

Lecture faite par un outil, le 26 décembre 2026. Elle ne remplace pas la relecture humaine :
la colonne `classement` des CSV de `docs/relectures/questions/` est vide.

## Bloquantes, corrigées à la cause

1. **Deux bonnes réponses.** Marc 4:23 et 7:16 ont le même texte : « quel chapitre ? » avait
   deux réponses justes parmi les choix. Dans les 66 livres, 84 textes se lisent ainsi dans
   plusieurs chapitres du même livre. Un verset répété ne sert plus à « quel chapitre ? » ni à
   « quel épisode ? ».
2. **Mots qui ne sont pas des noms.** « nous avons ____ » (péché), « une foule ____ » (armée),
   « Dieu a fait les hommes ____ » (droits) : la grammaire donnait la réponse. 70 formes portent
   maintenant « * » dans `noms_communs.txt` : cachées seulement juste après un déterminant.
   704 trous possibles retirés, 22 versets n'ont plus de mot à cacher, aucun niveau ne change.

## À trancher par une personne

Un mauvais choix a aussi un sens dans le verset. Le texte de la Segond n'en admet qu'un.

| Verset | Réponse | Choix discutable |
|---|---|---|
| 2Sam.22.2 | libérateur | refuge |
| Acts.6.10 | Esprit | Esprit-Saint |
| Hos.14.9 | rebelles | méchants |
| Isa.40.25 | Saint | Fort |
| Mark.13.11 | Esprit-Saint | Esprit |
| Mic.7.20 | fidélité | miséricorde |
| Phlm.1.1 | bien-aimé | frère |
| Titus.2.10 | Sauveur | Père |
| 1Thess.2.12 | gloire | puissance |

## Mineures, non corrigées

- **Mauvais choix déjà lisible dans le verset** : 14 trous sur 267 (1Chr.28.7, 1Cor.1.30, 1Cor.6.11, 1John.3.18, 2John.1.3, 3John.1.6, Hab.3.11, Joel.2.12, Joel.3.16, Mark.4.20, Mark.14.43, Obad.1.8, Phlm.1.1, Titus.3.1).
  Les interdire partout casse la règle de proximité des niveaux difficiles : essai abandonné.
- **« Qui est désigné par… » avec la réponse dans le verset** : Marc 1.19 (« Jacques, fils de
  Zébédée ») et 14.3 (« Simon le lépreux »).
- **Mauvais choix sans rapport** au niveau 1 (« pain | maladie | champ ») : voulu, mais très facile.

## Portée

Seul Marc a les neuf patrons (270 questions). Les six autres livres annotés portent
`dans_le_corpus: false` : ils ont 10 questions chacun, et un échantillon complet sera à refaire
quand ils entreront dans le corpus.
