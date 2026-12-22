# Relectures du palier A (LUM-028, LUM-029) et des patrons (LUM-043+)

## Questions générées (LUM-043)

`trou_choix_Mark.csv` : 50 questions `TROU_CHOIX` sur Marc 1–4 (fixture
`mini_corpus.sqlite`). Régénérer :

```
cd packages/domain
dart run tool/gen_trou_choix_relecture.dart
```

Colonnes : `fingerprint`, `verset`, `ligne`, `énoncé`, `passage`, `choix`,
`bonne_réponse`, `ok ?`, `commentaire`. Le pré-contrôle machine
(`questionProblems`) remplit `ok ? = oui` ; une relecture humaine confirme.

---

# Échantillon d'annotations (LUM-028, LUM-029)

Un fichier par livre, `<code OSIS>.csv`, produit par :

```
cd packages/corpus_tools
dart run corpus_tools sample --graine 2026
dart run corpus_tools sample --livre Mark --n 50 --graine 2026
dart run corpus_tools sample-report
```

- **Tirage** : n versets au hasard (tous les versets si le livre en a moins), dans l'ordre du livre. Même livre, même n et même graine donnent toujours le même échantillon : notez la graine utilisée dans la pull request. Sans `--livre`, les 66 livres sont tirés.
- **Format** : UTF-8 avec BOM, colonnes séparées par des points-virgules ; le fichier s'ouvre directement dans Excel ou LibreOffice.
- **Pas d'écrasement** : avec `--livre`, la commande refuse de remplacer un fichier qui existe déjà (il a peut-être été relu). Sans `--livre`, un CSV déjà présent est sauté. Pour tirer un nouvel échantillon après une correction des règles, ajoutez `--forcer` et changez de graine.
- **Rapport** : `sample-report` lit les CSV `<code OSIS>.csv` et ignore les autres fichiers du dossier. Il compte, par livre, les versets, les lignes relues, les `oui`, les `non` et le taux d'erreur (`non` / lignes relues). Un livre entièrement relu dont le taux dépasse 5 % fait échouer la commande.

## Colonnes

| Colonne | Contenu |
| --- | --- |
| `id` | Identifiant du verset (`Mark.4.39`) |
| `texte` | Texte de la Segond 1910 |
| `éligible` | `oui` ou `non` (LUM-023) |
| `motif` | Motif d'exclusion si le verset n'est pas éligible : `trop_court`, `noms_propres`, `genealogie`, `liste`, `denombrement`, `derogation` |
| `mots masquables` | Pour un verset éligible, les mots qui peuvent être masqués, du plus intéressant au moins intéressant (LUM-024) |
| `ok ?` | **À remplir** : `oui` si l'éligibilité, le motif et les mots masquables sont corrects, `non` sinon |
| `commentaire` | **À remplir** si `ok ?` vaut `non` : ce qui ne va pas (« verset éligible alors que c'est une liste », « "point" ne devrait pas être masquable »…) |

## Règle de relecture (LUM-029)

Si plus de 5 % des versets d'un livre sont `non`, on corrige **la règle** (LUM-023 ou LUM-024), pas le verset, puis on tire un nouvel échantillon. Les fichiers relus restent versionnés ici.

## Questions générées (LUM-110)

Un fichier par livre dans `questions/`, produit par :

```
cd packages/corpus_tools
dart run corpus_tools build
dart run corpus_tools questions-sample --graine 1
```

- **Palier B** (Marc, sur le corpus actuel) : 30 questions par patron.
- **Palier A** : 10 questions par livre.
- **Tirage** : séries de découverte du vrai générateur, puis complément par le même patron si un quota manque. Même graine, même échantillon. Pour ORDRE, si le budget d'un niveau ne donne pas 30 questions distinctes, le complément tire sur les événements de tout le livre.
- **Format** : UTF-8 avec BOM, séparateur `;`.
- **Pas d'écrasement** : la commande refuse de remplacer un CSV existant. `--forcer` le remplace.

| Colonne | Contenu |
| --- | --- |
| `classement` | **À remplir** : `ok`, `mineure` ou `bloquante` |
| `commentaire` | **À remplir** si le classement n'est pas `ok` |

`dart run corpus_tools questions-report` calcule, par livre et par patron, le nombre de questions, de lignes relues et le taux d'erreurs bloquantes. Une erreur bloquante se corrige à sa cause (règle, annotation, lexique), jamais en retouchant la question. Le seuil du ticket est moins de 2 % d'erreurs bloquantes après correction.
