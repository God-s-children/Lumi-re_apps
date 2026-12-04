# Passation entre développeurs

Ce fichier dit **où en est le projet** et **qui reprend quoi**. On le met à jour à la fin de chaque session de travail, dans la même pull request que le travail fait. Le plus récent est en haut.

**Règles de passation**
1. On ne laisse jamais un ticket « à moitié » sans le dire ici : ce qui est fait, ce qui reste, sur quelle branche.
2. Le travail part toujours dans une pull request ; l'autre développeur la relit (c'est aussi la « relecture croisée » demandée par plusieurs tickets).
3. Avant de commencer, on lit la dernière entrée de ce fichier, puis on vérifie dans le ticket que ses dépendances (« Dépend de ») sont terminées.
4. L'ordre de travail de chacun est dans `docs/Lumiere-Tickets.md`, section 1, « Ordre conseillé en J1 ».

---

## 4 décembre 2026 — Elie224 (Dev A) → Djo145 (Dev B)

**Fait (branche `lum-001-002-003-007-cadrage`, pull request à relire)**
- **LUM-001 (#4)** : fiche `data/source/fraLSG/LICENCE.md` et relevé `docs/preuves/fraLSG.md`. Le texte est dans le domaine public, sans condition. Reste : les deux captures d'écran (Elie224 les ajoute).
- **LUM-002 (#5)** : registre `docs/decisions/`, avec les décisions D1 à D17, D20 et D21 et leur statut (D7 remplacée par D15). Terminé après ta relecture.
- **LUM-003 (#3)** : fiches Q1 à Q9 dans `docs/decisions/`. Q1 à Q5, Q8 et Q9 sont décidées. **Q6 (appareils de référence) et Q7 (seuils) sont proposées : à valider par toi** dans la relecture, en commentaire de la pull request.
- **LUM-007 (#9)** : guide `docs/runbooks/installation_poste.md`. Reste : chacun installe son poste et joint la sortie de `fvm flutter doctor -v` au ticket.
- `README.md`, `docs/Lumiere-Tickets.md` et `docs/Feuille-de-route-v2.md` sont sur `main`.

**À faire par Djo145, dans cet ordre**
1. Relire et approuver la pull request de cadrage. Valider ou modifier Q6 et Q7 (fiches `Q06-…` et `Q07-…`, passer le statut à « Décidé »).
2. **LUM-007** : installer ton poste avec le guide, joindre ta sortie de `fvm flutter doctor -v` à #9.
3. **LUM-004 (#6)** : monorepo, `.fvmrc`, intégration continue, protection de `main`. **C'est le ticket qui débloque tout le reste** (LUM-008, LUM-010, LUM-040, LUM-090).
4. Prévenir Elie224 dès que LUM-004 est fusionné : on fait **LUM-040 (#41) ensemble**.

**À faire par Elie224 en parallèle**
- Ajouter les deux captures d'écran de LUM-001, puis fermer #4.
- **LUM-006 (#8)** : configurer le projet GitHub (Auto-add, champs, « Blocked by »), à la main dans l'interface de GitHub.
- **LUM-007** : installer son poste, joindre sa sortie de `flutter doctor` à #9.
- Dès LUM-004 fusionné : **LUM-010** (télécharger la Segond), puis la chaîne du corpus (section 1 du document des tickets).

**Points d'attention**
- Ne pas commencer LUM-010 ni LUM-040 avant que LUM-004 soit fusionné : le dépôt n'a pas encore de structure.
- La version de Flutter sera fixée par Djo145 dans `.fvmrc` (LUM-004). Elie224 fait ensuite `fvm install`.
