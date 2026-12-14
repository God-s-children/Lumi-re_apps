# Versification de la Segond 1910 (LUM-015)

Ce fichier accompagne la table `versification_reference.txt` (nombre de versets de chaque chapitre, construite à partir du texte d'eBible.org le 4 décembre 2026). La commande `corpus_tools check` compare le texte à cette table et échoue sur toute anomalie qui n'est pas justifiée ci-dessous.

Lancer le contrôle : `cd packages/corpus_tools` puis `fvm dart run corpus_tools check`. Le rapport est écrit dans `build/rapport_integrite.md`.

## Écarts connus avec d'autres versifications

Ces écarts sont **normaux** : ils viennent de la numérotation propre à la Segond 1910. Ils ne sont pas des anomalies, car la table de référence suit la Segond.

| Livre | Segond 1910 | Autre versification | Remarque |
| --- | --- | --- | --- |
| Joël | 3 chapitres | 4 dans le texte hébreu | Joël 2:28-32 de la Segond correspond à Joël 3 de l'hébreu. |
| Malachie | 4 chapitres | 3 dans le texte hébreu | Malachie 4 de la Segond correspond à Malachie 3:19-24 de l'hébreu. |
| 3 Jean | 15 versets | 14 dans certaines éditions anglaises | Le verset 15 de la Segond est la fin du verset 14 ailleurs. |
| Psaumes | Le titre du psaume est le verset 1 (« Psaume de David… ») | Le titre n'est pas numéroté dans les éditions anglaises | Les psaumes à titre ont un verset de plus ; le Psaume 3 compte 9 versets. |
| Actes 28:29 | Verset entre crochets | Verset absent de certaines éditions critiques | Le texte est gardé tel quel, crochets compris. |
| 1 Samuel 6:19 | « [cinquante mille] » entre crochets | — | Les crochets font partie du texte de la Segond. |

## Anomalies acceptées

Une ligne par anomalie justifiée : la clé exacte affichée par `corpus_tools check`, entre accents graves, puis la justification et la référence de vérification. Une justification qui ne correspond plus à aucune anomalie est signalée dans le rapport.

| Clé | Justification | Vérifié dans |
| --- | --- | --- |

Aucune anomalie à ce jour (texte d'eBible.org du 30 octobre 2026) : pas de lacune, pas de doublon, pas de verset vide, aucun caractère hors de la liste autorisée.

## Vérification par échantillonnage dans Wikisource

La table de référence a été construite à partir du texte. Elle doit être comparée, par échantillonnage, au fac-similé de l'édition de 1910 sur Wikisource. Cocher chaque ligne après vérification (nom et date).

| Chapitre | Versets dans la table | Vérifié |
| --- | --- | --- |
| Genèse 1 | 31 | [x] Elie224, 2026-12-08 (Wikisource *Bible Segond 1910/Genèse*, ancres `1-1`…`1-31`) |
| Psaumes 3 | 9 | [x] Elie224, 2026-12-08 (Wikisource *Livre des Psaumes*, ancres `3-1`…`3-9`) |
| Psaumes 119 | 176 | [x] Elie224, 2026-12-08 (Wikisource *Livre des Psaumes*, ancres `119-1`…`119-176`) |
| Joël 2 | 32 | [x] Elie224, 2026-12-08 (Wikisource *Bible Segond 1910/Joël*, ancres `2-1`…`2-32`) |
| Joël 3 | 21 | [x] Elie224, 2026-12-08 (Wikisource *Bible Segond 1910/Joël*, ancres `3-1`…`3-21`) |
| Malachie 4 | 6 | [x] Elie224, 2026-12-08 (Wikisource *Bible Segond 1910/Malachie*, ancres `4-1`…`4-6`) |
| Marc 9 | 51 | [x] Djo145, 2026-12-14 (Wikisource *Bible Segond 1910/Évangile selon Marc*, ancres `9-1`…`9-51` : « Ayez du sel en vous-mêmes… » est le verset 51) |
| Marc 10 | 53 | [x] Djo145, 2026-12-14 (Wikisource *Bible Segond 1910/Évangile selon Marc*, ancres `10-1`…`10-53` : « Aussitôt il recouvra la vue… » est le verset 53) |
| Marc 16 | 20 | [x] Elie224, 2026-12-08 (Wikisource *Évangile selon Marc*, ancres `16-1`…`16-20`) |
| Actes 28 | 31 | [x] Elie224, 2026-12-08 (Wikisource *Actes des Apôtres*, ancres `28-1`…`28-31`) |
| Romains 16 | 27 | [x] Elie224, 2026-12-08 (Wikisource *Épître aux Romains*, ancres `16-1`…`16-27`) |
| 3 Jean 1 | 15 | [x] Elie224, 2026-12-08 (Wikisource *Troisième épître de Jean*, ancres `1-1`…`1-15`) |
