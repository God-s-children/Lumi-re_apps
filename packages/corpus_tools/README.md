# corpus_tools

Outils en ligne de commande qui construisent `corpus.sqlite` à partir des données du dossier `data/` : texte Segond 1910 (USFM), lexiques, annotations, allocation des niveaux.

- Tests : `fvm dart test` (depuis ce dossier).
- Aide : `fvm dart run corpus_tools`.

## Commandes

Toutes se lancent depuis ce dossier ; elles trouvent seules la racine du dépôt.

| Commande | Ticket | Rôle |
| --- | --- | --- |
| `fvm dart run corpus_tools check` | LUM-015 | Contrôle l'intégrité du texte et de la versification ; écrit `build/rapport_integrite.md` ; échoue sur toute anomalie non justifiée dans `data/source/versification.md`. |
| `fvm dart run corpus_tools noms-propres` | LUM-021 | Extrait les noms propres candidats dans `build/noms_propres_candidats.csv`, à relire dans LUM-022. |
| `fvm dart run corpus_tools annotations check [dossier] [--livre <Livre>] [--termine]` | LUM-030 | Contrôle les fichiers d'annotation de `data/annotations/` (ou du dossier donné). `--livre` n'en contrôle qu'un ; `--termine` dit ce qui manque pour le marquer `termine`. Format : `docs/annotation/format.md`. |
| `fvm dart run corpus_tools eligibilite` | LUM-023 | Statut d'éligibilité de chaque verset (règles, plus dérogations de `data/regles/derogations_eligibilite.yaml`) ; statistiques par livre dans `build/rapport_eligibilite.md`. |
| `fvm dart run corpus_tools notoriete` | LUM-025 | Notoriété de chaque verset éligible : votes des références croisées d'OpenBible.info (`data/source/openbible/`), ramenés en centile par livre, puis surcharges de `data/regles/notoriete_surcharges.yaml` ; les plus cités de chaque livre dans `build/rapport_notoriete.md`. |
| `fvm dart run corpus_tools difficulte` | LUM-026 | Difficulté de chaque verset éligible : `0,6 × (1 − notoriété) + 0,25 × longueur + 0,15 × densité de noms propres`, poids `DIFF_POIDS_*` de `parametres.dart` ; résumé par livre dans `build/rapport_difficulte.md`. |
| `fvm dart run corpus_tools allocation` | LUM-027 | Répartit les versets éligibles de chaque livre en 1 à 10 niveaux (tri par difficulté, tranches égales à un près) et donne la ligne de grille de chaque niveau ; résumé dans `build/rapport_allocation.md`. L'écriture dans `corpus.sqlite` se fera avec LUM-016. |
| `dart run corpus_tools sample [--livre Mark] --n 50 --graine 2026` | LUM-028, LUM-029 | Tire un échantillon reproductible (même graine, même échantillon) et écrit `docs/relectures/<Livre>.csv` (UTF-8 avec BOM, séparateur `;`) : id, texte, éligible, motif, mots masquables, puis « ok ? » et « commentaire » à remplir. Sans `--livre`, tire les 66 livres et saute un CSV déjà présent. Avec `--livre`, refuse d'écraser un fichier existant sans `--forcer`. Les CSV versionnés utilisent la graine 2026. |
| `dart run corpus_tools sample-report` | LUM-029 | Calcule, par livre, le taux d'erreur des CSV relus. Au-dessus de 5 % sur un livre entièrement relu, la commande échoue. |
| `fvm dart run corpus_tools preannoter Mark` | LUM-031 | Propose une entité pour chaque mention de nom propre ; écrit `data/annotations/Mark/mentions.yaml` et `build/a_verifier_Mark.csv`. Règles : `data/regles/regles_preannotation.yaml`. |
| `fvm dart run corpus_tools preannoter-locuteurs Mark` | LUM-032 | Propose le locuteur de chaque parole : paroles de Jésus balisées `\wj` dans l'USFM, puis verbes de parole suivis de « : » et sujet nommé le plus proche (d'après `mentions.yaml`). Écrit `data/annotations/Mark/locuteurs.yaml` et `build/a_verifier_locuteurs_Mark.csv`. |
| `fvm dart run corpus_tools preannoter-pericopes Mark` | LUM-032 | Propose un découpage en péricopes (chapitres, titres de section `\s1`, transitions, paragraphes `\p`) ; écrit `data/annotations/Mark/pericopes.yaml`. |
| `fvm dart run corpus_tools build [--check]` | LUM-016 | Construit `build/corpus.sqlite` (schéma de la section 3.4 d) et `build/manifest.json`, avec les livres de `data/livres.yaml` (LUM-014) et la version de `data/VERSION`. Build reproductible. `--check` construit une seconde fois et échoue si le SHA-256 change, si le fichier dépasse 25 Mo ou si une clé étrangère est violée. |

## Bibliothèque

| Dossier | Ticket | Contenu |
| --- | --- | --- |
| `lib/usfm/` | LUM-011 | Parseur USFM vers `RawVerse` |
| `lib/books/` | LUM-012, LUM-015 | Codes des 66 livres (rang, USFM, OSIS, chapitres) |
| `lib/ids/` | LUM-012 | Identifiants `Mark.4.39`, ordre numérique, identifiants retirés |
| `lib/text/` | LUM-013 | `VersetCorpus` : texte NFC et texte normalisé |
| `lib/lexiques/` | LUM-020, LUM-022 | Lecture des lexiques |
| `lib/integrity/` | LUM-015 | Contrôle d'intégrité |
| `lib/corpus/` | LUM-016 | Schéma de `corpus.sqlite`, lecture de `data/livres.yaml`, construction du corpus et du manifeste |
| `lib/annotation/` | LUM-021, LUM-023, LUM-024, LUM-025, LUM-026, LUM-027, LUM-028, LUM-030, LUM-031 | Noms propres candidats, éligibilité, mots masquables, notoriété, difficulté, allocation par niveau, échantillons de relecture, contrôle des annotations, pré-annotation |

Voir `docs/Lumiere-Tickets.md`, section 3, et les tickets LUM-010 à LUM-039.
