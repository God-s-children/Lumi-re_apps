# D24 · Contrat du domaine : questions vraies et sans ambiguïté, réponse juste ou fausse, code en anglais

- **Statut** : Acceptée (proposée par Djo145 le 7 décembre 2026, validée par Elie224 le 9 décembre 2026 dans la PR #156)
- **Tickets concernés** : LUM-040, et en conséquence LUM-049, LUM-063, LUM-065, LUM-072, LUM-073, LUM-083, LUM-084
- **Source** : LUM-040 (contrat commun), que Elie224 a confié à Djo145 ; principes de vérité du projet (D15, PR-3)

## Contexte
LUM-040 fixe les modèles et les interfaces que les deux développeurs utilisent. Plusieurs choix restaient ouverts : la forme exacte d'une question et de sa réponse, l'empreinte, le format JSON, la langue du code. Les critères de choix, par ordre de priorité, sont : **la vérité** (rien qui ne soit pas dans la Bible), **la clarté pour l'utilisateur**, puis **l'apprentissage**.

## Décision

### 1. Une question est vraie et n'a qu'une bonne réponse
- Le passage affiché est **le texte exact** d'un verset de la Segond 1910. Une question peut **masquer** des mots entiers ; elle ne peut **jamais** en changer un.
- **Vrai ou faux (VF)** : le verset est toujours affiché tel quel. La question porte sur une **affirmation à son sujet** (« Dans ce verset, c'est Pierre qui parle. »), et le verset, avec son contexte, suffit à trancher. L'ancienne règle, qui remplaçait un nom **dans le verset** pour fabriquer le cas « faux », est abandonnée : elle affichait un verset modifié.
- Une question n'a **qu'une** bonne réponse : pas deux choix identiques, pas d'élément en double à remettre en ordre.
- `questionProblems()` (`packages/domain/lib/model/question_checks.dart`) vérifie ces règles. Le générateur l'applique à ses questions de référence, et les doublures de test la passent.

### 2. Une réponse est juste ou fausse
- `AnswerStatus` n'a que deux valeurs : `correct` et `incorrect`. Il n'y a plus de statut « partiel ».
- Une question à plusieurs trous n'est juste que si **tous** les trous sont justes. Le retour (`ValidationResult.correctBlanks`) montre quels trous étaient justes, pour apprendre.
- Score d'une série : juste = 1, faux = 0. Un verset raté entre en révision (boîte 1).
- La **sévérité** (souple, normale, stricte) est conservée : elle décide seulement des fautes de frappe tolérées dans une réponse tapée. Un autre mot, un autre nom ou une négation inversée sont toujours faux (VAL-04, VAL-06).

### 3. Les modes de réponse et la forme d'une question
- Quatre modes : **choix** (A, B, C, D…), **saisie**, **remise en ordre**, **vrai ou faux**. Le mode découle du patron (`PatternId.answerMode`).
- Le verset à trou se joue en choix (`fillBlankChoice`, `TROU_CHOIX`) ou en saisie (`fillBlankTyped`, `TROU_LIBRE`), selon la grille. Le nombre de choix suit la grille : 3 à la ligne 1, 4 des lignes 2 à 6, 5 des lignes 7 à 10.
- Les choix proposés, leur ordre d'affichage et la bonne réponse sont **dans la question** (`AnswerKey`) : le validateur et l'écran n'ont rien à deviner ni à relire dans le corpus.
- Après chaque réponse, juste ou fausse, l'écran affiche les versets supports **en entier, avec leur référence** : c'est le moment où l'on apprend.

### 4. L'empreinte d'une question
SHA-256 tronqué à 128 bits (32 caractères hexadécimaux), de : la version du générateur, le patron, les versets supports triés, l'énoncé, le passage et **la bonne réponse**. Les mauvais choix et l'ordre d'affichage n'y entrent pas : la même question avec d'autres distracteurs reste la même question, et la révision ne la repose pas (GEN-03, GEN-09).

### 5. JSON et classes immuables
- `json_serializable`, comme le recommande le ticket, avec `freezed` pour l'égalité, `copyWith` et les variantes (`sealed`). Le code généré (`*.g.dart`, `*.freezed.dart`) est committé.
- Clés JSON en `snake_case`, comme `data/` et `corpus.sqlite`. Variantes repérées par une clé (`kind`, `mode`, `type`).
- Dates toujours enregistrées en UTC (ISO 8601, suffixe `Z`).

### 6. Code en anglais
Les noms du code et des clés JSON sont en anglais ; la documentation et les textes affichés restent en français. Correspondance avec les noms des documents :

| Documents | Code |
| --- | --- |
| `TROU_CHOIX`, `TROU_LIBRE`, `CHAPITRE`, `EPISODE`, `ORDRE`, `QUI`, `VF` | `fillBlankChoice`, `fillBlankTyped`, `chapter`, `episode`, `order`, `who`, `trueFalse` |
| accepté / refusé | `correct` / `incorrect` |
| souple, normal, strict | `lenient`, `normal`, `strict` |
| découverte, révision | `discovery`, `review` |
| `GenerateurSeries`, `Validateur`, `Progression`, `Encouragements` | `SeriesGenerator`, `AnswerValidator`, `ProgressTracker`, `EncouragementEngine` |
| `FauxGenerateur`, `faux_generateur_test.dart` | `FakeSeriesGenerator`, `fake_series_generator_test.dart` |
| `Event` (palier B) | `StoryEvent`, pour ne pas le confondre avec les événements du journal |

Les clés des **fichiers de données nouveaux** sont aussi en anglais : la banque d'encouragements (`trigger`, `text`, `reviewed_by`, `reviewed_on`, `active`, conditions `score_min`, `milestone`…, LUM-081). Les variables des messages restent celles d'ENC-03 (`{livre.formeGenitive}`…), parce qu'elles font partie du texte rédigé et relu. Les fichiers existants (`data/livres.yaml`, `data/annotations/`) et les colonnes de `corpus.sqlite` ne changent pas.

Le code déjà écrit en français (`corpus_tools`, `normaliser()`, les sept premiers paramètres de `parametres.dart`) **n'est pas renommé maintenant**, pour ne pas casser la chaîne de PR en cours. Un ticket de renommage pourra suivre sa fusion.

### 7. Interfaces
- `CorpusRepository` et `SeriesGenerator` sont asynchrones (SQLite, worker Web). `AnswerValidator`, `ProgressTracker` et `EncouragementEngine` sont des fonctions pures et synchrones.
- `CODEOWNERS` désigne les deux développeurs pour `packages/domain/lib/model/` et `packages/domain/lib/ports/`. GitHub n'exige l'accord que d'**un** propriétaire, et `main` n'est pas protégée (D23) : l'accord des **deux** reste une règle d'équipe.

## Options écartées
- **Statut « partiel »** (VAL-05 d'origine) : moins clair pour l'utilisateur, et un demi-point brouille le score. Le détail par trou garde l'information utile.
- **VF par substitution dans le verset** : afficherait un verset qui n'est pas dans la Bible.
- **JSON écrit à la main** : beaucoup de code répétitif et des fautes de frappe dans les clés.
- **Empreinte incluant les distracteurs** : la même question reviendrait en révision avec d'autres mauvais choix.

## Conséquences si on revient dessus
- Revenir au statut « partiel » : ajouter une valeur à `AnswerStatus`, et revoir VAL-05, PROG-06, PROG-09 et ENC-01.
- Revenir au VF par substitution : `questionProblems()` le refuserait, puisqu'il exige le texte exact.
- Toute modification de `lib/model/` ou `lib/ports/` est relue par les deux développeurs.
