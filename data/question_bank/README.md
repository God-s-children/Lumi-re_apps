# Banque de questions préparées (66 livres)

Questions **originales** sur le texte Louis Segond 1910 embarqué dans
`apps/mobile/assets/corpus/corpus.sqlite.gz`. Formats inspirés de Biblolingo,
sans indice grammatical français.

## Fichiers

| Fichier | Rôle |
|---|---|
| `schema.json` | Schéma JSON d’un fichier livre |
| `<book_id>.json` | Banque d’un livre (ex. `Mark.json`) |
| `plan_10000.json` | Plan de répartition jusqu’à 10 000 questions (généré) |

## Types

1. **`mcq`** — QCM (4 choix, même catégorie)
2. **`true_false`** — Vrai / Faux factuel
3. **`match_pairs`** — 3–4 paires à associer
4. **`order_events`** — 3–4 événements à ordonner
5. **`fill_fact`** — trou sur un **fait / nom propre** uniquement (≤ 15 % du livre)

## Pilote Marc (qualité)

`Mark.json` (version 2) est le pilote exigeant : le verset n’est plus
affiché pendant un QCM / vrai-faux / paires, les trous portent sur un nom
ou un nombre, et `difficulty` reprend le niveau du verset (1–10).
Contrôle : `packages/domain/test/question_bank/mark_quality_test.dart`.
Régénération du fichier : `python3 tools/question_bank/build_mark_exigeante.py`.
Les 65 autres livres restent inchangés.

## Pipeline (`tools/question_bank/`)

```bash
# 1. Plan 10 000 questions
python3 tools/question_bank/plan_66_books.py

# 2. Génération (API ou --dry-run / --seeded-pilot)
python3 tools/question_bank/generate_bank.py --books Mark --target-total 200

# 3. Validation
python3 tools/question_bank/validate_bank.py

# 4. Injection dans un corpus.sqlite(.gz)
python3 tools/question_bank/build_bank_into_corpus.py \
  --source apps/mobile/assets/corpus/corpus.sqlite.gz \
  --output build/corpus_with_bank.sqlite.gz
```

Variables d’API (aucune clé en dur) : `OPENAI_API_KEY`, `OPENAI_BASE_URL`,
`ANTHROPIC_API_KEY`, ou Ollama local via `OPENAI_BASE_URL=http://127.0.0.1:11434/v1`.
