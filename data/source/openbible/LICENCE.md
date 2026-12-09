# Licence des références croisées : OpenBible.info

Fiche établie pour le ticket **LUM-025** (question Q3 de LUM-003). Les références croisées servent uniquement à calculer la notoriété des versets (ANN-A4) ; elles ne sont pas affichées telles quelles dans l'application.

| Élément | Valeur |
| --- | --- |
| Jeu de données | *Cross References* d'OpenBible.info (environ 340 000 références entre versets, avec des votes) |
| Page de présentation | https://www.openbible.info/labs/cross-references/ |
| Archive utilisée | https://a.openbible.info/data/cross-references.zip |
| Licence | **Creative Commons Attribution (CC-BY).** L'en-tête du fichier le rappelle : `#www.openbible.info CC-BY 2026-11-30` |
| Conditions | Citer la source (OpenBible.info) et la licence. Pas de restriction sur l'usage commercial ni sur les modifications, pas d'obligation de partage à l'identique |
| Date des données indiquée par OpenBible.info | 30 novembre 2026 |
| Date de consultation | 4 décembre 2026 |
| Somme de contrôle SHA-256 de l'archive | `bae14b4b409c00551173115e44c0376611739849a74f3837517a7792ec7141d9` (`cross-references.zip`, 1 984 199 octets, téléchargée le 4 décembre 2026) |
| Copie figée dans le dépôt | `data/source/openbible/cross_references.txt` (8 303 704 octets, 344 799 références). Somme SHA-256 dans `data/source/openbible/SHA256SUMS` |

## Ce qu'il faut afficher dans l'application (pour LUM-102)

L'attribution est **obligatoire**. L'écran « À propos » affiche :

> Références croisées : OpenBible.info, licence CC-BY.

Le même texte est exposé dans le code par la constante `attributionOpenBible` de `packages/corpus_tools/lib/annotation/notoriete.dart`.

## Format du fichier

Une ligne d'en-tête, puis une référence par ligne, colonnes séparées par des tabulations :

| Colonne | Exemple | Remarque |
| --- | --- | --- |
| Verset d'origine | `Gen.1.1` | Codes de livre identiques aux codes OSIS de Lumière |
| Verset cible | `John.1.1` ou `Ps.33.6-Ps.33.9` | Une plage peut changer de chapitre |
| Votes | `393` | Peut être nul ou négatif (référence jugée mauvaise) : ces références ne comptent pas |

## Versification

OpenBible.info suit la versification de la KJV. `correspondance_kjv.tsv` ramène ses identifiants à ceux de la Segond 1910 :

- **Psaumes** : la Segond compte le titre comme verset 1 (parfois 1 et 2) ; le verset KJV *n* devient *n*+1 (ou *n*+2).
- **Limites de chapitre différentes** (versets mis en correspondance dans l'ordre) : Exode 7-8, Lévitique 5-6, Nombres 29-30, 1 Samuel 23-24, 2 Chroniques 13-14, Job 38-41, Ecclésiaste 4-5 et 11-12, Cantique 6-7, Ésaïe 8-9, Ézéchiel 20-21, Osée 1-2 et 11-12, Jonas 1-2, Michée 4-5, Nahum 1-2.
- **Division de verset différente à l'intérieur d'un chapitre**, sans correspondance verset par verset : 1 Samuel 20, 1 Rois 22, Job 34, Ésaïe 64, Marc 9 et 10, Actes 19, 2 Corinthiens 13, Apocalypse 12. Les identifiants restent les mêmes ; un verset KJV en trop en fin de chapitre (Job 34:37, Ésaïe 64:12, Actes 19:41, 2 Corinthiens 13:14) est rattaché au dernier verset Segond. L'écart sur la notoriété est d'au plus un verset. LUM-015 affinera ces chapitres en J2.

La table a été construite le 4 décembre 2026 par `packages/corpus_tools/tool/correspondance_kjv.py` (à relancer depuis la racine du dépôt après un changement de source), en comparant, chapitre par chapitre, le nombre de versets de la Segond (`data/source/versification_reference.txt`) au plus grand verset que cite OpenBible.info. Après correspondance, chaque cible désigne un verset existant de la Segond (vérifié par `packages/corpus_tools/test/notoriete_test.dart`).

## Vérifier ou remplacer la copie figée

- **Vérifier** : `fvm dart test packages/corpus_tools/test/notoriete_test.dart`, ou, depuis `data/source/openbible/` : `sha256sum -c SHA256SUMS`.
- **Remplacer** (uniquement par un ticket dédié) : télécharger l'archive ci-dessus dans `data/source/openbible/cross-references.zip` (ignorée par Git), en extraire `cross_references.txt` à la place de l'ancien, régénérer `SHA256SUMS` avec `sha256sum cross_references.txt > SHA256SUMS`, mettre à jour ce tableau, puis relancer `fvm dart run corpus_tools notoriete` et les tests.
- `cross_references.txt` est gardé octet pour octet (`-text` dans `.gitattributes`).
