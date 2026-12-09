# domain

Cœur métier de Lumière, en **Dart pur** : modèles, générateur de questions, validateur, progression et encouragements.

- Aucune dépendance à Flutter ni à Drift (principe PR-4, vérifié par un test dans LUM-040).
- Accès corpus (LUM-041) : `InMemoryCorpus` (tests) et `SqlCorpusRepository` (`package:sqlite3` en VM). Fixture Marc 1–4 : `test/fixtures/mini_corpus.sqlite`, régénérée via `packages/corpus_tools/tool/build_fixture_mini_corpus.dart`.
- PRNG (LUM-042) : `Prng` (Mulberry32 32 bits), `seriesSeed` / `questionSeed`, `generatorVersion`. Déterminisme : `fvm dart test -p vm,chrome -t determinisme`.
- Goldens (LUM-052) : `test/golden/*.json` (100 questions/patron). `fvm dart test -t golden`. Régénérer seulement après bump de `generatorVersion` : `dart run tool/update_golden.dart`.
- Perf (LUM-053) : seuils GEN-10 (50 ms / question, 300 ms / série). `dart test -t perf` ; rapport dans `docs/qualite/performances.md`.
- Tests : `fvm dart test` (sur la VM) et `fvm dart test -p chrome` (dans le navigateur). La batterie de contrat SQLite est `@TestOn('vm')`.

Voir `docs/Lumiere-Tickets.md`, sections 2.4 et 2.6.
