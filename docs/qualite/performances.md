# Performances

Mesures liées à GEN-10 / LUM-053 (et plus tard LUM-112). Les seuils de référence restent ceux de la feuille de route tant que Q6 n’est pas figée autrement : **50 ms / question**, **300 ms / série**.

## Générateur (LUM-053)

| Environnement | Pire série | Pire moy. / question | Date | Notes |
| --- | --- | --- | --- | --- |
| VM CI (`dart test -t perf`) | 21,6 ms | 2,16 ms | 2026-12-09 | Fixture `discoveryCorpus`, 20 séries après warm-up |
| Chrome (`dart test -p chrome -t perf`) | 16,7 ms | 1,67 ms | 2026-12-09 | Même batterie |
| flutter-tester (integration_test) | 10,0 ms | 1,00 ms | 2026-12-09 | `perf_generateur_test.dart` |
| Android (POCO X5 5G / appareil) | à mesurer | à mesurer | — | À refaire sur le téléphone de Djo145 (Q6) |

Commandes :

```bash
cd packages/domain && dart test -t perf
cd packages/domain && dart test -p chrome -t perf
cd apps/mobile && flutter test integration_test/perf_generateur_test.dart
```

## Optimisations envisagées si un seuil casse

1. Cache des entités / péricopes / vivier de distracteurs par livre (déjà chargés une fois par `buildSeries`).
2. Index SQLite sur `verse_id` / annotations de niveau (LUM-016).
3. Sortir le calcul du fil UI au-delà de 16 ms (CLI-04).
