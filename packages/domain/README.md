# domain

Cœur métier de Lumière, en **Dart pur** : modèles, générateur de questions, validateur, progression et encouragements.

- Aucune dépendance à Flutter ni à Drift (principe PR-4, vérifié par un test dans LUM-040).
- Accès corpus (LUM-041) : `InMemoryCorpus` (tests) et `SqlCorpusRepository` (`package:sqlite3` en VM). Fixture Marc 1–4 : `test/fixtures/mini_corpus.sqlite`, régénérée via `packages/corpus_tools/tool/build_fixture_mini_corpus.dart`.
- Tests : `fvm dart test` (sur la VM) et `fvm dart test -p chrome` (dans le navigateur). La batterie de contrat SQLite est `@TestOn('vm')`.

Voir `docs/Lumiere-Tickets.md`, sections 2.4 et 2.6.
