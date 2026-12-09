# Annotations du palier B (LUM-030 à LUM-039)

Un dossier par livre, nommé par son code OSIS (`Mark/`, `Gen/`…), avec `livre.yaml`, `entites.yaml`, `mentions.yaml`, `locuteurs.yaml`, `evenements.yaml`, `pericopes.yaml` et `sensibles.yaml`.

Le format est décrit dans `docs/annotation/format.md`, avec un exemple complet sur Marc 1:1-11 dans `docs/annotation/exemple/`.

Contrôle : `cd packages/corpus_tools` puis `fvm dart run corpus_tools annotations check`. Il tourne aussi dans l'intégration continue.
