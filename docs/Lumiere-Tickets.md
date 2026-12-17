# Lumière — Tickets du projet (version détaillée)

Organisation GitHub **God-s-children**, projet **Lumière**, modèle *Team planning*.
Ce document se suffit à lui-même : chaque ticket indique **quoi faire, pourquoi, dans quel ordre, avec quelle technologie, et comment prouver qu'il est terminé**.
Source : *Feuille de route Quiz Biblique v2*. Les références (`GEN-07`, `PROG-09`…) renvoient à ses exigences.

**Commencez par le ticket LUM-000** : il présente tout le projet, son but, son organisation et la façon de réaliser les tickets.

**Décisions prises depuis la feuille de route v2** (elles y sont reportées dans la révision du 4 décembre 2026, décisions D14 à D22 et questions Q1 à Q9)
- **Pas de versions V1, V2…** : un seul plan pour l'application complète, découpé en **jalons J1 à J6** (section 1). Les jalons fixent seulement l'ordre de réalisation.
- L'application cible **Android et le Web**. Il n'y a pas d'application iPhone native : les utilisateurs d'iPhone passent par le site Web (voir « Ce qui n'est pas prévu », section 8).
- **Aucun modèle d'IA ni de ML**. La raison est donnée en section 2.4.
- Le compte Google Play est **personnel**. Le test fermé de 12 testeurs pendant 14 jours est donc obligatoire (E10).
- L'application envoie des **rapports de plantage**, avec Sentry, sur Android et sur le Web (LUM-107).
- Les **66 livres** sont jouables dès le lancement, avec les questions automatiques (palier A). L'annotation manuelle (palier B) couvre **Marc et la Genèse** au lancement, puis les autres livres au jalon J6.
- La structure de la Bible dans l'application est décrite en section 3.4.
- **Jusqu'au lancement public (J4), il n'y a pas de serveur** : tout tourne sur l'appareil. Les **comptes et la synchronisation entre appareils** arrivent au jalon J5, avec un serveur Dart (Shelf) et PostgreSQL sur Oracle Cloud (E12).
- L'annotation de palier B est **semi-automatique** : des règles proposent les annotations, un humain valide ou corrige.

---

## Sommaire

0. [Comment utiliser ce document](#0-comment-utiliser-ce-document)
1. [Mise en place GitHub et règles de travail](#1-mise-en-place-github-et-règles-de-travail)
2. [Architecture technique](#2-architecture-technique)
3. [Le dataset : où le télécharger, comment l'intégrer, et la structure de la Bible](#3-le-dataset--où-le-télécharger-et-comment-lintégrer)
4. [Règles du jeu par niveau (génération et validation)](#4-règles-du-jeu-par-niveau-génération-et-validation)
5. [Déploiement](#5-déploiement)
6. [Stratégie de tests](#6-stratégie-de-tests)
7. [Graphe des dépendances et chemin critique](#7-graphe-des-dépendances-et-chemin-critique)
8. [Tickets](#8-tickets)
9. [Récapitulatif de tous les tickets](#9-récapitulatif-de-tous-les-tickets)
10. [Questions encore ouvertes](#10-questions-encore-ouvertes)

---

## 0. Comment utiliser ce document

Chaque ticket suit le même plan, à copier tel quel dans GitHub :

```
Responsable · Taille · Priorité P0, P1 ou P2 · Jalon · Étiquettes
Dépend de : …   Bloque : …
Pourquoi cette priorité : …
Objectif : …
Travail à faire : étapes techniques
Choix technique (quand il y en a un) : option retenue, pour et contre, options écartées
Critères d'acceptation : cases à cocher
Tests de validation : fichiers de test et commandes à exécuter, qui doivent passer
Références : exigences de la feuille de route v2
```

**Priorités**

| Priorité | Signification | Règle |
| --- | --- | --- |
| **P0** | Sur le chemin critique : le ticket bloque d'autres tickets ou le jalon en cours. | À traiter avant tout P1 de la même itération. |
| **P1** | Nécessaire à l'application, mais ne bloque pas l'étape suivante. | Planifié dans le jalon indiqué. |
| **P2** | Améliore l'application. Peut glisser au jalon suivant sans risque. | Seulement s'il reste de la capacité. |

**Tailles** : **S** = 1 jour ou moins ; **M** = 2 à 3 jours ; **L** = plus de 3 jours, découpé en sous-tickets (déjà indiqués) avant de commencer.

**Rôles**
- **Dev A** (Elie224) : corpus, pré-annotateur des entités, générateur, puis le serveur (`packages/domain`, `packages/corpus_tools`, `apps/server`).
- **Dev B** (Djo145) : application Flutter Android et Web, progression, encouragements, validateur, métadonnées des livres, pré-annotateur des locuteurs, déploiement, puis la synchronisation.
- **Relecteurs** : vous deux, plus des personnes de confiance pour le fond biblique (paroisse, groupe d'étude).

---

## 1. Mise en place GitHub et règles de travail

**Où se trouve quoi** : le code et les tickets sont dans le dépôt [God-s-children/Lumi-re_apps](https://github.com/God-s-children/Lumi-re_apps), et le suivi dans le projet [Lumiere](https://github.com/orgs/God-s-children/projects/1). Les 110 tickets, les 14 epics (E0 à E13) et le ticket « Ce qui n'est pas prévu » y sont créés (#1 à #125 ; LUM-008, ajouté ensuite, porte le numéro #125). La correspondance entre chaque code `LUM-xxx` et son numéro GitHub est dans les commentaires de LUM-000 (#1). Ce document est rangé dans le dépôt sous `docs/Lumiere-Tickets.md`. Les tickets du jalon J7 sont sur GitHub : E14 (#207), LUM-150 (#208), LUM-151 (#209), LUM-152 (#210), LUM-153 (#211), LUM-154 (#212), LUM-155 (#213).

**Étiquettes** : `priorité:P0` à `P2`, `jalon:J1` à `J7`, `taille:S` à `L`, et les étiquettes de domaine `epic`, `decision`, `infra`, `corpus`, `annotation`, `generateur`, `validateur`, `progression`, `encouragements`, `app`, `web`, `android`, `deploiement`, `qualite`, `beta`, `contenu`, `serveur`, `compte`, `jeu`.

**Jalons**

| Jalon | Contenu | Condition de sortie |
| --- | --- | --- |
| **J1 – Tranche verticale Marc** | Toute la chaîne sur le seul livre de Marc, jouable sur Android et sur le Web | LUM-094 terminé |
| **J2 – Contenu complet** | Palier A sur les 66 livres, palier B sur Marc et Genèse, tous les écrans | Tous les tickets J2 terminés, intégration continue verte |
| **J3 – Bêta** | Test fermé Google Play et bêta Web | Quota Play tenu 14 jours, retours traités |
| **J4 – Lancement public** | Google Play en production et site Web public | LUM-130 et LUM-131 terminés |
| **J5 – Comptes et synchronisation** | Connexion Google facultative, progression synchronisée entre téléphone et Web, serveur sur Oracle Cloud | LUM-149 terminé |
| **J6 – Enrichissement du contenu** | Annotation manuelle (palier B) des autres livres, livre après livre, publiée par mises à jour | Continu : chaque livre est un ticket (LUM-039) |
| **J7 – Jeu entre joueurs** | Partie entre 2, 3 ou 4 comptes, scores, gagnant, discussion écrite et vocale, camarades | LUM-154 et LUM-155 terminés |

**Pourquoi les comptes viennent après le lancement (J5 après J4)** : le jeu complet fonctionne sans serveur. Lancer d'abord permet d'avoir de vrais utilisateurs plus tôt, et de construire le serveur une fois le cœur stabilisé. Si vous voulez les comptes **dès** le lancement, il suffit de faire passer E12 avant E10 : LUM-120 dépendra alors aussi de LUM-149, et la fiche « Sécurité des données » (LUM-114) devra déclarer les données de compte dès la bêta.

**Répartition du travail entre les deux développeurs**

Dev A est **Elie224**, Dev B est **Djo145**. Chaque ticket est assigné dans GitHub : à l'un des deux, ou aux deux pour les tickets communs et ceux des relecteurs (que le binôme coordonne). Chacun travaille dans sa vue du projet filtrée sur « Assignee = moi », dans l'ordre des jalons puis des priorités.

Pour que chacun avance **sans attendre l'autre** :
1. **Le contrat d'abord, à deux** : LUM-040 fixe les modèles, les interfaces (`CorpusRepository`, `GenerateurSeries`, `Validateur`, `Progression`, `Encouragements`) et les doublures de test (`InMemoryCorpus`, `FauxGenerateur`). Ensuite, toute modification du contrat est relue par les deux (`CODEOWNERS`).
2. **Des doublures plutôt que de l'attente** : Dev B construit la progression, les couches de données et les écrans sur le mini-corpus provisoire (LUM-008) et sur `FauxGenerateur`. Les vraies pièces de Dev A les remplacent sans changer le code de Dev B.
3. **Très peu d'attentes** : Dev B n'attend Dev A que pour LUM-093 (mesures avec le vrai générateur, après LUM-050), et pour les lexiques dont dépendent LUM-014, 060, 062 et 032, livrés tôt par Dev A. Dans l'autre sens, Dev A a besoin de la révision Leitner (LUM-073) pour LUM-051 et des métadonnées de Marc (LUM-014) pour LUM-016 : Dev B les fait donc tôt.

**Ordre conseillé en J1**

| Semaine 1, à deux | Dev A (Elie224) | Dev B (Djo145) |
| --- | --- | --- |
| 007, 004 (A, repris de B), 002, 003, 006, 001 (A), puis **040** ensemble | 010 → 011 → 012 → 013 → 020 → 021 (puis 022, relecture) → 030 → 031 (pour lancer 033 à 036 par les relecteurs) → 023 → 024 → 025 → 026 → 027 → **016** → 041 → 042 → 043 → 044 → 045 → 047 → 048 → 046 → 049 → **050** → 051 → 052 | 090 → **008** → 070 → 081 → 071 → **073** → 072 → 083 → 014 (à livrer avant que A arrive à 016) → 060 → 061 → 062 → 063 → 032 → 091 et 092 → 097 → 103 → 098 → 096 → 099 → 074 → 093 (après 050) |

Fin de J1, à deux : 065, 037, puis **094**, où le vrai corpus et le vrai générateur remplacent les doublures.

**Les quatre points de rencontre** : fin de LUM-040 (contrat figé) ; fin de LUM-016 (vrai corpus) ; fin de LUM-050 (vrai générateur) ; LUM-065 puis LUM-094 (intégration). Entre ces points, un point hebdomadaire de 15 minutes suffit.

Charge estimée en J1 (S = 1 jour, M = 2,5, L = 5) : environ 60 jours pour Dev A et 47 pour Dev B, plus une douzaine de jours de tickets communs. Dev B porte en plus l'essentiel des jalons J2 à J4 (écrans, publication).

**Champs du projet** : Status (Backlog, Ready, In progress, In review, Done), Priority (P0, P1, P2), Size (S, M, L), Iteration (2 semaines), Jalon.

**Un ticket est « Ready »** quand ses dépendances sont « Done », ses critères sont compris par la personne qui le prend, et sa taille est S ou M.

**Un ticket est « Done »** quand :
1. tous ses critères d'acceptation sont cochés ;
2. tous ses tests de validation passent en local **et** dans l'intégration continue ;
3. la pull request a été relue par l'autre développeur ;
4. la documentation touchée est à jour (README du paquet, fichier de paramètres) ;
5. les tests des tickets dont il dépend passent toujours : aucune régression.

**Conventions Git**
- Branches nommées `lum-<numéro>-<mot-clé>`, par exemple `lum-043-trou-choix`.
- Une pull request par ticket, avec « Closes #<numéro> » dans la description.
- `main` est protégée **par convention** (décision D23 : dépôt privé au plan gratuit, GitHub n'applique pas la règle) : pull request obligatoire, intégration continue verte, une approbation de l'autre développeur, jamais de push forcé.
- Commits en français, à l'impératif : « Ajoute le patron TROU_CHOIX ».

---

## 2. Architecture technique

### 2.1 Vue d'ensemble

```mermaid
flowchart LR
  subgraph build ["Chaîne de construction (sur vos machines et dans GitHub Actions)"]
    SRC["Texte Segond 1910\n(USFM, eBible.org)"] --> CT["corpus_tools\n(CLI Dart)"]
    XREF["Références croisées\nOpenBible.info (CC-BY)"] --> CT
    ANN["Annotations B\n(YAML, relues)"] --> CT
    CT --> DB[("corpus.sqlite\n+ manifest.json")]
  end
  subgraph app ["Application Lumière (Flutter)"]
    UI["Front : écrans\nRiverpod + go_router"] --> DOM["Paquet domain\n(Dart pur)"]
    DOM --> CDB[("corpus.sqlite\nlecture seule")]
    DOM --> UDB[("user.sqlite\njournal + projections")]
  end
  DB -->|"embarqué dans l'APK\nou servi au site Web"| CDB
  app -->|"Android"| PLAY["Google Play"]
  app -->|"Web"| CF["Cloudflare Pages\n(hébergement statique)"]
  app -.->|"J5 : HTTPS, connexion Google,\nenvoi et réception des événements"| API["API Dart (Shelf)\nOracle Cloud"]
  API -.-> PG[("PostgreSQL")]
```

Les flèches en pointillés arrivent au jalon J5.

### 2.2 Front, back, modèles : qui fait quoi

| Couche | Contenu | Technologie |
| --- | --- | --- |
| **Front** | Écrans, navigation, état affiché, accessibilité | Flutter (Android et Web), `flutter_riverpod`, `go_router` |
| **Cœur métier** | Générateur, validateur, progression, encouragements : tout ce qui décide | Paquet `domain` en **Dart pur**, sans Flutter, testable seul |
| **Données sur l'appareil** | `corpus.sqlite` (lecture seule) et `user.sqlite` (journal de l'utilisateur) | SQLite via `drift` : natif sur Android, WebAssembly dans le navigateur |
| **Back, jusqu'au lancement (J1 à J4)** | (1) La **chaîne de construction** du corpus, qui transforme le texte et les annotations en `corpus.sqlite`. (2) L'**hébergement statique** du site Web. Aucun serveur n'exécute de code pour l'utilisateur. | CLI Dart `corpus_tools`, GitHub Actions, Cloudflare Pages |
| **Back, à partir de J5** | API REST : connexion avec un compte Google, stockage et redistribution des événements de progression, suppression et export du compte. Le serveur **ne calcule rien** : le jeu reste entièrement sur l'appareil. | Dart, **Shelf**, **PostgreSQL**, Docker Compose, Caddy (HTTPS) sur une instance Oracle Cloud Always Free (E12) |
| **Base de données serveur (J5)** | Utilisateurs, appareils, sessions, événements | PostgreSQL (section 8, LUM-142) |

**Pourquoi pas de serveur avant J5 ?** Tout le jeu (générer, corriger, compter) tourne sur l'appareil.
- **Pour** : 0 € d'hébergement ; aucun compte et aucune donnée personnelle, seulement des rapports de plantage sans identité (LUM-107), ce qui simplifie la fiche Google Play et le RGPD ; fonctionnement hors ligne ; un composant de moins à maintenir et à sécuriser.
- **Contre** : pas de synchronisation entre appareils avant J5 (en attendant, l'export et l'import d'une sauvegarde la remplacent, LUM-100) ; sur le Web, la progression est stockée dans le navigateur et peut être effacée si l'utilisateur vide ses données.

### 2.3 Paquets et outils

| Outil | Rôle | Pourquoi ce choix |
| --- | --- | --- |
| **Flutter**, canal stable, version figée avec **FVM** | Un seul code pour Android et le Web (le même code permettrait l'iOS si vous changiez d'avis, voir « Ce qui n'est pas prévu ») | FVM garantit que les deux développeurs et l'intégration continue utilisent exactement la même version. |
| **Dart 3** | Langage du domaine, de l'application et des outils | Un seul langage partout. |
| `flutter_riverpod` | État de l'interface | Testable, sans dépendre du contexte des widgets. |
| `go_router` | Navigation, URL propres sur le Web | Indispensable pour que les liens Web fonctionnent. |
| `drift`, `drift_flutter`, `sqlite3_flutter_libs` | SQLite typé, migrations | Le même code sur Android (natif) et le Web (WebAssembly). |
| `sqlite3.wasm` et `drift_worker.js` | SQLite dans le navigateur | Fournis par les projets `sqlite3` et `drift`, à placer dans `web/`. |
| `crypto` | SHA-256 pour les empreintes et les graines | Fonctionne aussi sur le Web. |
| `unorm_dart` | Normalisation Unicode NFC et NFD | Dart ne fournit pas la normalisation NFC dans sa bibliothèque standard. |
| `yaml`, `csv`, `args`, `sqlite3` | Outils du corpus | Lecture des annotations, interface en ligne de commande, écriture SQLite. |
| `test`, `glados` (tests de propriété), `flutter_test`, `integration_test` | Tests | Voir la section 6. |
| `sentry_flutter` | Rapports de plantage | Un seul outil pour Android **et** le Web (voir LUM-107). |
| `google_sign_in`, `flutter_secure_storage` (à partir de J5) | Connexion Google, stockage sûr des jetons sur Android | Voir LUM-140 et LUM-143. |
| Serveur (à partir de J5) : `shelf`, `shelf_router`, `postgres`, `sentry`, une bibliothèque JWT maintenue, Docker, Caddy, PostgreSQL | API, base de données, HTTPS | Voir E12. Le serveur réutilise le paquet `domain` pour les modèles d'événements. |
| `build_runner`, `drift_dev` | Génération du code Drift | Imposé par Drift. |

**Point technique important : le déterminisme sur le Web.** Sur le Web, Dart s'exécute en JavaScript : les entiers sont des nombres flottants précis seulement jusqu'à 2⁵³, et les opérations sur 64 bits ne donnent pas les mêmes résultats que sur Android. Le générateur pseudo-aléatoire doit donc travailler **sur 32 bits** (par exemple Mulberry32 ou xorshift32, avec un masque `& 0xFFFFFFFF` après chaque opération). On ne peut pas non plus utiliser `dart:math Random`, dont l'algorithme n'est pas garanti identique d'une plateforme ou d'une version à l'autre. Un test vérifie qu'une même graine produit les mêmes questions sur la machine virtuelle Dart et dans Chrome (LUM-042).

### 2.4 Les « modèles » : nos propres algorithmes

Dans ce projet, un « modèle » désigne **un algorithme que nous écrivons nous-mêmes**, et non un modèle d'IA téléchargé. Il y en a cinq. Ensemble, ils remplacent ce qu'une IA ferait, mais de façon **prévisible, explicable et testable**.

| # | Modèle | Ce qu'il fait | Type d'algorithme | Pourquoi ce type | Tickets |
| --- | --- | --- | --- | --- | --- |
| 1 | **Générateur de questions** | Fabrique chaque question à partir d'un verset et de ses annotations | **Règles et gabarits** (7 patrons) et **tirage pseudo-aléatoire à graine** (32 bits), réglés par une grille de 10 niveaux | Rien n'est inventé : la question reprend le texte exact. À graine égale, la question est identique, ce qui rend les tests possibles et le comportement reproductible sur Android et sur le Web. Le calcul tient en quelques millisecondes, hors ligne. | LUM-042 à LUM-053 |
| 2 | **Validateur de réponses** | Corrige une réponse tapée : accepte une faute de frappe, refuse une vraie erreur, dit ce qui manque | **Comparaison lexicale floue** : normalisation, distance de Damerau-Levenshtein mot par mot, seuils selon le niveau, règles anti-confusion (noms voisins, négations) | Chaque décision s'explique (« 1 faute tolérée sur un mot de 7 lettres »). Un nom de personnage confondu ou une négation inversée ne peuvent jamais passer. | LUM-060 à LUM-064 |
| 3 | **Moteur de progression** | Calcule ce qui a été étudié, les niveaux ouverts, les révisions dues | **Journal d'événements** (on ne modifie jamais le passé, on ajoute) et **projections** recalculables, plus la **répétition espacée de Leitner** (5 boîtes : 1, 3, 7, 14 et 30 jours) | Aucune perte possible, synchronisation sans conflit (on fait l'union des journaux, J5). Leitner est simple, éprouvé et compréhensible pour l'utilisateur. | LUM-070 à LUM-074 |
| 4 | **Moteur d'encouragement (« conversationnel »)** | Choisit et compose le message adressé à l'utilisateur après une question, une série, un palier… | **Sélection selon le contexte** dans une banque de messages relus, avec des **grammaires de fragments** dont toutes les combinaisons sont relues avant publication | Il donne l'impression d'une conversation variée et adaptée au moment, **sans aucune phrase inventée**. Le fonctionnement détaillé est en section 4.6. | LUM-080 à LUM-085 |
| 5 | **Pré-annotateur** | Propose qui est qui dans le texte (quel Jean ? qui parle ?), découpe les épisodes | **Système à règles de contexte**, avec des scores pondérés et un seuil de confiance. L'humain valide les cas incertains | Les règles sont explicables et corrigeables en une ligne, et elles n'ont pas besoin de données d'entraînement. Chaque correction humaine devient une règle de plus. | LUM-030 à LUM-032 |

**Ce que nous n'utilisons pas, et pourquoi**
- **Pas d'IA générative** (de type ChatGPT) pour écrire des questions, des corrections ou des messages. Elle peut inventer un verset ou déformer un sens, ce qui est inacceptable pour une application biblique (principe PR-1).
- **Pas de modèle d'embeddings** (par exemple `multilingual-e5-small`, proposé dans le premier document).
  - **Pourquoi** : la saisie libre ne concerne que les versets à trous, où le validateur lexical suffit. Ces modèles confondent des phrases opposées : « Caïn tua Abel » et « Abel tua Caïn » obtiennent une similarité presque parfaite. Ils ajouteraient environ 118 Mo et seraient difficiles à faire tourner dans le navigateur.
  - **Pour** ce choix : une application légère et un comportement entièrement testable.
  - **Contre** : une paraphrase très libre d'un trou de plusieurs mots est refusée. C'est acceptable, puisque les trous portent sur des mots précis.
  - Si vous changiez d'avis, il ne pourrait venir qu'en complément, désactivable, et sans jamais pouvoir faire accepter une erreur critique (voir « Ce qui n'est pas prévu », section 8).

**Les modèles de données** (classes Dart du domaine) sont autre chose : `Book`, `Chapter`, `Verse`, `VerseAnnotation`, `Entity`, `Mention`, `Event`, `Pericope`, `Question`, `Series`, `AnswerEvent`, `SeriesEvent`, `RevisionItem`, `BookProgress`… Ils sont décrits en section 8 de la feuille de route et créés par LUM-040.

### 2.5 Organisation du dépôt `Lumi-re_apps`

```
Lumi-re_apps/
├─ .fvmrc                         version de Flutter figée
├─ .github/workflows/ci.yml       analyse, tests, construction du corpus
├─ .github/workflows/release.yml  AAB Android et site Web
├─ data/
│  ├─ source/fraLSG/              USFM d'origine, SHA256SUMS, LICENCE.md
│  ├─ source/openbible/           cross_references.txt, LICENCE.md (CC-BY)
│  ├─ lexiques/                   mots_vides.txt, negations.txt, noms_propres.yaml, titres_divins.txt
│  ├─ annotations/<LIVRE>/        entites.yaml, mentions.yaml, locuteurs.yaml, evenements.yaml, pericopes.yaml, sensibles.yaml
│  ├─ regles/                     regles_preannotation.yaml, derogations_eligibilite.yaml, notoriete_surcharges.yaml
│  └─ encouragements/             banque.yaml, grammaires.yaml, expansions_relues.txt
├─ packages/
│  ├─ domain/                     Dart pur (lib/, test/)
│  └─ corpus_tools/               CLI Dart (bin/, lib/, test/)
├─ apps/mobile/                   application Flutter (android/, web/, lib/, test/, integration_test/)
├─ apps/server/                   serveur Shelf, à partir de J5 (lib/, migrations/, test/, Dockerfile, docker-compose.*.yml)
└─ docs/                          Lumiere-Tickets.md, decisions/, runbooks/, annotation/, relectures/, qualite/, beta/, guide_editorial.md, parametres.md
```

### 2.6 Comment les modèles travaillent ensemble

**Le principe** : les cinq algorithmes ont chacun **leur propre rôle**, mais ils s'appuient tous sur **le même jeu de données**, `corpus.sqlite` : le texte, les annotations et la banque de messages. Ce ne sont pas des modèles « entraînés » : ils **lisent** ces mêmes données. Ils s'échangent un **seul objet commun**, la `Question`, qui contient tout ce qu'il faut savoir : le verset, la réponse attendue, les variantes acceptées, le niveau, la sévérité et le contexte. Ainsi, **quelle que soit la question générée, le validateur et le moteur d'encouragement savent y répondre**, sans rien deviner.

**Exemple de bout en bout : Jean 3:16, verset à compléter**

```mermaid
sequenceDiagram
  participant C as corpus.sqlite (jeu de données commun)
  participant G as Générateur
  participant U as Utilisateur
  participant V as Validateur
  participant P as Progression
  participant E as Encouragement
  G->>C: lit John.3.16 (texte, mots masquables, niveau)
  G->>U: « Car Dieu a tant aimé le monde qu'il a donné son ____ unique… » (Jean 3:16)
  U->>V: tape « fils »
  V->>V: compare à la réponse attendue contenue dans la Question (« Fils », normalisé en « fils »)
  V->>P: statut = accepté, versets supports = [John.3.16]
  P->>P: marque John.3.16 vu, recalcule le %, met à jour la révision
  P->>E: événement « question réussie » + contexte (score, livre, palier franchi ?)
  E->>C: lit la banque de messages relus
  E->>U: « Juste ! Vous connaissez bien ce passage. »
```

Le texte complet de Jean 3:16 dans la Segond 1910 : « Car Dieu a tant aimé le monde qu'il a donné son Fils unique, afin que quiconque croit en lui ne périsse point, mais qu'il ait la vie éternelle. »

**Qui fait quoi dans cet exemple**

| Étape | Modèle | Ce qu'il sait | Ce qu'il ne fait **pas** |
| --- | --- | --- | --- |
| 1 | Générateur | Le verset, ses mots masquables, le niveau | Il ne corrige pas |
| 2 | Validateur | La réponse attendue et ses variantes, **transmises dans la `Question`**, et la sévérité du niveau | Il ne relit pas le corpus et n'invente aucune règle |
| 3 | Progression | Les versets supports et le statut | Elle ne juge pas la réponse |
| 4 | Encouragement | L'événement et son contexte | Il ne connaît pas le texte de la réponse et n'écrit aucune phrase nouvelle |

**Règles de compatibilité** (vérifiées par le test LUM-065)
1. **Une seule source** : tous les modèles lisent le même `corpus.sqlite`, de la même version (indiquée dans le manifeste). L'application refuse de démarrer une série si les versions diffèrent.
2. **Un seul format d'échange** : la `Question` et le `ValidationResult` du paquet `domain`. Aucun modèle n'a de format propre.
3. **Toute question générée est corrigeable** : pour **chaque** question produite par le générateur, le validateur doit accepter la réponse attendue et refuser chaque distracteur.
4. **Tout résultat déclenche un retour** : pour chaque statut possible, le moteur d'encouragement trouve un message (au pire le message de secours).
5. **Des versets à compléter dans chaque série** : chaque série de découverte contient **au moins 2 questions où l'on complète un verset**, à choix aux lignes 1 à 3, en saisie libre aux lignes 4 à 10 (section 4.2).

---

## 3. Le dataset : où le télécharger et comment l'intégrer

### 3.1 Le texte biblique : Louis Segond 1910, depuis eBible.org

**Source retenue** : eBible.org, traduction **fraLSG** (Louis Segond 1910), page `https://ebible.org/details.php?id=fraLSG`. Elle est indiquée dans le **domaine public**, et la page propose des formats pour développeurs : **USFM**, USX, USFX, OSIS, module Sword.

**Procédure de téléchargement (LUM-010)**
1. Ouvrir la page fraLSG, puis cliquer sur « Show formats for developers ».
2. Télécharger l'archive **USFM**. C'est le format de travail : simple, ligne par ligne, avec une balise par chapitre (`\c`) et par verset (`\v`).
3. Télécharger aussi la page de copyright (`ebible.org/fraLSG/copyright.htm`) et l'enregistrer dans `data/source/fraLSG/LICENCE.md`, avec la date.
4. Calculer les sommes de contrôle : `sha256sum *.usfm > SHA256SUMS`.
5. Committer les fichiers bruts dans le dépôt (quelques Mo). Le build n'a ainsi **jamais besoin d'Internet** et reste reproductible.
6. Noter dans `LICENCE.md` la date de génération indiquée par eBible.org. Les fichiers sont régénérés de temps en temps : on fige une version et on ne la change que par un ticket dédié.

**Pourquoi eBible.org**
- **Pour** : statut de domaine public affiché, formats pour développeurs, source largement réutilisée (le catalogue Door43 en tire par exemple sa propre version de la Segond), mises à jour suivies.
- **Contre** : la versification et quelques corrections typographiques peuvent différer d'autres éditions de la Segond 1910. C'est pourquoi le rapport d'intégrité (LUM-015) les documente.
- **Options écartées** :
  - le module Sword de Crosswire, plus difficile à extraire ;
  - les sites de lecture en ligne (Bible Gateway, etc.), qui ne fournissent pas de fichier exploitable proprement ;
  - Wikisource (fac-similé de l'édition 1910), qui sert uniquement à **vérifier** des versets douteux, pas de source.

**Parseur USFM (LUM-011)** : un petit parseur maison suffit. Il doit savoir :
- lire `\id` (code du livre), `\c` (chapitre), `\v` (verset) ;
- concaténer les lignes de paragraphe (`\p`, `\q1`…) au verset en cours ;
- **ignorer** les notes de bas de page (`\f … \f*`) et les références croisées (`\x … \x*`) ;
- retirer les balises de mots (`\w mot|attributs\w*` donne `mot`) ;
- tout autre marqueur inconnu fait échouer le parseur, avec une erreur claire : on ne perd jamais de texte sans le savoir.

### 3.2 La notoriété des versets : références croisées OpenBible.info

**Source retenue** : OpenBible.info, laboratoire « Cross References » (`https://www.openbible.info/labs/cross-references/`). Le jeu contient environ 340 000 références croisées, téléchargeables en une archive d'environ 2 Mo, sous licence **Creative Commons Attribution (CC-BY)**. Il s'appuie sur le *Treasury of Scripture Knowledge*, enrichi de votes de la communauté.

**Utilisation** : la notoriété d'un verset est approchée par le nombre de références croisées qui pointent vers lui, pondéré par les votes, puis ramenée entre 0 et 1 par livre (LUM-025).
- **Pour** : gratuit, licence permissive, couvre toute la Bible, et les versets les plus cités sont bien ceux que les gens connaissent.
- **Contre** : les références suivent la versification anglaise (KJV). Il faut une table de correspondance pour les quelques écarts avec la Segond. L'indicateur reste approximatif, d'où les corrections manuelles par passage.
- **Obligation** : l'attribution doit figurer dans l'écran « À propos » et dans `data/source/openbible/LICENCE.md`, par exemple : « Références croisées : OpenBible.info, licence CC-BY ».

### 3.3 Les autres données

- **Lexiques** (mots vides, noms propres, titres divins) : produits par le projet, à partir du texte lui-même (LUM-020 à LUM-022).
- **Annotations B** (entités, événements, locuteurs, péricopes) : produites par le projet, en semi-automatique (LUM-031 à LUM-039). Aucune source externe n'est requise. Si vous en utilisez une, vérifiez sa licence (attention aux licences « partage à l'identique », qui s'étendraient aux données embarquées).
- **Encouragements** : rédigés et relus par l'équipe (LUM-080 à LUM-085).

### 3.4 Structure de la Bible dans Lumière

#### a) Hiérarchie

```
Bible Louis Segond 1910, canon protestant
└─ 2 Testaments : Ancien Testament (39 livres), Nouveau Testament (27 livres)
   └─ 8 catégories
      └─ 66 livres
         └─ 1 189 chapitres
            └─ environ 31 100 versets (nombre exact établi et vérifié par LUM-015)
               └─ annotations
                  ├─ palier A, automatique, sur tous les versets
                  │  (éligibilité, mots masquables, notoriété, difficulté, niveau)
                  └─ palier B, manuel, sur Marc et la Genèse au lancement, puis les autres livres (J6)
                     (personnages, lieux, locuteurs, événements, épisodes, versets sensibles)
```

| Catégorie | Testament | Livres | Nombre |
| --- | --- | --- | --- |
| Pentateuque | AT | Genèse à Deutéronome | 5 |
| Livres historiques | AT | Josué à Esther | 12 |
| Livres poétiques | AT | Job à Cantique des cantiques | 5 |
| Prophètes | AT | Ésaïe à Malachie | 17 |
| Évangiles | NT | Matthieu à Jean | 4 |
| Actes | NT | Actes | 1 |
| Épîtres | NT | Romains à Jude | 21 |
| Apocalypse | NT | Apocalypse | 1 |
| **Total** | | | **66** |

#### b) Identifiants : comment on désigne un livre, un chapitre, un verset

| Élément | Format | Exemple | Utilisé pour |
| --- | --- | --- | --- |
| Livre | Code OSIS | `Mark` | Clé de la table `books`, nom des dossiers d'annotation |
| Chapitre | `Livre.chapitre` | `Mark.4` | Clé de la table `chapters` |
| Verset | `Livre.chapitre.verset` | `Mark.4.39` | Clé de `verses`, référence dans **toutes** les annotations et dans le journal de l'utilisateur |
| Ordre numérique | `rang × 1 000 000 + chapitre × 1 000 + verset` | Marc est le livre n° 41, d'où `41004039` | Trier les versets et chercher des plages (« de Marc 4:35 à 4:41 ») avec un simple `BETWEEN` |
| Référence affichée | `Nom chapitre:verset` | « Marc 4:39 » | Interface uniquement |

**Règles** : un identifiant ne change jamais ; un identifiant supprimé n'est jamais réutilisé (`data/source/ids_retires.txt`). Le journal de l'utilisateur ne stocke **que** des identifiants de versets, jamais de texte : une correction typographique du corpus ne casse donc jamais une progression.

#### c) De la source à la base : exemple de bout en bout

**1. Dans le fichier source USFM d'eBible.org** (fichier de l'Évangile selon Marc, extrait simplifié) :
```
\id MRK
\c 4
\p
\v 39 Il se réveilla, menaça le vent, et dit à la mer: Silence! tais-toi! Et le vent cessa, et il y eut un grand calme.
```

**2. Après le parseur (LUM-011) et l'identifiant (LUM-012)** : un `RawVerse` dont l'identifiant est `Mark.4.39`, avec le texte ci-dessus.

**3. Dans `corpus.sqlite`** :

| Table | Contenu pour ce verset |
| --- | --- |
| `verses` | `id = Mark.4.39`, `ord = 41004039`, `book_id = Mark`, `chapter = 4`, `number = 39`, `text = « Il se réveilla, menaça le vent… »`, `text_norm` vide dans le corpus plein (la forme `il se reveilla menaca le vent …` est recalculée à la lecture) |
| `verse_annotations` | `eligible = 1`, `maskable_json = [{d: …, f: …, c: "autre", s: …}, …]` (un objet par mot masquable, comme « vent » ; le mot est `text[d..f]`), `notoriety = 0,8x`, `difficulty = 0,2x`, `level = 2`, `sensitive = 0` |
| `mentions` (palier B) | aucune : le verset ne cite pas de nom (« Il » désigne Jésus, ce que porte le locuteur ci-dessous) |
| `speakers` (palier B) | la parole « Silence! tais-toi! » est attribuée à `PERS:jesus` |
| `events` (palier B) | ce verset est le **verset clé** de l'événement « Jésus apaise la tempête » (séquence « Ministère en Galilée ») |
| `pericopes` (palier B) | il appartient à la péricope « La tempête apaisée » (Marc 4:35-41) |

Les valeurs suivies de « x » ne sont que des exemples. Elles sortiront du calcul.

#### d) Schéma complet de `corpus.sqlite` (lecture seule, construit par LUM-016)

```sql
-- Structure biblique
CREATE TABLE testaments (id TEXT PRIMARY KEY, nom TEXT NOT NULL);              -- 'AT', 'NT'
CREATE TABLE categories (id TEXT PRIMARY KEY, nom TEXT NOT NULL,
                         testament_id TEXT NOT NULL REFERENCES testaments(id),
                         rang INTEGER NOT NULL UNIQUE);
CREATE TABLE books (
  id TEXT PRIMARY KEY,                 -- code OSIS, ex. 'Mark'
  usfm TEXT NOT NULL UNIQUE,           -- ex. 'MRK'
  rang INTEGER NOT NULL UNIQUE,        -- 1..66
  nom_court TEXT NOT NULL,             -- 'Marc'
  nom_long TEXT NOT NULL,              -- 'Évangile selon Marc'
  forme_nominale TEXT NOT NULL,        -- 'l''Évangile selon Marc'
  forme_genitive TEXT NOT NULL,        -- 'de l''Évangile selon Marc'
  testament_id TEXT NOT NULL REFERENCES testaments(id),
  category_id TEXT NOT NULL REFERENCES categories(id),
  nb_chapitres INTEGER NOT NULL,
  nb_versets INTEGER NOT NULL,
  nb_eligibles INTEGER NOT NULL,
  nb_niveaux INTEGER NOT NULL,         -- 1..10 (ANN-ALLOC-1)
  palier_b INTEGER NOT NULL DEFAULT 0  -- 1 si les patrons du palier B sont proposés
);
CREATE TABLE chapters (id TEXT PRIMARY KEY, book_id TEXT NOT NULL REFERENCES books(id),
                       numero INTEGER NOT NULL, nb_versets INTEGER NOT NULL,
                       UNIQUE(book_id, numero));
CREATE TABLE verses (
  id TEXT PRIMARY KEY,                 -- 'Mark.4.39'
  ord INTEGER NOT NULL UNIQUE,         -- 41004039
  book_id TEXT NOT NULL REFERENCES books(id),
  chapter INTEGER NOT NULL,
  number INTEGER NOT NULL,
  text TEXT NOT NULL,                  -- texte affiché (NFC)
  text_norm TEXT NOT NULL,             -- VAL-01, ou '' si recalculé à la lecture
  UNIQUE(book_id, chapter, number)
);

-- Palier A (tous les versets)
CREATE TABLE verse_annotations (
  verse_id TEXT PRIMARY KEY REFERENCES verses(id),
  eligible INTEGER NOT NULL,           -- 0/1
  exclusion_reason TEXT,               -- 'trop_court', 'genealogie', 'derogation', …
  maskable_json TEXT NOT NULL,         -- [{d, f, c, s}] : début, fin (inclus), catégorie, score ; voir LUM-016
  notoriety REAL NOT NULL,             -- 0..1
  difficulty REAL NOT NULL,            -- 0..1
  level INTEGER,                       -- niveau alloué, NULL si non éligible
  sensitive INTEGER NOT NULL DEFAULT 0 -- 1 = sensible hors contexte (palier B)
);
CREATE TABLE level_allocation (book_id TEXT NOT NULL REFERENCES books(id), level INTEGER NOT NULL,
                               grid_row INTEGER NOT NULL, nb_versets INTEGER NOT NULL,
                               PRIMARY KEY(book_id, level));
CREATE TABLE proper_names (forme_norm TEXT PRIMARY KEY, canonique TEXT NOT NULL, type TEXT NOT NULL);

-- Palier B (Marc et Genèse au lancement, autres livres au jalon J6)
CREATE TABLE entities (id TEXT PRIMARY KEY, type TEXT NOT NULL,   -- 'PERS:jean-baptiste'
                       nom_affiche TEXT NOT NULL, description TEXT);
CREATE TABLE mentions (verse_id TEXT NOT NULL REFERENCES verses(id), debut INTEGER NOT NULL,
                       fin INTEGER NOT NULL, forme TEXT NOT NULL,
                       entity_id TEXT NOT NULL REFERENCES entities(id),
                       PRIMARY KEY(verse_id, debut));
CREATE TABLE speakers (verse_id TEXT NOT NULL REFERENCES verses(id), debut INTEGER NOT NULL,
                       fin INTEGER NOT NULL, entity_id TEXT NOT NULL REFERENCES entities(id),
                       PRIMARY KEY(verse_id, debut));
CREATE TABLE events (id TEXT PRIMARY KEY, book_id TEXT NOT NULL REFERENCES books(id),
                     sequence TEXT NOT NULL, rang INTEGER NOT NULL, libelle TEXT NOT NULL,
                     key_verse_id TEXT NOT NULL REFERENCES verses(id),
                     UNIQUE(book_id, sequence, rang));
CREATE TABLE event_verses (event_id TEXT NOT NULL REFERENCES events(id),
                           verse_id TEXT NOT NULL REFERENCES verses(id),
                           PRIMARY KEY(event_id, verse_id));
CREATE TABLE pericopes (id TEXT PRIMARY KEY, book_id TEXT NOT NULL REFERENCES books(id),
                        titre TEXT NOT NULL, first_ord INTEGER NOT NULL, last_ord INTEGER NOT NULL);

-- Encouragements (banque relue, LUM-081)
CREATE TABLE encouragements (id TEXT PRIMARY KEY, evenement TEXT NOT NULL,
                             conditions_json TEXT NOT NULL, texte TEXT NOT NULL);

-- Métadonnées
CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
  -- corpus_version, allocation_version, source_sha256, generated_from, attribution_openbible

-- Index utiles au générateur
CREATE INDEX idx_verses_book_chapter ON verses(book_id, chapter);
CREATE INDEX idx_annot_level ON verse_annotations(level, eligible);
CREATE INDEX idx_mentions_entity ON mentions(entity_id);
CREATE INDEX idx_events_book_seq ON events(book_id, sequence, rang);
```

#### e) Schéma de `user.sqlite` (progression, géré par Drift, LUM-091 et LUM-092)

```sql
CREATE TABLE events (
  event_id TEXT PRIMARY KEY,           -- UUID v4
  type TEXT NOT NULL,                  -- 'answer', 'series', 'milestone', 'encouragement', 'book_reset'
  profile_id TEXT NOT NULL,
  device_id TEXT NOT NULL,
  occurred_at TEXT NOT NULL,           -- ISO 8601 UTC
  book_id TEXT,                        -- pour filtrer vite par livre
  payload TEXT NOT NULL                -- JSON de l'événement (versets supports, statut, empreinte…)
);
CREATE INDEX idx_events_book ON events(book_id, occurred_at);
CREATE TABLE series_en_cours (series_id TEXT PRIMARY KEY, book_id TEXT NOT NULL,
                              level INTEGER NOT NULL, kind TEXT NOT NULL,
                              series_json TEXT NOT NULL);   -- série complète, pour la reprise (PROG-10)
CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
-- Les projections (versets vus, pourcentages, Leitner) sont recalculées depuis `events`.
-- Elles peuvent être mises en cache dans des tables dédiées, toujours supprimables sans perte.
```

#### f) Liste complète des 66 livres

Les nombres de chapitres sont ceux de la Segond 1910. Le build les vérifie (LUM-015) et échoue en cas d'écart. Joël a 3 chapitres et Malachie 4 dans la Segond, alors que le texte hébreu en compte respectivement 4 et 3. Ces différences de versification sont normales.

| Rang | Testament | Catégorie | Livre | Code OSIS | Code USFM | Chapitres |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | AT | Pentateuque | Genèse | `Gen` | `GEN` | 50 |
| 2 | AT | Pentateuque | Exode | `Exod` | `EXO` | 40 |
| 3 | AT | Pentateuque | Lévitique | `Lev` | `LEV` | 27 |
| 4 | AT | Pentateuque | Nombres | `Num` | `NUM` | 36 |
| 5 | AT | Pentateuque | Deutéronome | `Deut` | `DEU` | 34 |
| 6 | AT | Livres historiques | Josué | `Josh` | `JOS` | 24 |
| 7 | AT | Livres historiques | Juges | `Judg` | `JDG` | 21 |
| 8 | AT | Livres historiques | Ruth | `Ruth` | `RUT` | 4 |
| 9 | AT | Livres historiques | 1 Samuel | `1Sam` | `1SA` | 31 |
| 10 | AT | Livres historiques | 2 Samuel | `2Sam` | `2SA` | 24 |
| 11 | AT | Livres historiques | 1 Rois | `1Kgs` | `1KI` | 22 |
| 12 | AT | Livres historiques | 2 Rois | `2Kgs` | `2KI` | 25 |
| 13 | AT | Livres historiques | 1 Chroniques | `1Chr` | `1CH` | 29 |
| 14 | AT | Livres historiques | 2 Chroniques | `2Chr` | `2CH` | 36 |
| 15 | AT | Livres historiques | Esdras | `Ezra` | `EZR` | 10 |
| 16 | AT | Livres historiques | Néhémie | `Neh` | `NEH` | 13 |
| 17 | AT | Livres historiques | Esther | `Esth` | `EST` | 10 |
| 18 | AT | Livres poétiques | Job | `Job` | `JOB` | 42 |
| 19 | AT | Livres poétiques | Psaumes | `Ps` | `PSA` | 150 |
| 20 | AT | Livres poétiques | Proverbes | `Prov` | `PRO` | 31 |
| 21 | AT | Livres poétiques | Ecclésiaste | `Eccl` | `ECC` | 12 |
| 22 | AT | Livres poétiques | Cantique des cantiques | `Song` | `SNG` | 8 |
| 23 | AT | Prophètes | Ésaïe | `Isa` | `ISA` | 66 |
| 24 | AT | Prophètes | Jérémie | `Jer` | `JER` | 52 |
| 25 | AT | Prophètes | Lamentations | `Lam` | `LAM` | 5 |
| 26 | AT | Prophètes | Ézéchiel | `Ezek` | `EZK` | 48 |
| 27 | AT | Prophètes | Daniel | `Dan` | `DAN` | 12 |
| 28 | AT | Prophètes | Osée | `Hos` | `HOS` | 14 |
| 29 | AT | Prophètes | Joël | `Joel` | `JOL` | 3 |
| 30 | AT | Prophètes | Amos | `Amos` | `AMO` | 9 |
| 31 | AT | Prophètes | Abdias | `Obad` | `OBA` | 1 |
| 32 | AT | Prophètes | Jonas | `Jonah` | `JON` | 4 |
| 33 | AT | Prophètes | Michée | `Mic` | `MIC` | 7 |
| 34 | AT | Prophètes | Nahum | `Nah` | `NAM` | 3 |
| 35 | AT | Prophètes | Habakuk | `Hab` | `HAB` | 3 |
| 36 | AT | Prophètes | Sophonie | `Zeph` | `ZEP` | 3 |
| 37 | AT | Prophètes | Aggée | `Hag` | `HAG` | 2 |
| 38 | AT | Prophètes | Zacharie | `Zech` | `ZEC` | 14 |
| 39 | AT | Prophètes | Malachie | `Mal` | `MAL` | 4 |
| 40 | NT | Évangiles | Matthieu | `Matt` | `MAT` | 28 |
| 41 | NT | Évangiles | Marc | `Mark` | `MRK` | 16 |
| 42 | NT | Évangiles | Luc | `Luke` | `LUK` | 24 |
| 43 | NT | Évangiles | Jean | `John` | `JHN` | 21 |
| 44 | NT | Actes | Actes | `Acts` | `ACT` | 28 |
| 45 | NT | Épîtres | Romains | `Rom` | `ROM` | 16 |
| 46 | NT | Épîtres | 1 Corinthiens | `1Cor` | `1CO` | 16 |
| 47 | NT | Épîtres | 2 Corinthiens | `2Cor` | `2CO` | 13 |
| 48 | NT | Épîtres | Galates | `Gal` | `GAL` | 6 |
| 49 | NT | Épîtres | Éphésiens | `Eph` | `EPH` | 6 |
| 50 | NT | Épîtres | Philippiens | `Phil` | `PHP` | 4 |
| 51 | NT | Épîtres | Colossiens | `Col` | `COL` | 4 |
| 52 | NT | Épîtres | 1 Thessaloniciens | `1Thess` | `1TH` | 5 |
| 53 | NT | Épîtres | 2 Thessaloniciens | `2Thess` | `2TH` | 3 |
| 54 | NT | Épîtres | 1 Timothée | `1Tim` | `1TI` | 6 |
| 55 | NT | Épîtres | 2 Timothée | `2Tim` | `2TI` | 4 |
| 56 | NT | Épîtres | Tite | `Titus` | `TIT` | 3 |
| 57 | NT | Épîtres | Philémon | `Phlm` | `PHM` | 1 |
| 58 | NT | Épîtres | Hébreux | `Heb` | `HEB` | 13 |
| 59 | NT | Épîtres | Jacques | `Jas` | `JAS` | 5 |
| 60 | NT | Épîtres | 1 Pierre | `1Pet` | `1PE` | 5 |
| 61 | NT | Épîtres | 2 Pierre | `2Pet` | `2PE` | 3 |
| 62 | NT | Épîtres | 1 Jean | `1John` | `1JN` | 5 |
| 63 | NT | Épîtres | 2 Jean | `2John` | `2JN` | 1 |
| 64 | NT | Épîtres | 3 Jean | `3John` | `3JN` | 1 |
| 65 | NT | Épîtres | Jude | `Jude` | `JUD` | 1 |
| 66 | NT | Apocalypse | Apocalypse | `Rev` | `REV` | 22 |

Total : 39 + 27 = 66 livres, 1 189 chapitres.

---

## 4. Règles du jeu par niveau (génération et validation)

Toutes les valeurs ci-dessous sont des **paramètres** stockés dans `packages/domain/lib/config/parametres.dart` et documentés dans `docs/parametres.md`. Elles seront calibrées après J1.

### 4.1 Nombre de niveaux par livre

`nbNiveaux = clamp(floor(versets_éligibles / 30), 1, 10)`, puis on répartit les versets éligibles, triés du plus facile au plus difficile, en tranches égales. Exemples : Genèse et Marc ont 10 niveaux, Ruth 2, 2 Jean un seul. Le niveau i d'un livre à n niveaux utilise la ligne `round(1 + (i−1)×9/(n−1))` de la grille. Un livre à un seul niveau utilise la ligne 3.

### 4.2 Grille de génération

| Ligne | Patrons (poids %) | Contexte affiché | Choix | Trous | Distracteurs | Validateur | Questions par série |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | TROU_CHOIX 50 · QUI 30 · CHAPITRE 20 | ±2 versets | 3 | 1 | Éloignés | — | 10 |
| 2 | TROU_CHOIX 60 · QUI 20 · CHAPITRE 20 | ±2 | 4 | 1 | Éloignés | — | 11 |
| 3 | TROU_CHOIX 30 · CHAPITRE 30 · EPISODE 40 | ±1 | 4 | 1 | Moyens | — | 12 |
| 4 | ORDRE 40 · TROU_LIBRE 30 · CHAPITRE 30 | ±1 | 4 | 1 | Moyens | Souple | 13 |
| 5 | VF 40 · TROU_LIBRE 30 · QUI 30 | ±1 | 4 | 1–2 | Moyens | Souple | 14 |
| 6 | TROU_LIBRE 40 · QUI 30 · VF 30 | 0 | 4 | 2 | Proches | Normal | 16 |
| 7 | CHAPITRE 30 · EPISODE 30 · VF 40 | 0 | 5 | 2 | Voisins | Normal | 17 |
| 8 | TROU_LIBRE 50 · ORDRE 25 · QUI 25 | 0 | 5 | 2–3 | Voisins | Normal | 18 |
| 9 | TROU_LIBRE 40 · VF 30 · CHAPITRE 30 | 0 | 5 | 3 | Très proches | Strict | 19 |
| 10 | Les 7 patrons à poids égaux | 0 | 5 | 3 | Très proches | Strict | 20 |

**Versets à compléter garantis** : chaque série de découverte contient **au moins 2 questions où l'on complète un verset** (`TROU_CHOIX` aux lignes 1 à 3, `TROU_LIBRE` aux lignes 4 à 10), même aux lignes où la grille ne les tire pas, comme la ligne 7. Après le tirage pondéré, si la série en contient moins de 2, on remplace les dernières questions d'un autre patron par des versets à compléter. Ce patron fonctionne sur tous les livres (palier A).

**Redistribution** : quand un patron n'est pas disponible (livre sans palier B, ou plus assez de versets candidats), son poids est réparti proportionnellement entre les patrons restants de la ligne. Par exemple, la ligne 1 sans palier B devient TROU_CHOIX 71 % et CHAPITRE 29 %.

**Livres courts** : si le pool ne permet pas la longueur prévue, la série est raccourcie jusqu'à 10 questions au minimum (5 pour un livre à un seul niveau). En dessous, le niveau est épuisé.

### 4.3 Ce que veut dire « éloigné », « proche », etc., pour chaque patron

| Patron | Éloignés | Moyens | Proches | Voisins | Très proches |
| --- | --- | --- | --- | --- | --- |
| TROU_CHOIX (mots proposés) | Même catégorie, n'importe où dans le livre | Même catégorie, chapitre ±3 | Même chapitre | Même péricope (±5 versets sans palier B) | Même péricope **et** distance d'édition ≤ 3 ou même initiale |
| CHAPITRE | Écart ≥ 5 chapitres | Écart de 2 à 4 | Écart de 1 à 3 | Écart de 1 à 2 | Chapitres adjacents |
| EPISODE | Péricopes d'autres chapitres | Chapitre ±2 | Même chapitre | Péricopes à ±2 | Péricopes adjacentes |
| QUI | Toute entité du même type dans le livre | Entités du chapitre ±3 | Entités du même chapitre | Entités de la même péricope | Entités présentes dans les versets de contexte |
| ORDRE | 3 événements espacés dans la séquence | 3 ou 4 événements | 4 événements | 4 événements rapprochés | 5 événements consécutifs |
| VF (entité de l'affirmation) | Entité d'un autre chapitre | Chapitre ±3 | Même chapitre | Même péricope | Même péricope et même rôle (locuteur, lieu d'action) |

Si le livre est trop petit pour respecter la proximité demandée, on prend la catégorie la plus proche possible, et le cas est consigné dans les tests.

### 4.4 Règles de correction (validateur) par sévérité

Le validateur ne sert qu'à TROU_LIBRE. Les autres patrons se corrigent par comparaison exacte.

| Règle | Souple (lignes 4–5) | Normal (lignes 6–8) | Strict (lignes 9–10) |
| --- | --- | --- | --- |
| Fautes tolérées, mot de 4 lettres ou moins | 0 | 0 | 0 |
| Fautes tolérées, mot de 5 à 8 lettres | 1 | 1 | 0 |
| Fautes tolérées, mot de 9 lettres ou plus | 2 | 1 | 1 |
| Noms propres | 1 au maximum, et refus si la saisie est au moins aussi proche d'un autre nom du lexique (Abram/Abraham, Saül/Saul, Marie/Marthe) | idem | idem |
| Ordre des mots dans un trou de plusieurs mots | Ignoré | Exigé | Exigé |
| Accents, majuscules, ponctuation, apostrophes | Ignorés à toutes les sévérités | | |
| Négation ajoutée ou absente | Refus à toutes les sévérités | | |

Une « faute » se mesure avec la distance de Damerau-Levenshtein (lettre en trop, en moins, remplacée, ou deux lettres inversées).

**Statut d'une question à trous** : tous les trous justes = **juste** ; sinon **faux** (D24). Le retour montre quels trous étaient justes.

### 4.5 Validation des séries et ouverture des niveaux

| Lignes de grille | Seuil de validation d'une série | Séries validées pour ouvrir le niveau suivant | Raison |
| --- | --- | --- | --- |
| 1 à 3 | **60 %** | 2 | On découvre le livre : on encourage plus qu'on ne filtre. |
| 4 à 6 | **70 %** | 2 | Les patrons plus exigeants (ordre, vrai/faux, saisie libre) apparaissent. |
| 7 à 10 | **75 %** | 2 | Niveaux de maîtrise. |

- **Score d'une série** : juste = 1 point, faux = 0, divisé par le nombre de questions (D24).
- **Série validée** : toutes les questions ont reçu une réponse et le score atteint le seuil.
- **Ouverture** : le niveau 1 est ouvert dès qu'on choisit le livre. Le niveau N+1 s'ouvre après 2 séries validées au niveau N, **ou** quand le niveau N est épuisé, pour qu'un utilisateur ne reste jamais bloqué.
- **Rejeu** : après une série, validée ou non, on peut en relancer une autre du même niveau. Elle porte sur de **nouveaux** versets.
- **Révision** : chaque verset raté entre dans la file Leitner (boîtes 1 à 5, échéances à 1, 3, 7, 14 et 30 jours). Une série de révision est proposée dès que 5 versets sont dus dans un livre. Elle ne change ni le pourcentage ni l'ouverture des niveaux.
- **Pourcentage d'étude** : versets éligibles vus ÷ versets éligibles du livre, arrondi à l'inférieur. Un message spécial s'affiche une seule fois à 10, 25, 50, 75 et 100 %.

**Pour et contre de ces seuils**
- **Pour** : la progression est rapide au début, ce qui motive ; l'exigence monte avec les patrons ; l'ouverture par épuisement évite les blocages.
- **Contre** : 60 % peut sembler laxiste à des connaisseurs. C'est pourquoi les seuils sont des paramètres, à ajuster d'après les retours de la bêta (Q7).

### 4.6 Comment fonctionnent les encouragements

**Le principe** : après chaque moment important, l'application adresse un court message à l'utilisateur, comme le ferait un accompagnateur bienveillant. Le message dépend de **ce qui vient de se passer** (réussite, erreur, palier…) et du **contexte** (score, niveau, livre, absence). **Aucune phrase n'est inventée** : chaque message affiché figure, mot pour mot, dans une liste relue par l'équipe (règle PR-3).

#### a) Quand un message apparaît

| Événement | Moment et endroit | Longueur | Exemple de message (à rédiger et relire en LUM-084) |
| --- | --- | --- | --- |
| Question réussie | Sous la correction, après chaque question | 60 caractères au plus | « Juste ! Vous connaissez bien ce passage. » |
| Question ratée | Sous la correction | 60 au plus | « Ce n'est pas grave : ce verset reviendra dans vos révisions. » |
| Série validée | Écran de bilan | 140 au plus | « Série validée avec {score}/{total}. Vous avancez bien dans {livre.formeNominale} ! » |
| Série non validée | Écran de bilan | 140 au plus | « {score}/{total} cette fois. Les versets manqués vous attendent en révision. » |
| Niveau ouvert | Écran de bilan | 140 au plus | « Le niveau {niveau} est ouvert : les questions deviennent plus précises. » |
| Niveau terminé | Écran de bilan | 140 au plus | « Vous avez parcouru tous les versets de ce niveau. » |
| Palier de couverture (10, 25, 50, 75, 100 %) | Écran de bilan, mis en avant | 140 au plus | « Vous avez étudié {pourcentage} % {livre.formeGenitive}. » |
| Révision terminée | Bilan de la révision | 140 au plus | « Révision terminée : chaque verset revu se grave un peu plus. » |
| Retour après une absence (7 jours ou plus) | Écran d'accueil | 140 au plus | « Heureux de vous revoir ! {revisionsDues} versets vous attendent en révision. » |

**Plusieurs événements en même temps** (par exemple, une fin de série qui franchit un palier et ouvre un niveau) : on affiche **2 messages au plus**, dans cet ordre de priorité : palier, puis niveau ouvert, puis série validée ou non, puis niveau terminé. Les autres sont simplement ignorés.

#### b) Comment le message est choisi (algorithme)

1. **Contexte.** L'événement arrive avec son contexte : type, score en pourcentage, niveau, catégorie du livre, palier franchi, nombre de jours d'absence, nombre de révisions dues.
2. **Filtrage.** On garde les messages **actifs** de la banque dont l'événement correspond et dont toutes les conditions sont vraies. Par exemple, `score_min: 0.9` réserve un message aux séries presque parfaites, et `category: Évangiles` un autre aux Évangiles (clés en anglais, D24).
3. **Non-répétition.** On retire les **5 derniers** messages affichés pour ce type d'événement, lus dans le journal (`EncouragementShownEvent`).
4. **Repli.** S'il ne reste rien, on prend le **message générique** de cet événement. Il en existe toujours un.
5. **Choix.** On calcule `index = hash(eventId) mod nombre_de_messages`. Le choix est déterministe : il est donc testable, et la même situation donne le même message.
6. **Remplissage.** Les variables sont remplacées à partir de valeurs sûres : formes du livre relues en LUM-014, chiffres calculés.
7. **Affichage et trace.** Le message s'affiche, puis un `EncouragementShownEvent` est enregistré pour la non-répétition.

#### c) Les grammaires : de la variété sans texte inventé

Pour éviter les répétitions sans rédiger des centaines de phrases, un message peut être assemblé à partir de **fragments**. Exemple (`data/encouragements/grammaires.yaml`) :

```yaml
- id: series_passed_g1
  trigger: series_passed
  conditions: { score_min: 0.7 }
  slots:
    opening:     ["Bravo !", "Très bien !", "Belle série !"]
    observation: ["Vous avez obtenu {score}/{total}.", "{score} bonnes réponses sur {total}."]
    invitation:  ["Prêt pour la suite ?", "Continuez sur cette lancée."]
```

Cette grammaire produit 3 × 2 × 2 = **12 phrases possibles**, par exemple « Belle série ! {score} bonnes réponses sur {total}. Prêt pour la suite ? ». Au build, **les 12 sont générées et comparées à la liste relue** (`expansions_relues.txt`). S'il en manque une, la construction échoue (LUM-082). On a donc à la fois la variété et la garantie qu'aucune phrase non relue ne peut s'afficher. Une grammaire est limitée à 200 combinaisons, pour que la relecture reste faisable.

#### d) Exemple de message simple dans la banque

```yaml
- id: coverage_milestone_50_01
  trigger: coverage_milestone
  conditions: { milestone: 50 }
  text: "La moitié {livre.formeGenitive} est derrière vous : vous avez étudié {pourcentage} % du livre."
  reviewed_by: "Prénom Nom"
  reviewed_on: "2027-01-15"
  active: true
```

Pour la Genèse, ce message devient : « La moitié du livre de la Genèse est derrière vous : vous avez étudié 50 % du livre. » Le rendu met l'apostrophe typographique et les espaces insécables (guide éditorial).

#### e) Règles de ton (guide éditorial, LUM-080)
- Vouvoiement. Ton chaleureux et sobre. 140 caractères au plus, 60 sous une question.
- Jamais de jugement (« Vous auriez dû savoir… »), jamais de promesse spirituelle (« Dieu vous récompensera… »), jamais d'humour sur le texte biblique.
- Une citation biblique n'est permise que si c'est un **verset exact du corpus**, avec sa référence.
- Pas de référence à une Église ou à une confession particulière.

---

## 5. Déploiement

### 5.1 Android : Google Play

| Élément | Choix | Détail |
| --- | --- | --- |
| Format | **Android App Bundle (AAB)** | Format exigé par Google Play. |
| Signature | **Play App Signing** et une **clé d'envoi** à vous | Google conserve la clé de signature. Si votre clé d'envoi est perdue, elle peut être réinitialisée. La clé d'envoi est stockée dans les secrets GitHub et dans un coffre de mots de passe, **jamais dans le dépôt**. |
| Identifiant d'application | `applicationId`, par exemple `org.godschildren.lumiere` | ⚠️ **Il ne pourra plus jamais changer** après la première publication : à valider avant le premier envoi (LUM-106). |
| Versions | `versionName` en `1.0.0`, `versionCode` incrémenté automatiquement (numéro de build de l'intégration continue) | Google refuse deux envois avec le même `versionCode`. |
| Niveau d'API cible | Celui exigé par Google à la date de soumission | À vérifier dans la Play Console au moment de LUM-105. |
| Construction | `flutter build appbundle --release` dans GitHub Actions (`release.yml`), déclenchée par un tag `v*` | Construction reproductible et identique pour les deux développeurs. |
| Envoi | Manuel dans la Play Console pour la bêta. Automatisation possible plus tard. | Pour un premier lancement, le manuel est plus sûr. |
| Pistes | Interne (vous deux), puis **fermée** (bêta, quota de 12 testeurs pendant 14 jours), puis production | Voir la section 17 de la feuille de route. |

### 5.2 Web : Cloudflare Pages

| Option | Pour | Contre | Verdict |
| --- | --- | --- | --- |
| **Cloudflare Pages** | Gratuit, compatible avec un dépôt privé, **en-têtes HTTP personnalisés** (fichier `_headers`), compression automatique, CDN mondial, aperçu de chaque pull request | Un compte de plus à gérer | ✅ **Retenu** |
| GitHub Pages | Déjà dans GitHub | Gratuit seulement pour les dépôts publics d'une organisation gratuite, et **pas d'en-têtes personnalisés** : SQLite dans le navigateur fonctionnerait en mode dégradé | ❌ |
| Vercel (offre Hobby) | Simple, bons aperçus | Offre gratuite réservée aux comptes personnels et à un usage non commercial, pas aux organisations | ❌ |
| Firebase Hosting | Bon outillage Flutter | Projet Google Cloud à gérer, en-têtes plus lourds à configurer | Possible, mais pas nécessaire |

**Pourquoi les en-têtes comptent** : Drift choisit le meilleur stockage disponible dans le navigateur. Avec les en-têtes `Cross-Origin-Opener-Policy: same-origin` et `Cross-Origin-Embedder-Policy: require-corp`, il peut utiliser OPFS, un stockage rapide et fiable. Sans eux, il se rabat sur IndexedDB, plus lent.

**Construction Web** : `flutter build web --release --wasm` (avec repli automatique sur JavaScript pour les navigateurs qui ne gèrent pas WebAssembly). On y ajoute `sqlite3.wasm`, `drift_worker.js`, `corpus.sqlite` et `_headers` dans le dossier publié.

**Domaine** : le sous-domaine gratuit `*.pages.dev` suffit pour les aperçus et la bêta. **Pour le lancement, l'application Web est publiée sur votre propre nom de domaine** (décision Q9), par exemple `<domaine>` pour le site et `api.<domaine>` pour le serveur à partir de J5. L'achat et le branchement font l'objet du ticket LUM-108.

**Mises à jour** : chaque fusion dans `main` déploie l'environnement de prévisualisation, et chaque tag `v*` déploie la production. Le corpus change de nom de fichier avec sa version (`corpus-1.2.0.sqlite`), pour que le navigateur ne garde jamais un ancien corpus en cache.

### 5.3 Coûts

Google Play : 25 $ une seule fois. Cloudflare Pages : 0 €. Sentry, offre Developer : 0 € (un seul utilisateur, 5 000 erreurs par mois ; l'offre Team coûte 26 $ par mois si un jour il en faut plus). Nom de domaine : environ 10 € par an, obligatoire dès le lancement (LUM-108). Apple : 0 € (pas d'application iPhone). Total obligatoire : **25 $ une seule fois, puis environ 10 € par an** pour le nom de domaine.

**À partir de J5** : Oracle Cloud Always Free, 0 € par mois si l'on reste dans les limites gratuites (une carte bancaire est demandée à l'inscription, et une alerte budgétaire est obligatoire, LUM-141). Le **nom de domaine devient nécessaire** pour l'adresse HTTPS de l'API (par exemple `api.<domaine>`), soit environ 10 € par an.

### 5.4 Serveur (à partir du jalon J5)

Le serveur tourne sur une instance Oracle Cloud A1 (ARM64, région UE), en conteneurs Docker : Caddy pour le HTTPS automatique, l'API Dart et PostgreSQL. Il est déployé par GitHub Actions sur un tag `server-v*`. La création de la machine est détaillée dans LUM-141, le déploiement dans LUM-148, les sauvegardes et la surveillance dans LUM-149.

---

## 6. Stratégie de tests

| Niveau | Outil | Où | Commande | Quand |
| --- | --- | --- | --- | --- |
| Unitaires du domaine | `package:test` | `packages/domain/test/` | `dart test` | Chaque pull request |
| Serveur (à partir de J5) | `package:test` avec un vrai PostgreSQL (*service container* GitHub Actions) | `apps/server/test/` | `dart test apps/server` | Chaque pull request qui touche `apps/server` |
| Synchronisation de bout en bout (à partir de J5) | `integration_test` contre l'API lancée en local avec Docker | `apps/mobile/integration_test/sync_*` | `docker compose -f apps/server/docker-compose.dev.yml up -d`, puis `flutter test integration_test/sync_bout_en_bout_test.dart` | Avant chaque tag `server-v*` |
| Propriétés (déterminisme, ordre des événements) | `glados` | `packages/domain/test/proprietes/` | `dart test -t proprietes` | Chaque pull request |
| Déterminisme entre plateformes | `package:test` sur la VM et dans Chrome | `packages/domain/test/determinisme/` | `dart test -p vm,chrome -t determinisme` | Chaque pull request |
| Références du générateur (golden) | Fichiers JSON de référence | `packages/domain/test/golden/` | `dart test -t golden` | Chaque pull request |
| Outils du corpus | `package:test` | `packages/corpus_tools/test/` | `dart test` | Chaque pull request |
| Construction du corpus | CLI | — | `dart run corpus_tools build --check` | Chaque pull request qui touche `data/` |
| Widgets | `flutter_test` | `apps/mobile/test/` | `flutter test` | Chaque pull request |
| Widgets sur le Web | `flutter_test` | idem | `flutter test --platform chrome` | Chaque pull request |
| Intégration Android | `integration_test` | `apps/mobile/integration_test/` | `flutter test integration_test -d <émulateur>` | Chaque nuit et avant chaque tag |
| Intégration Web | `integration_test` et `chromedriver` | idem | `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/<fichier> -d chrome` | Avant chaque tag |
| Relecture humaine | Grilles CSV | `docs/relectures/` | — | Tickets `contenu` |

**Règle** : chaque ticket nomme ses fichiers de test. Un ticket n'est terminé que si ses tests **et ceux des tickets dont il dépend** passent dans l'intégration continue.

---

## 7. Graphe des dépendances et chemin critique

```mermaid
flowchart TD
  L001[001 Licence] --> L010[010 Dataset]
  L004[004 Monorepo/CI] --> L010
  L007[007 Environnement] --> L090
  L007 --> L004
  L010 --> L011[011 Parseur USFM] --> L012[012 Identifiants] --> L013[013 Normalisation]
  L012 --> L014[014 Métadonnées] & L015[015 Intégrité]
  L013 --> L020[020 Mots vides] & L021[021 Noms propres] --> L022[022 Relecture lexique]
  L020 & L022 --> L023[023 Éligibilité] --> L024[024 Mots masquables]
  L023 --> L025[025 Notoriété] --> L026[026 Difficulté] --> L027[027 Allocation]
  L014 & L024 & L027 --> L016[016 corpus.sqlite]
  L012 --> L030[030 Format annot.] --> L031[031 Pré-annot. entités] --> L033[033 Marc entités]
  L030 --> L032[032 Pré-annot. locuteurs/péricopes] --> L034[034 Marc locuteurs] & L036[036 Marc péricopes]
  L030 --> L035[035 Marc événements]
  L004 --> L040[040 Modèles] --> L041[041 Accès corpus] & L042[042 Graine/empreinte] & L060[060 Normalisation saisie] & L070[070 Journal]
  L016 --> L041
  L040 --> L008[008 Mini-corpus provisoire] --> L071 & L072 & L091 & L092
  L016 --> L094
  L041 & L042 & L024 --> L043[043 TROU_CHOIX] --> L044[044 TROU_LIBRE]
  L041 & L042 --> L045[045 CHAPITRE]
  L045 & L036 --> L046[046 EPISODE]
  L043 & L033 & L034 --> L047[047 QUI] --> L049[049 VF]
  L042 & L035 --> L048[048 ORDRE]
  L027 & L043 & L045 --> L050[050 Série découverte]
  L060 --> L061[061 Distance] --> L062[062 Noms propres] & L063[063 Trous/garde-fous]
  L070 --> L071[071 Projections] --> L072[072 Niveaux] & L073[073 Leitner]
  L050 & L073 --> L051[051 Série révision]
  L090[090 Squelette] --> L091[091 Données Android] & L092[092 Données Web]
  L091 & L092 & L050 --> L093[093 Hors fil]
  L090 & L040 --> L097[097 Écran question] --> L098[098 Retour/bilan]
  L093 & L098 & L063 & L072 & L051 & L046 & L048 & L049 --> L094{{094 Tranche verticale Marc J1}}
```

**Chemin critique jusqu'à J1** : 001 → 010 → 011 → 012 → 013 → 020/021 → 022 → 023 → 024 → 027 → 016 → 041 → 043 → 050 → 093 → 094.

**Chemin jusqu'à J5 (comptes)** : 140 et 142 → 143 → 144 → 145 → 146 → 147, en parallèle de 141 → 148, puis 149. LUM-140 (faisabilité de la connexion sur le Web) se fait **en premier**, car c'est le principal risque technique de J5.
Les annotations de Marc (033 à 036) se font **en parallèle**. Elles sont nécessaires aux patrons B, mais pas aux patrons A.

---

## 8. Tickets

### LUM-000 · Présentation du projet : à lire avant tout le reste
**Dev A et Dev B · S · Priorité P0 · J1** · `decision` `epic`
**Dépend de** : — · **Bloque** : tous les tickets
**Pourquoi P0** : deux personnes qui n'ont pas la même idée du but construisent deux applications différentes. Ce ticket fixe une vision commune avant la première ligne de code. Épinglez-le en tête du projet GitHub.

#### 1. Ce que nous construisons
**Lumière** est une application gratuite, en français, qui fait parcourir **toute la Bible** (les 66 livres, de la Genèse à l'Apocalypse) sous forme de quiz, livre par livre et niveau par niveau. Elle fonctionne sur **Android** et dans un **navigateur Web**, y compris sur iPhone.

#### 2. Pourquoi
- **Fiabilité.** Aucune question n'est inventée par une IA : chacune est fabriquée par des règles, à partir du texte exact de la Bible Louis Segond 1910. Un chrétien peut faire confiance à ce qu'il lit.
- **Étude réelle.** L'utilisateur voit quelle part de chaque livre il a vraiment étudiée (« Vous avez étudié 25 % de l'Évangile selon Marc »).
- **Apprentissage.** Les versets ratés reviennent en révision quelques jours plus tard, jusqu'à ce qu'ils soient acquis.
- **Gratuité.** Pas de publicité, pas d'abonnement. Les coûts de fonctionnement sont proches de zéro.

#### 3. Ce que vit l'utilisateur
1. Il ouvre Lumière et choisit un livre, par exemple Marc.
2. Il joue une série de 10 à 20 questions : un mot manquant dans un verset, le chapitre d'un verset, qui a dit une phrase, l'ordre d'événements, vrai ou faux.
3. Après chaque réponse, il voit la correction et le verset complet. En fin de série, il voit son score, son pourcentage d'étude du livre et un message d'encouragement relu par l'équipe.
4. En réussissant ses séries, il ouvre les niveaux suivants (jusqu'à 10 par livre), de plus en plus exigeants.
5. Les versets ratés lui sont reproposés en révision : le lendemain, puis à 3, 7, 14 et 30 jours.
6. À partir du jalon J5, il peut se connecter avec son compte Google pour retrouver sa progression sur son téléphone et sur le Web.
7. À partir du jalon J7, s'il est connecté, il peut ouvrir une partie à 2, 3 ou 4 joueurs. Tout le monde répond aux mêmes questions. Chacun voit son score, puis le gagnant. Entre les questions, ils peuvent s'écrire et se parler. À la fin, ils peuvent devenir camarades.

#### 4. Principes qu'on ne négocie pas
- Aucun modèle d'IA ne rédige de question, de correction ou de message.
- Aucune question n'est écrite à la main. En revanche, les **données** sur le texte (qui est qui, qui parle, l'ordre des événements) sont vérifiées à la main.
- Tout texte affiché a été relu : un verset exact, une question construite par une règle testée, ou un message validé.
- Le cœur du jeu est écrit en Dart pur et testé sans interface.
- Une même graine produit toujours la même question, sur Android comme sur le Web.
- Le coût de fonctionnement visé est de 0 € par mois, hors nom de domaine.

#### 5. Ce qui est dans le projet
- Les 66 livres, jouables dès le lancement (questions automatiques). Les questions enrichies (personnages, paroles, ordre des événements) sont d'abord disponibles sur Marc et la Genèse, puis livre après livre (J6).
- Android (Google Play) et le Web (Cloudflare Pages).
- La révision espacée, le pourcentage d'étude, les encouragements.
- Les rapports de plantage, sans donnée personnelle.
- La sauvegarde manuelle (export et import), puis des comptes facultatifs avec synchronisation (J5).
- À partir du jalon J7, une partie entre 2, 3 ou 4 comptes connectés (LUM-150). Le jeu en solo reste possible sans compte.

**Ce qui n'est pas prévu** : l'application iPhone native, l'IA, la publicité. Les raisons sont données en fin de section 8.

#### 6. Comment c'est construit (résumé)
| Partie | Rôle | Technologie |
| --- | --- | --- |
| Corpus | Transformer la Bible téléchargée (eBible.org) et nos annotations en une base `corpus.sqlite` | CLI Dart `corpus_tools` |
| Cœur métier | Générer les questions, corriger, calculer la progression, choisir les encouragements | Paquet Dart pur `domain` |
| Application | Écrans, stockage local de la progression | Flutter, Riverpod, go_router, Drift (SQLite) |
| Serveur (J5, puis J7) | Comptes Google, synchronisation de la progression. À J7 : salons, scores, discussion, camarades | Dart (Shelf), PostgreSQL, Oracle Cloud, WebSocket. La voix passe en direct entre les téléphones (WebRTC), le serveur ne fait que les mettre en relation |
| Hébergement | Publication | Google Play, Cloudflare Pages, Oracle Cloud |

Le cœur métier repose sur **cinq algorithmes écrits par nous** : le générateur de questions, le validateur de réponses, le moteur de progression, le moteur d'encouragement et le pré-annotateur. Leur type et leurs raisons sont donnés en section 2.4, et le fonctionnement des encouragements en section 4.6. Le détail technique complet est dans les sections 2 à 6 de ce document.

#### 7. Où nous allons : les jalons
| Jalon | Ce qu'on peut montrer à la fin |
| --- | --- |
| **J1 – Tranche verticale Marc** | On joue à Marc de bout en bout, sur un téléphone et dans un navigateur, avec les 7 types de questions et la révision. |
| **J2 – Contenu complet** | Les 66 livres sont jouables, tous les écrans existent, le contenu est relu. |
| **J3 – Bêta** | De vrais testeurs jouent pendant 14 jours. Leurs retours sont traités. |
| **J4 – Lancement public** | Lumière est sur Google Play et sur le Web. |
| **J5 – Comptes et synchronisation** | On se connecte avec Google, et la progression suit d'un appareil à l'autre. |
| **J6 – Enrichissement** | Chaque mise à jour ajoute les questions enrichies d'un nouveau livre. |
| **J7 – Jeu entre joueurs** | Deux, trois ou quatre comptes jouent la même série. Chacun a son score, un classement désigne le gagnant, ils peuvent s'écrire, se parler, et devenir camarades. |

**Critères de réussite du projet**
- Moins de 2 % de questions fausses ou ambiguës dans les relectures (LUM-110).
- Aucune perte de progression signalée.
- Un fonctionnement fluide sur un téléphone Android d'entrée de gamme.
- 0 € de coût mensuel, hors nom de domaine.

#### 8. Organisation du binôme
- **Dev A (Elie224)** : corpus, pré-annotateur des entités, générateur, puis le serveur (J5).
- **Dev B (Djo145)** : application Android et Web, progression, encouragements, validateur, métadonnées des livres, pré-annotateur des locuteurs, déploiement, puis la synchronisation côté application (J5).
- **Relecteurs** : vous deux, plus des personnes de confiance (paroisse, groupe d'étude biblique), pour les lexiques, les annotations, les questions et les messages.
- **Rythme conseillé** :
  - des itérations de 2 semaines ;
  - un point de 30 minutes en début d'itération pour choisir les tickets « Ready » ;
  - une démonstration de 15 minutes en fin d'itération, sur un vrai téléphone ;
  - chaque pull request relue par l'autre développeur dans les 24 heures.

#### 9. Comment réaliser un ticket, pas à pas
1. **Choisir** un ticket « Ready » (dépendances terminées) de l'itération, en commençant par les P0. Se l'assigner et le passer en « In progress ».
2. **Lire** le ticket en entier, ainsi que les exigences citées dans « Références » (feuille de route v2) et les sections concernées de ce document. Poser les questions **en commentaire du ticket**, pas à l'oral, pour garder une trace.
3. **Créer la branche** `lum-<numéro>-<mot-clé>`.
4. **Écrire d'abord les tests** listés dans « Tests de validation ». Ils doivent échouer.
5. **Coder** jusqu'à ce que ces tests passent, puis lancer **tous** les tests du paquet : ceux des tickets précédents ne doivent pas casser.
6. **Cocher** les critères d'acceptation un par un, dans le ticket.
7. **Ouvrir la pull request** avec « Closes #<numéro> », une description de ce qui a été fait et, pour l'interface, une capture d'écran. Vérifier que l'intégration continue est verte.
8. **Faire relire** par l'autre développeur. Corriger, puis fusionner.
9. **Passer** le ticket en « Done », puis vérifier quels tickets il débloquait et les passer en « Ready ».

Si un ticket se révèle plus gros que prévu (plus de 3 jours), on le **découpe** en sous-tickets au lieu de le laisser traîner. Si une décision du document semble fausse en cours de route, on ouvre un ticket `decision` : on ne la change jamais en silence.

#### 10. Documents de référence
- *Feuille de route Quiz Biblique v2* : les exigences (`CORP-…`, `GEN-…`, `PROG-…`).
- Ce document : l'architecture, les règles du jeu, le déploiement et tous les tickets.
- `docs/decisions/` : les décisions prises.
- `docs/parametres.md` : toutes les valeurs réglables.

**Critères d'acceptation**
- [ ] Les deux développeurs ont lu ce ticket et les sections 0 à 7 de ce document.
- [ ] Les questions éventuelles sont posées en commentaire, et toutes ont une réponse.
- [ ] Le ticket est épinglé en tête du projet GitHub.

**Tests de validation** : chacun explique à l'autre, en 5 minutes, le parcours d'une question, de la génération à l'affichage du pourcentage.

---

### E0 — Cadrage et mise en place `epic` `decision` `infra`

#### LUM-001 · Fiche de licence du texte Segond 1910
**Dev A · S · Priorité P0 · J1** · `decision` `corpus`
**Dépend de** : — · **Bloque** : LUM-010, LUM-102
**Pourquoi P0** : c'est la seule chose qui pourrait faire retirer l'application des boutiques (risque R3). Tout le reste repose sur ce texte : on le sécurise avant d'écrire une ligne de code.
**Objectif** : prouver, document à l'appui, que l'édition numérique utilisée est libre de droits.
**Travail à faire** :
1. Ouvrir `https://ebible.org/details.php?id=fraLSG` et la page de copyright de fraLSG.
2. Rédiger `data/source/fraLSG/LICENCE.md` : nom de l'édition, URL, date de consultation, date de génération des fichiers indiquée par eBible.org, mention « domaine public », captures d'écran des deux pages en annexe (`docs/preuves/`).
3. Vérifier la mention à afficher dans l'application (s'il y en a une) et la noter pour LUM-102.

**Critères d'acceptation**
- [ ] `LICENCE.md` est complet, et les captures d'écran sont dans `docs/preuves/`.
- [ ] La mention à afficher est connue et notée dans LUM-102.
- [ ] Les deux développeurs ont relu et validé.

**Tests de validation** : relecture humaine (pas de test automatique).
**Références** : CORP-01, R3

#### LUM-002 · Registre des décisions
**Dev A et Dev B · S · Priorité P1 · J1** · `decision`
**Dépend de** : — · **Bloque** : —
**Pourquoi P1** : ce registre ne bloque pas le code, mais il évite de rediscuter les mêmes choix dans trois mois, et il aide un nouveau contributeur à comprendre le projet.
**Travail à faire** :
1. Créer `docs/decisions/` avec un fichier par décision : `D01-hors-ligne-sans-compte.md`, etc.
2. Chaque fichier contient le contexte, la décision, les options écartées, les conséquences et un statut.
3. Ajouter les décisions D14 « Android et Web, pas d'application iPhone native », D15 « aucun modèle d'IA ni de ML : nos propres algorithmes (section 2.4) », D16 « hébergement Web sur Cloudflare Pages », D17 « compte Google Play personnel », D20 « pas de versions : un seul plan en jalons J1 à J6 » et D21 « comptes Google et synchronisation au jalon J5 ». Les décisions D18 (identifiant d'application), D19 (connexion sur le Web) et D22 (nom de domaine) seront écrites par LUM-106, LUM-140 et LUM-108. Les décisions D1 à D22 sont résumées dans la section 2 de la feuille de route (D7 y est marquée « remplacée par D15 »).

**Critères d'acceptation**
- [ ] Les décisions D1 à D17, D20 et D21 sont présentes, chacune avec son statut (acceptée ou remplacée).

**Tests de validation** : relecture croisée entre les deux développeurs.
**Références** : section 2 de la feuille de route

#### LUM-003 · Trancher les questions ouvertes restantes
**Dev A et Dev B · S · Priorité P0 · J1** · `decision`
**Dépend de** : — · **Bloque** : LUM-025 (Q3), LUM-053 et LUM-112 (Q6, appareils de référence), LUM-114 (Q1), LUM-106 (Q4), LUM-108 (Q9), LUM-005 (Q5), LUM-107 (Q1)
**Pourquoi P0** : chacune de ces réponses conditionne un ticket technique. Les laisser ouvertes revient à bloquer ces tickets plus tard.
**Ce qui est déjà tranché** :
- **Q5** : compte Google Play **personnel**. Conséquence : le test fermé de 12 testeurs inscrits pendant 14 jours de suite est obligatoire (E10).
- **Q4** : le nom est **Lumière**.
- **Q3** : la notoriété viendra des références croisées OpenBible.info (CC-BY), sous réserve de la relecture de leur licence dans LUM-025.
- **Q1** : **oui aux rapports de plantage**, avec Sentry, sur Android et sur le Web (LUM-107). Le bouton « Signaler un problème » est conservé en plus.
- **Q2** : annotation manuelle (palier B) sur **Marc et la Genèse** au lancement. Les autres livres suivent au jalon J6.
- **Q9** : l'application Web sera sur **votre propre nom de domaine** dès le lancement, et le serveur sur `api.<domaine>` à partir de J5. Il reste à choisir le nom exact et à l'acheter (LUM-108). Le sous-domaine `pages.dev` sert seulement aux aperçus et à la bêta.
- **Q8** : au jalon J5, connexion avec **Google uniquement** (LUM-140).

**Reste à trancher**
- **Q6, appareils de référence.** Recommandation : un téléphone Android d'entrée de gamme (2 à 3 Go de RAM) et Chrome sur un ordinateur portable ordinaire.
- **Q7, seuils de validation.** On garde 60, 70 et 75 % (section 4.5), à revoir après J1.

**Critères d'acceptation**
- [ ] Les décisions Q1, Q2, Q3, Q4, Q5, Q8 et Q9 sont consignées dans `docs/decisions/`.
- [ ] Q6 et Q7 ont une réponse consignée dans `docs/decisions/`.

**Tests de validation** : relecture croisée : chaque ticket bloqué par une de ces questions (LUM-005, LUM-025, LUM-053, LUM-106, LUM-107, LUM-108, LUM-112, LUM-114) trouve sa réponse dans `docs/decisions/`.
**Références** : section 21 de la feuille de route

#### LUM-004 · Dépôt, monorepo et intégration continue
**Dev A (repris par Elie224 le 4 décembre 2026, Djo145 étant indisponible) · M · Priorité P0 · J1** · `infra`
**Dépend de** : LUM-007 · **Bloque** : tous les tickets qui touchent au code (LUM-008, puis LUM-010 et suivants, notamment LUM-040, LUM-090 et LUM-142)
**Pourquoi P0** : sans dépôt ni intégration continue, impossible de travailler à deux sans se marcher dessus, ni de prouver qu'un ticket est terminé (« Done » exige une intégration continue verte).
**Travail à faire** :
1. Utiliser le dépôt privé **`God-s-children/Lumi-re_apps`** (déjà créé, il contient ces tickets) et y créer l'arborescence de la section 2.5.
2. Créer `packages/domain` (`dart create -t package`), `packages/corpus_tools` (`dart create -t console`) et `apps/mobile` (`flutter create --platforms=android,web --org org.godschildren`).
3. Déclarer un *workspace* Dart (`pubspec.yaml` racine avec `workspace:`) pour partager les dépendances.
4. Activer l'analyse stricte (`analysis_options.yaml` avec `strict-casts`, `strict-raw-types`, et les règles `lints/recommended`).
5. Écrire `.github/workflows/ci.yml`, déclenché sur chaque pull request :
   - installation de Flutter à la version fixée dans `.fvmrc` ;
   - `dart format --set-exit-if-changed .` ;
   - `dart analyze` et `flutter analyze` ;
   - `dart test` dans `packages/*`, puis `flutter test` dans `apps/mobile` ;
   - mise en cache de pub.
6. Protéger `main` : pull request obligatoire, intégration continue verte, une approbation. Sur un dépôt privé au plan gratuit, GitHub n'applique pas cette règle : elle devient une règle d'équipe (décision D23).
7. Ajouter un modèle de pull request (`.github/pull_request_template.md`) avec la case « Tests des dépendances verts » et un modèle de ticket (`.github/ISSUE_TEMPLATE/ticket.md`) reprenant le plan de la section 0.

**Choix technique : monorepo ou plusieurs dépôts**
- **Monorepo (retenu)**. **Pour** : le domaine, les outils et l'application changent ensemble, en une seule pull request ; une seule intégration continue ; aucune publication de paquets. **Contre** : l'intégration continue est un peu plus longue (on pourra filtrer par chemins modifiés).
- **Plusieurs dépôts (écarté)** : il faudrait gérer des versions entre dépôts, ce qui est lourd à deux.

**Critères d'acceptation**
- [ ] Une pull request de démonstration fait tourner l'intégration continue, qui passe au vert.
- [ ] Une pull request contenant une faute de formatage fait échouer l'intégration continue (test fait avec #129).
- [ ] La règle d'équipe D23 (protection de `main` par convention) est écrite et acceptée par les deux développeurs.

**Tests de validation**
- Un test trivial `packages/domain/test/smoke_test.dart` passe.
- Un test de widget `apps/mobile/test/smoke_test.dart` passe.
- Commande : déclencher `ci.yml` sur la pull request de démonstration.

**Références** : section 5 de la feuille de route

#### LUM-005 · Compte développeur Google Play (personnel)
**Responsable du compte · S · Priorité P1 · J2** · `infra` `android`
**Dépend de** : LUM-003 · **Bloque** : LUM-120
**Pourquoi P1** : le compte n'est nécessaire qu'à la bêta (J3). En revanche, la vérification d'identité de Google peut prendre plusieurs jours : c'est pourquoi ce ticket est planifié en J2.
**Travail à faire** :
1. Créer le compte personnel dans la Play Console et payer les 25 $ (une seule fois).
2. Faire vérifier l'identité, puis valider l'adresse électronique et le numéro de téléphone du développeur.
3. Ajouter le second développeur comme utilisateur avec les droits d'administration de l'application.

**Critères d'acceptation**
- [ ] Le compte est actif et vérifié, et les deux développeurs y ont accès.

**Tests de validation** : se connecter avec chacun des deux comptes.
**Références** : section 19 de la feuille de route

#### LUM-006 · Configuration du projet GitHub
**Responsable · S · Priorité P0 · J1** · `infra`
**Dépend de** : — · **Bloque** : la planification de tous les tickets
**Pourquoi P0** : c'est la condition pour que les deux développeurs suivent le même tableau.
**Ce qui est déjà fait** : tous les tickets ont été créés dans le dépôt `Lumi-re_apps`, avec les étiquettes `priorité:*`, `jalon:*`, `taille:*` et de domaine, et rattachés à leur epic (sous-tickets).
**Travail à faire** :
1. Dans le projet **Lumiere** de l'organisation, ouvrir **Workflows**, puis **Auto-add to project**. Choisir le dépôt `Lumi-re_apps` et le filtre `is:issue`, puis activer. Ajouter aussi les tickets déjà existants (**Add items**, puis recherche `repo:God-s-children/Lumi-re_apps`).
2. Créer les champs **Priority** (P0, P1, P2), **Size** (S, M, L) et **Jalon** (J1 à J6), et les remplir à partir des étiquettes (filtrer par étiquette, sélectionner, modifier en masse).
3. Créer les jalons GitHub (**Milestones**) J1 à J6 dans le dépôt (section 1), si vous préférez les jalons aux étiquettes `jalon:*`.
4. Renseigner les dépendances « Blocked by » à partir de la ligne **Dépend de** de chaque ticket.
5. Ranger tous les tickets dans la colonne **Backlog**, puis épingler LUM-000.

**Critères d'acceptation**
- [ ] Tous les tickets sont dans le projet, avec leur priorité, leur taille, leur jalon et leurs dépendances.

**Tests de validation** : filtrer « Jalon = J1 » et vérifier qu'on retrouve tous les tickets marqués J1 dans le récapitulatif (section 9).

**Références** : section 1 de ce document

#### LUM-007 · Environnement de développement des deux postes
**Dev A et Dev B · S · Priorité P0 · J1** · `infra`
**Dépend de** : — · **Bloque** : LUM-004, LUM-090
**Pourquoi P0** : une différence de version de Flutter entre les deux postes produit des erreurs incompréhensibles et des tests qui ne passent que chez l'un des deux.
**À installer sur chaque poste** :
| Outil | Pourquoi |
| --- | --- |
| Git | Gestion des versions |
| **FVM** (Flutter Version Management) | Fige la version de Flutter du projet (`.fvmrc`), commune aux deux postes et à l'intégration continue |
| Flutter, canal stable (via FVM) | Application Android et Web |
| Android Studio, SDK Android, un émulateur (API récente) | Construire et tester l'APK |
| Google Chrome | Lancer et tester la version Web, exécuter les tests `-p chrome` |
| VS Code avec les extensions Dart et Flutter (ou Android Studio) | Éditeur |
| SQLite (`sqlite3` en ligne de commande) ou DB Browser for SQLite | Inspecter `corpus.sqlite` |
| Un JDK, version recommandée par Flutter | Construction Android |

**Rien d'autre à installer jusqu'à J4** : pas de modèle d'IA, pas de base de données serveur, pas de Docker. **Pour J5** : Docker Desktop (ou Docker Engine), pour lancer PostgreSQL et l'API en local (LUM-142).

**Critères d'acceptation**
- [ ] `flutter doctor` ne signale aucune erreur sur les deux postes.
- [ ] `fvm flutter --version` affiche la même version sur les deux postes.
- [ ] `docs/runbooks/installation_poste.md` décrit l'installation pas à pas.

**Tests de validation** : `fvm flutter doctor -v` sur chaque poste, sortie jointe au ticket.

**Références** : section 18 de la feuille de route

---

#### LUM-008 · Mini-corpus provisoire pour l'application
**Dev B · S · Priorité P0 · J1** · `app` `infra`
**Dépend de** : LUM-004, LUM-040 · **Bloque** : LUM-071, LUM-072, LUM-091, LUM-092
**Pourquoi P0** : sans lui, Dev B attend le vrai `corpus.sqlite` (LUM-016), qui arrive tard au bout de la chaîne de Dev A. Avec lui, les deux développeurs avancent en parallèle dès la deuxième semaine.
**Travail à faire** :
1. Écrire à la main `packages/domain/test/fixtures/mini_corpus_provisoire.sql`, en respectant **exactement** le schéma de la section 3.4 d (mêmes tables, mêmes colonnes, même manifeste) : Marc 1 à 4, recopiés depuis le texte Segond 1910, avec quelques mots masquables, deux niveaux alloués, trois entités, deux locuteurs, une péricope et un événement par chapitre.
2. Un script `tool/build_mini_corpus.dart` qui en tire `mini_corpus_provisoire.sqlite`, versionné dans le dépôt et utilisable par l'application (LUM-091, LUM-092) et par la progression (LUM-071).
3. Une implémentation `CorpusRepository` (interface de LUM-040) qui lit ce fichier.
4. Quand le vrai corpus existe (LUM-016) et que le mini-corpus généré de LUM-041 est prêt, **supprimer** le fichier provisoire et basculer sur le vrai. Ce passage se fait dans LUM-094.

**Choix technique : écrire le mini-corpus à la main ou attendre le pipeline**
- **À la main (retenu)**. **Pour** : Dev B n'attend pas ; le schéma de la section 3.4 d est déjà figé. **Contre** : un fichier à jeter ensuite, et un risque d'écart avec le vrai schéma (couvert par le test ci-dessous).
- **Attendre LUM-016** : aucun fichier jetable, mais Dev B reste bloqué plusieurs semaines.

**Critères d'acceptation**
- [ ] Le fichier se charge dans l'application, sur Android et dans Chrome.
- [ ] Le schéma est identique à celui de la section 3.4 d.

**Tests de validation**
- `packages/domain/test/fixtures/mini_corpus_schema_test.dart` : compare les tables et les colonnes du fichier au schéma de référence. Il est relancé sur le vrai `corpus.sqlite` dès qu'il existe : tout écart fait échouer le test.

**Références** : section 3.4 d, PR-4

---

### E1 — Corpus `epic` `corpus`

#### LUM-010 · Télécharger et archiver le texte Segond 1910 (USFM)
**Dev A · S · Priorité P0 · J1** · `corpus`
**Dépend de** : LUM-001, LUM-004 · **Bloque** : LUM-011
**Pourquoi P0** : premier maillon du chemin critique, sans ce texte rien ne peut être généré.
**Objectif** : avoir dans le dépôt une copie figée, vérifiable et légale du texte source.
**Travail à faire** : suivre la procédure de la section 3.1 :
1. Télécharger l'archive **USFM** de fraLSG depuis eBible.org.
2. La décompresser dans `data/source/fraLSG/usfm/`.
3. Générer `SHA256SUMS` et compléter `LICENCE.md` (date de génération, URL exacte de l'archive).
4. Écrire un test qui recalcule les sommes de contrôle et échoue en cas de différence.

**Choix technique : committer la source ou la télécharger au moment du build**
- **Committer (retenu)**. **Pour** : build hors ligne, reproductible, insensible à une mise à jour silencieuse chez eBible.org. **Contre** : quelques Mo dans le dépôt, ce qui est négligeable.
- **Télécharger au build (écarté)** : le résultat changerait sans qu'on le sache, et l'intégration continue dépendrait d'un site tiers.

**Critères d'acceptation**
- [ ] 66 fichiers USFM sont présents (plus les fichiers annexes d'eBible.org, ignorés par le parseur).
- [ ] `SHA256SUMS` et `LICENCE.md` sont à jour.

**Tests de validation**
- `packages/corpus_tools/test/source_integrity_test.dart` : sommes de contrôle identiques, 66 livres trouvés par leur balise `\id`.
- Commande : `dart test packages/corpus_tools`.

**Références** : CORP-01, section 3.1

#### LUM-011 · Parseur USFM vers un modèle intermédiaire
**Dev A · M · Priorité P0 · J1** · `corpus`
**Dépend de** : LUM-010 · **Bloque** : LUM-012, LUM-013
**Pourquoi P0** : sur le chemin critique. Une erreur ici corromprait tout le corpus.
**Travail à faire** :
1. Dans `corpus_tools/lib/usfm/`, écrire un lecteur ligne par ligne qui gère `\id`, `\c`, `\v` et les marqueurs de paragraphe (`\p`, `\m`, `\q1`, `\q2`, `\pi`…), lesquels rattachent leur texte au verset en cours.
2. Ignorer les blocs `\f … \f*` (notes de bas de page) et `\x … \x*` (références croisées).
3. Extraire le texte des balises `\w …|…\w*` et des marqueurs de caractère (`\add`, `\nd`…) en gardant le texte et en retirant les balises.
4. Ignorer les en-têtes (`\h`, `\toc1`, `\mt1`, `\s1`…) : les titres de section d'eBible.org ne sont **pas** du texte biblique.
5. Lever une erreur, avec le fichier et la ligne, sur tout marqueur inconnu.
6. Produire une liste de `RawVerse(livreUsfm, chapitre, verset, texte)`.

**Critères d'acceptation**
- [ ] Les 66 livres sont lus sans erreur.
- [ ] Aucun texte de note ou de titre de section ne se retrouve dans un verset.
- [ ] Jean 3:16 correspond exactement au texte d'eBible.org.

**Tests de validation**
- `packages/corpus_tools/test/usfm_parser_test.dart` : extraits USFM écrits à la main pour chaque marqueur (verset sur plusieurs lignes, note au milieu d'un verset, `\w` avec attributs, marqueur inconnu qui fait échouer).
- `packages/corpus_tools/test/usfm_known_verses_test.dart` : dix versets de référence (Gen 1:1, Ps 23:1, Jn 3:16, Ap 22:21…) comparés au texte attendu.
- Commande : `dart test packages/corpus_tools`.

**Références** : CORP-01, section 3.1

#### LUM-012 · Identifiants stables au format OSIS
**Dev A · S · Priorité P0 · J1** · `corpus`
**Dépend de** : LUM-011 · **Bloque** : LUM-014, LUM-015, LUM-016, LUM-030
**Pourquoi P0** : tout le reste (annotations, journal de l'utilisateur, versets vus) référence les versets par cet identifiant. S'il changeait, les données des utilisateurs deviendraient fausses.
**Travail à faire** :
1. Établir la table de correspondance entre codes USFM et codes OSIS (`GEN` donne `Gen`, `MRK` donne `Mark`…) dans `corpus_tools/lib/books/osis_codes.dart`.
2. Former les identifiants `Livre.chapitre.verset` (`Mark.4.39`).
3. Tenir un registre `data/source/ids_retires.txt` : un identifiant supprimé n'est jamais réutilisé.

**Critères d'acceptation**
- [ ] Les identifiants sont uniques et identiques d'une exécution à l'autre.
- [ ] Les 66 codes sont couverts.

**Tests de validation**
- `test/ids_test.dart` : unicité, format (expression régulière), stabilité entre deux exécutions, couverture des 66 codes.

**Références** : CORP-02

#### LUM-013 · Normalisation du texte
**Dev A · S · Priorité P0 · J1** · `corpus`
**Dépend de** : LUM-011 · **Bloque** : LUM-020, LUM-021, LUM-060, LUM-016
**Pourquoi P0** : les lexiques et le validateur comparent des formes normalisées. Si la normalisation du corpus et celle de la saisie diffèrent, des réponses justes seront refusées.
**Travail à faire** :
1. Le texte affiché est normalisé en NFC (`unorm_dart`). On garde l'apostrophe typographique `’`, les espaces insécables avant `; : ! ?` et les guillemets.
2. Écrire **dans `packages/domain`** (et non dans les outils) la fonction `normaliser(String)` de VAL-01 : NFD, suppression des diacritiques, minuscules, `’` remplacée par `'`, œ remplacé par oe, æ par ae, ponctuation remplacée par des espaces, espaces fusionnés. Les outils du corpus **et** le validateur utilisent cette même fonction.
3. Stocker `texteNormalisé` à côté de `texte`.

**Choix technique** : une seule fonction de normalisation, partagée. **Pour** : impossible que les deux côtés divergent. **Contre** : `corpus_tools` dépend de `domain`, ce qui est normal.

**Critères d'acceptation**
- [ ] « L’Éternel dit à Moïse : » devient `l eternel dit a moise`.
- [ ] La fonction donne le même résultat sur la VM Dart et dans Chrome.

**Tests de validation**
- `packages/domain/test/text/normaliser_test.dart` : 30 cas (accents, ligatures, apostrophes, espaces insécables, guillemets, tirets).
- Même fichier exécuté dans le navigateur : `dart test -p vm,chrome packages/domain/test/text/`.

**Références** : CORP-03, VAL-01

#### LUM-014 · Métadonnées des 66 livres
**Dev B, avec relecteur · M · Priorité P1 · J1 pour Marc, J2 pour les 66 livres** · `corpus` `contenu`
**Dépend de** : LUM-012 · **Bloque** : LUM-016, LUM-084
**Pourquoi P1** : seul Marc est nécessaire pour J1. Les 65 autres livres doivent être prêts pour J2. Les formes « du livre de… » servent aux encouragements et doivent être sans faute.
**Travail à faire** :
1. Créer `data/livres.yaml` avec, pour chaque livre : id OSIS, nom court, nom long, forme nominale, forme génitive, testament, catégorie, rang.
2. Les 8 catégories : Pentateuque, Livres historiques, Livres poétiques, Prophètes, Évangiles, Actes, Épîtres, Apocalypse.
3. Relecture humaine des formes, par exemple « le livre de la Genèse » et « du livre de la Genèse », « l'Évangile selon Marc » et « de l'Évangile selon Marc », « la première épître aux Corinthiens » et « de la première épître aux Corinthiens », « le livre des Psaumes » et « du livre des Psaumes ».

**Critères d'acceptation**
- [ ] Les 66 entrées sont complètes et validées par un relecteur (nom et date dans le fichier).

**Tests de validation**
- `test/livres_yaml_test.dart` : 66 entrées, aucun champ vide, rangs de 1 à 66 sans trou, catégories dans la liste fermée, ids présents dans le corpus.

**Références** : CORP-04, CORP-05

#### LUM-015 · Rapport d'intégrité et versification
**Dev A · M · Priorité P1 · J2** · `corpus`
**Dépend de** : LUM-012 · **Bloque** : J2 (le contrôle d'intégrité s'ajoute ensuite au build du corpus)
**Pourquoi P1** : n'empêche pas J1 sur Marc, mais un corpus non vérifié ne peut pas partir en bêta.
**Travail à faire** :
1. Établir une table de référence du nombre de chapitres par livre et de versets par chapitre, construite à partir du texte puis vérifiée par échantillonnage dans le fac-similé de Wikisource.
2. La commande `corpus_tools check` détecte les livres manquants, les nombres anormaux, les versets vides, les doublons et les caractères hors de la liste autorisée.
3. Documenter chaque écart connu dans `data/source/versification.md` (par exemple 3 Jean à 15 versets).
4. Toute anomalie non listée dans `versification.md` fait échouer la commande.

**Critères d'acceptation**
- [ ] Le rapport `build/rapport_integrite.md` ne contient aucune anomalie non justifiée.

**Tests de validation**
- `test/integrity_test.dart` : un corpus factice avec un verset vide, un doublon et un chapitre manquant est bien rejeté.
- Commande : `dart run corpus_tools check`.

**Références** : CORP-06, CORP-07

#### LUM-016 · Construction de `corpus.sqlite` et du manifeste
**Dev A · M · Priorité P0 · J1** · `corpus`
**Dépend de** : LUM-012, LUM-013, LUM-014 (Marc), LUM-024, LUM-027 · **Bloque** : LUM-041, LUM-094
**Pourquoi P0** : c'est le fichier que l'application lit. Sans lui, pas de générateur et pas d'écrans réels.
**Travail à faire** :
1. Définir le schéma SQLite, **détaillé en entier en section 3.4 d** (résumé ci-dessous) :
   - `books`, `chapters`, `verses(id, book_id, chapter, number, text, text_norm)` ; dans le corpus plein `text_norm` est vide et recalculé à la lecture, pour rester sous 25 Mo ;
   - `verse_annotations(verse_id, eligible, exclusion_reason, maskable_json, notoriety, difficulty, level, sensitive)` ;
   - `entities`, `mentions`, `events`, `event_verses`, `speakers`, `pericopes` ;
   - `level_allocation(book_id, level, grid_row)` ;
   - `meta(key, value)`.
2. La commande `corpus_tools build` lit la source, les lexiques, les annotations et les règles, puis écrit `build/corpus.sqlite` et `build/manifest.json` (version, SHA-256, nombres de livres, de versets et de versets éligibles, version de l'allocation).
3. Rendre le build **reproductible** : insertions dans un ordre fixe, `VACUUM` à la fin, aucune date dans les données.
4. La version du corpus suit le versionnage sémantique et se trouve dans `data/VERSION`.
5. Ajouter l'étape `build --check` à l'intégration continue quand `data/` change, et publier `corpus.sqlite` comme artefact.

**Choix technique : SQLite ou JSON pour le corpus**
- **SQLite (retenu)**. **Pour** : requêtes indexées (versets non vus d'un niveau), le même format sur Android et sur le Web, chargement partiel. **Contre** : fichier un peu plus gros que du JSON compressé. Compensé par la compression Brotli de Cloudflare sur le Web.
- **JSON (écarté)** : il faudrait tout charger en mémoire et réécrire des index à la main.

**Critères d'acceptation**
- [ ] Deux builds successifs donnent le même SHA-256.
- [ ] La taille reste sous 25 Mo.
- [ ] Le manifeste est cohérent avec le contenu.

**Tests de validation**
- `test/build_reproducible_test.dart` : deux builds donnent le même SHA-256.
- `test/build_content_test.dart` : nombres attendus, Marc entièrement présent, contraintes de clés étrangères vérifiées par `PRAGMA foreign_key_check`.
- Commande : `dart run corpus_tools build --check`.

**Références** : CORP-08, CORP-09

---

### E2 — Annotation palier A et allocation des niveaux `epic` `annotation`

#### LUM-020 · Lexique des mots vides
**Dev A · S · Priorité P0 · J1** · `annotation`
**Dépend de** : LUM-013 · **Bloque** : LUM-023, LUM-024, LUM-060
**Pourquoi P0** : sans ce lexique, le générateur pourrait masquer « le » ou « et », et le validateur compterait des mots sans importance.
**Travail à faire** :
1. Partir d'une liste française standard de mots vides, puis l'étendre avec les mots fréquents et peu porteurs de sens de la Segond (« car », « voici », « alors », « ainsi »…). « Point » n'y figure pas : dans la Segond, il sert surtout de négation (« ne… point »).
2. Établir la liste séparée des **négations**, qui sont toujours significatives : `ne, n, pas, point, non, ni, jamais, aucun, nul, rien`.
3. Écrire `data/lexiques/mots_vides.txt` et `negations.txt`, un mot par ligne, déjà normalisés.

**Critères d'acceptation**
- [ ] Le test d'intersection avec les noms propres et les titres divins est écrit ; il s'exécute dès que le lexique de LUM-022 existe (ignoré avant).
- [ ] Les négations ne figurent pas dans les mots vides.

**Tests de validation**
- `test/lexiques_test.dart` : intersection vide entre mots vides et négations, et (après LUM-022) entre mots vides et noms propres.

**Références** : ANN-A2, VAL-02

#### LUM-021 · Extraction automatique des noms propres
**Dev A · M · Priorité P0 · J1** · `annotation`
**Dépend de** : LUM-013 · **Bloque** : LUM-022
**Pourquoi P0** : les noms propres servent aux trous, au patron QUI, au vrai/faux et au validateur. C'est la donnée la plus utilisée du palier A.
**Travail à faire** :
1. Repérer les mots qui commencent par une majuscule **hors début de phrase** (après `.`, `!`, `?`, `:`, ou en début de verset).
2. Compter leurs occurrences et produire une liste candidate `build/noms_propres_candidats.csv` (forme, nombre d'occurrences, exemple de verset).
3. Repérer aussi les variantes proches (distance d'édition 1 ou 2, par exemple Saül et Saul) pour les proposer en relecture.

**Critères d'acceptation**
- [ ] La liste candidate est produite pour les 66 livres.
- [ ] Les variantes proches sont signalées.

**Tests de validation**
- `test/noms_propres_extraction_test.dart` : sur un texte factice, « Dieu » en début de phrase n'est pas retenu sur ce seul motif, alors que « Jérusalem » au milieu d'une phrase l'est.

**Références** : ANN-A2

#### LUM-022 · Relecture du lexique des noms propres et des titres divins
**Relecteur et Dev A · M · Priorité P0 · J1** · `annotation` `contenu`
**Dépend de** : LUM-021 · **Bloque** : LUM-023, LUM-031, LUM-062, LUM-024
**Pourquoi P0** : une erreur dans ce lexique se répercute dans des milliers de questions.
**Travail à faire** :
1. Valider ou rejeter chaque candidat (les faux positifs, comme un mot en majuscule dans un titre, sont rejetés).
2. Regrouper les variantes sous une forme canonique dans `data/lexiques/noms_propres.yaml` (`canonique`, `variantes`, `type` : personne, lieu, peuple ou autre).
3. Établir `titres_divins.txt` : l'Éternel, Dieu, Seigneur, Christ, Jésus-Christ, le Très-Haut, le Tout-Puissant…
4. Pour J1, Marc suffit. Les 65 autres livres sont relus pour J2.

**Critères d'acceptation**
- [ ] Le lexique de Marc est validé à 100 %, avec relecteur et date.
- [ ] Le lexique des 66 livres est validé pour J2.

**Tests de validation**
- `test/noms_propres_yaml_test.dart` : schéma valide, aucune forme en double, chaque variante présente au moins une fois dans le corpus.

**Références** : ANN-A2

#### LUM-023 · Règles d'éligibilité des versets
**Dev A · M · Priorité P0 · J1** · `annotation`
**Dépend de** : LUM-020, LUM-022 · **Bloque** : LUM-024, LUM-025, LUM-027
**Pourquoi P0** : l'éligibilité définit à la fois le pool de questions et le dénominateur du pourcentage. Si elle est fausse, le pourcentage est faux.
**Travail à faire** :
1. Un verset est **non éligible** si :
   - il contient moins de 4 mots porteurs de sens (`ELIG_MIN_MOTS`) ;
   - ou plus de 50 % de ses mots porteurs sont des noms propres (`ELIG_MAX_NOMS_PROPRES`) ;
   - ou il correspond à un motif de généalogie ou de liste (« engendra », « fils de … fils de », dénombrements « … mille … cents »).
2. Créer `data/regles/derogations_eligibilite.yaml` pour forcer un verset dans un sens ou dans l'autre, avec un commentaire obligatoire.
3. Produire, livre par livre, les statistiques d'éligibilité dans le rapport de build.

**Choix technique : des règles plutôt qu'une liste manuelle.** **Pour** : couvre les 31 000 versets d'un coup, c'est explicable, et une dérogation suffit à corriger un cas. **Contre** : il y aura des faux positifs, d'où la relecture par échantillon (LUM-029).

**Critères d'acceptation**
- [ ] Chaque verset a un statut et, s'il est exclu, un motif.
- [ ] Les généalogies de Genèse 5, 10, 11 et 36 et de 1 Chroniques 1 à 9 sont exclues à plus de 90 %.
- [ ] Jean 3:16, Genèse 1:1 et le Psaume 23:1 sont éligibles.

**Tests de validation**
- `test/eligibilite_test.dart` : cas positifs et négatifs ci-dessus, et application correcte des dérogations.

**Références** : ANN-A1

#### LUM-024 · Mots masquables par verset
**Dev A · M · Priorité P0 · J1** · `annotation`
**Dépend de** : LUM-020, LUM-022, LUM-023 · **Bloque** : LUM-016, LUM-043, LUM-028
**Pourquoi P0** : c'est la matière première des patrons à trous, présents dans 8 lignes de grille sur 10.
**Travail à faire** :
1. Pour chaque verset éligible, lister les mots porteurs de sens (ni mots vides, ni négations seules).
2. Score de chaque mot : nom propre (+3), titre divin (+2), rareté dans le livre façon IDF (+0 à +2), longueur d'au moins 5 lettres (+1).
3. Enregistrer la position dans le verset (index du premier et du dernier caractère), la forme affichée, la forme normalisée et la catégorie (`nom_propre`, `titre_divin`, `autre`).
4. Ne jamais proposer deux mots identiques dans un même verset sans les distinguer par leur position.

**Critères d'acceptation**
- [ ] Chaque verset éligible a au moins un mot masquable.
- [ ] Les positions permettent de reconstituer le texte exact.

**Tests de validation**
- `test/masquables_test.dart` : sur Marc 4:39, les mots attendus sont dans le bon ordre de score ; un aller-retour (masquer puis remplir) redonne le texte original ; aucun verset éligible n'a de liste vide.

**Références** : ANN-A3

#### LUM-025 · Score de notoriété (OpenBible.info)
**Dev A · M · Priorité P1 · J1** · `annotation`
**Dépend de** : LUM-003 (Q3), LUM-023 · **Bloque** : LUM-026, LUM-102
**Pourquoi P1** : sans ce score, on peut faire une allocation provisoire sur la seule longueur, ce qui suffit pour démarrer. Il devient nécessaire pour que le niveau 1 corresponde vraiment aux passages connus.
**Travail à faire** :
1. Télécharger l'archive des références croisées d'OpenBible.info dans `data/source/openbible/`, avec `LICENCE.md` (CC-BY et texte d'attribution) et `SHA256SUMS`.
2. Parser le fichier (colonnes : verset d'origine, verset cible, votes).
3. Construire la table de correspondance entre la versification d'OpenBible.info (celle de la KJV) et celle de la Segond, pour les écarts connus (par exemple Malachie 4, ou certains psaumes). LUM-015 la complétera en J2 avec les écarts qu'il détecte.
4. Notoriété brute d'un verset = somme des votes positifs des références qui pointent vers lui. Notoriété finale = rang centile **au sein du livre**, entre 0 et 1.
5. Créer `data/regles/notoriete_surcharges.yaml` pour corriger un passage connu mal noté (par exemple le Notre Père en Matthieu 6:9-13).
6. Envoyer le texte d'attribution à LUM-102.

**Choix technique : centile par livre ou score global**
- **Centile par livre (retenu)**. **Pour** : chaque livre a ses versets « faciles » pour son niveau 1, même Abdias. **Contre** : un verset célèbre d'un petit livre n'est pas comparable à un verset célèbre de Jean, mais cela n'a pas d'importance, puisque l'allocation se fait livre par livre.

**Critères d'acceptation**
- [ ] Tous les versets éligibles ont un score.
- [ ] Jean 3:16 est dans les 5 % supérieurs de Jean, et Genèse 1:1 dans les 5 % supérieurs de la Genèse.
- [ ] L'attribution est prête pour l'écran « À propos ».

**Tests de validation**
- `test/notoriete_test.dart` : parsing d'un extrait, application des surcharges, bornes 0 et 1, les deux versets célèbres ci-dessus.

**Références** : ANN-A4, section 3.2

#### LUM-026 · Score de difficulté
**Dev A · S · Priorité P1 · J1** · `annotation`
**Dépend de** : LUM-025 · **Bloque** : LUM-027
**Pourquoi P1** : il affine l'allocation. Une version provisoire (difficulté = 1 − notoriété) permet d'avancer.
**Travail à faire** : `difficulté = 0,6×(1−notoriété) + 0,25×longueur_normalisée + 0,15×densité_noms_propres`, avec des poids lus dans `parametres.dart` (`DIFF_POIDS_*`).

**Critères d'acceptation**
- [ ] Le score est compris entre 0 et 1, et les poids sont modifiables sans toucher au code.

**Tests de validation**
- `test/difficulte_test.dart` : bornes, monotonie (plus de notoriété donne moins de difficulté, à valeurs égales par ailleurs).

**Références** : ANN-A5

#### LUM-027 · Allocation des versets par niveau
**Dev A · M · Priorité P0 · J1** · `annotation`
**Dépend de** : LUM-023, LUM-026 (ou sa version provisoire) · **Bloque** : LUM-016, LUM-050
**Pourquoi P0** : sans allocation, il n'y a pas de niveaux, et la progression ne peut pas être construite.
**Travail à faire** :
1. `nbNiveaux = clamp(floor(N_éligibles / 30), 1, 10)`.
2. Trier les versets éligibles par (difficulté croissante, identifiant), puis les découper en `nbNiveaux` tranches de tailles égales à un près.
3. Correspondance avec la grille : `ligne = round(1 + (i−1)×9/(n−1))`, et la ligne 3 si n = 1.
4. Écrire `verse_annotations.level` et `level_allocation`, puis incrémenter la version de l'allocation dans le manifeste.

**Critères d'acceptation**
- [ ] Genèse : 10 niveaux. Marc : 10. Ruth : 2. 2 Jean, 3 Jean, Abdias, Philémon et Jude : 1.
- [ ] La somme des tranches est égale au nombre de versets éligibles.

**Tests de validation**
- `test/allocation_test.dart` : les exemples ci-dessus, le déterminisme (deux exécutions identiques) et l'écart de taille entre tranches (au plus 1).
- Test de propriété `test/proprietes/allocation_prop_test.dart` : pour N entre 1 et 2 000, aucun verset perdu ni dupliqué.

**Références** : ANN-ALLOC-1 à 4, section 4.1

#### LUM-028 · Outil de relecture par échantillon
**Dev A · S · Priorité P1 · J2** · `annotation`
**Dépend de** : LUM-024 · **Bloque** : LUM-029, LUM-110
**Pourquoi P1** : nécessaire pour valider les 66 livres en J2, pas pour J1.
**Travail à faire** : la commande `corpus_tools sample --livre X --n 50 --graine Y` produit `docs/relectures/<livre>.csv` avec ces colonnes : id, texte, éligible, motif, mots masquables, puis « ok ? » et « commentaire » à remplir.

**Critères d'acceptation**
- [ ] Le tirage est reproductible, et le CSV s'ouvre correctement dans un tableur (UTF-8 avec BOM).

**Tests de validation**
- `test/sample_test.dart` : même graine donne le même échantillon ; nombre de lignes égal à n.

**Références** : ANN-A6

#### LUM-029 · Relecture du palier A sur les 66 livres
**Relecteurs · L, découpé en 8 sous-tickets (un par catégorie de livres) · Priorité P1 · J2** · `contenu`
**Dépend de** : LUM-028 · **Bloque** : J2
**Pourquoi P1** : c'est la garantie de qualité avant la bêta.
**Travail à faire** : relire 50 versets par livre (tous les versets pour les livres plus courts). Si le taux d'erreur dépasse 5 %, corriger **la règle** (LUM-023 ou LUM-024), reconstruire, puis tirer un nouvel échantillon.

**Critères d'acceptation**
- [ ] Taux d'erreur de 5 % ou moins sur chaque livre.
- [ ] Les CSV relus sont versionnés dans `docs/relectures/`.

**Tests de validation** : `corpus_tools sample-report` calcule le taux d'erreur à partir des CSV relus.
**Références** : ANN-A6

---

### E3 — Annotation palier B, semi-automatique `epic` `annotation`

#### LUM-030 · Format des fichiers d'annotation et script de contrôle
**Dev A · M · Priorité P0 · J1** · `annotation`
**Dépend de** : LUM-012 · **Bloque** : LUM-031, LUM-032, LUM-035
**Pourquoi P0** : sans format fixé, les relecteurs ne peuvent pas commencer, et des erreurs de saisie passeraient inaperçues.
**Travail à faire** :
1. Définir les schémas YAML, documentés dans `docs/annotation/format.md` :
   - `entites.yaml` : `id` (par exemple `PERS:jean-baptiste`), `type`, `nom_affiche`, `homonymes`, `description` ;
   - `mentions.yaml` : `verset`, `forme` (texte exact), `occurrence`, `entite`, `statut` (`propose`, `valide`, `corrige`), `confiance` (de 0 à 1, rempli par le pré-annotateur) ;
   - `locuteurs.yaml` : `verset`, `debut`, `fin` (positions dans le texte), `entite`, `statut` (`propose`, `valide`, `corrige`), `exclu_qui` (vrai pour un locuteur incertain ou collectif, par exemple « la foule », qui ne doit pas servir au patron QUI) ;
   - `evenements.yaml` : `id`, `libelle` (relu), `sequence`, `rang`, `verset_cle`, `versets` ;
   - `pericopes.yaml` : `id`, `titre`, `debut`, `fin` ;
   - `sensibles.yaml` : `verset`, `raison`.
2. La commande `corpus_tools annotations check` vérifie que les versets existent, que les entités sont définies, que chaque `forme` est présente dans le texte du verset, que les rangs sont uniques et continus dans chaque séquence, que les péricopes se suivent sans chevauchement et couvrent tout le livre, et qu'il ne reste aucune mention ni aucun locuteur au statut `propose` dans un livre marqué « terminé ».

**Critères d'acceptation**
- [ ] Le format est documenté, avec un exemple complet sur Marc 1:1-11.
- [ ] Le contrôle s'exécute dans l'intégration continue.

**Tests de validation**
- `test/annotations_check_test.dart` : un fichier fautif par type d'erreur ci-dessus, chacun rejeté avec un message clair.

**Références** : ANN-B6

#### LUM-031 · Pré-annotateur des entités (règles de contexte)
**Dev A · L, découpé en 031a (moteur de règles), 031b (règles de Marc) et 031c (mesure) · Priorité P0 · J1** · `annotation`
**Dépend de** : LUM-022, LUM-030 · **Bloque** : LUM-033
**Pourquoi P0** : c'est ce qui rend l'annotation faisable en temps raisonnable. Sans lui, il faudrait tout saisir à la main.
**Objectif** : proposer automatiquement l'entité de chaque mention de nom propre, avec un niveau de confiance, et ne soumettre à l'humain que les cas douteux.
**Travail à faire** :
1. **Moteur (031a)** : pour chaque forme du lexique trouvée dans un verset, collecter les entités candidates, c'est-à-dire celles qui portent ce nom.
   - Une seule candidate : confiance 1.
   - Plusieurs : appliquer les règles de `data/regles/regles_preannotation.yaml`. Chaque règle a un déclencheur (mots ou entités présents dans une fenêtre de ±N versets), une entité favorisée et un poids. Le score de chaque candidate en découle.
   - Écrire la proposition dans `mentions.yaml` avec `statut: propose` et `confiance`.
2. **Règles de Marc (031b)**, par exemple :
   - `Jean` près de `Jourdain`, `baptême`, `baptisait`, `désert`, `Hérode` (Marc 6) : `PERS:jean-baptiste` ;
   - `Jean` près de `Pierre`, `Jacques`, `Zébédée`, `disciples` : `PERS:jean-apotre` ;
   - `Hérode` dans Marc : `PERS:herode-antipas` ;
   - `Marie` près de `Magdala` : `PERS:marie-de-magdala` ; près de `mère de Jésus` : `PERS:marie-mere-de-jesus` ;
   - **héritage** : dans un même passage, une mention non résolue reprend l'entité de la mention précédente résolue avec certitude.
3. **Seuils** : avec une confiance d'au moins 0,9, la mention part en relecture rapide, par lots ; en dessous, elle est aussi listée dans `build/a_verifier_<livre>.csv` pour une relecture attentive. Dans les deux cas, son statut reste `propose` jusqu'à la décision du relecteur (format de LUM-030).
4. **Mesure (031c)** : après la relecture de Marc (LUM-033), calculer la part de propositions acceptées sans correction et la consigner dans `docs/annotation/mesures.md`.
5. **Boucle d'amélioration** : chaque correction humaine récurrente devient une nouvelle règle, et on relance le pré-annotateur.

**Choix technique : règles de contexte ou modèle de ML entraîné**
- **Règles (retenu)**. **Pour** : explicables, corrigeables en une ligne, déterministes, sans données d'entraînement et sans dépendance lourde ; elles suffisent, car le nombre d'homonymes problématiques est limité. **Contre** : il faut les écrire pour chaque livre difficile.
- **Modèle de ML (écarté)** : il faudrait des milliers d'exemples annotés que vous n'avez pas, et ce serait contraire à la décision D15 (aucun modèle d'IA ni de ML).

**Critères d'acceptation**
- [ ] Le pré-annotateur traite tout Marc en moins d'une minute.
- [ ] Toutes les mentions ont une proposition.
- [ ] Les cas douteux sont listés à part.
- [ ] Le taux de propositions acceptées sans correction est mesuré.

**Tests de validation**
- `test/preannotation_test.dart` : Marc 1:4 (Jean-Baptiste), Marc 1:19 (Jean l'apôtre), Marc 6:14 (Hérode Antipas) ; un cas sans règle applicable a une confiance inférieure à 0,9 et figure dans `a_verifier_<livre>.csv` ; deux exécutions donnent la même sortie.

**Références** : ANN-B1

#### LUM-032 · Pré-annotateur des locuteurs et des péricopes
**Dev B · M · Priorité P1 · J1** · `annotation`
**Dépend de** : LUM-030 · **Bloque** : LUM-034, LUM-036
**Pourquoi P1** : accélère deux annotations, mais celles-ci restent faisables à la main pour Marc.
**Travail à faire** :
1. **Locuteurs** : repérer les paroles rapportées (« dit », « répondit », « s'écria » suivis de `:` ou de guillemets) et proposer comme locuteur le sujet nommé le plus proche avant le verbe, avec un niveau de confiance.
2. **Péricopes** : proposer des coupures aux changements de chapitre, aux marqueurs de paragraphe USFM (`\p`) et aux transitions (« Après cela », « Le lendemain », « Jésus partit »). Le relecteur fusionne, découpe et donne un titre.

**Critères d'acceptation**
- [ ] Les propositions de Marc sont générées, au statut `propose`.

**Tests de validation**
- `test/preannotation_locuteurs_test.dart` : Marc 4:39 (Jésus parle au vent), Marc 8:29 (Pierre répond).

**Références** : ANN-B3, ANN-B4

#### LUM-033 · Marc : entités et mentions
**Relecteur et Dev A · L, découpé en 033a (chapitres 1 à 8) et 033b (chapitres 9 à 16) · Priorité P0 · J1** · `contenu`
**Dépend de** : LUM-031 · **Bloque** : LUM-047, LUM-034, LUM-037, LUM-094
**Pourquoi P0** : sans ces annotations, les patrons QUI et VF n'existent pas, et la tranche verticale J1 ne peut pas les montrer.
**Travail à faire** : relire `a_verifier_Mark.csv`, puis valider par lots les propositions sûres. Créer les entités manquantes. Une seconde personne relit les cas tranchés.

**Critères d'acceptation**
- [ ] Il ne reste aucune mention au statut `propose` dans Marc.
- [ ] Le contrôle (LUM-030) est vert.
- [ ] Le nom du second relecteur est consigné.

**Tests de validation** : `corpus_tools annotations check --livre Mark --termine`.
**Références** : ANN-B1

#### LUM-034 · Marc : locuteurs
**Relecteur · M · Priorité P0 · J1** · `contenu`
**Dépend de** : LUM-032, LUM-033 · **Bloque** : LUM-047, LUM-037, LUM-094
**Pourquoi P0** : nécessaire au patron « Qui a dit… ? ».
**Travail à faire** : lancer le pré-annotateur des locuteurs (LUM-032) sur Marc, puis, pour chaque parole rapportée, confirmer ou corriger le locuteur proposé en choisissant une entité de LUM-033 (statut `propose` → `valide`). Les cas douteux (foule, « ils », paroles de plusieurs personnes) reçoivent `exclu_qui: true` (format de LUM-030) : ils restent annotés mais ne servent pas au patron QUI. Une seconde personne relit l'ensemble.

**Critères d'acceptation**
- [ ] Chaque parole rapportée de Marc a un locuteur validé, et une seconde personne a relu.

**Tests de validation** : `corpus_tools annotations check --livre Mark --termine`.
**Références** : ANN-B3

#### LUM-035 · Marc : événements, séquences et versets clés
**Relecteur · L, découpé en 035a et 035b par moitié du livre · Priorité P0 · J1** · `contenu`
**Dépend de** : LUM-030 · **Bloque** : LUM-048, LUM-037, LUM-094
**Pourquoi P0** : c'est l'unique source du patron ORDRE, qui ne peut pas se déduire du texte seul.
**Travail à faire** :
1. Découper Marc en **séquences** : de grands récits ordonnés, par exemple « Ministère en Galilée » ou « Passion ».
2. Dans chaque séquence, lister les événements dans l'ordre, chacun avec un libellé court relu (moins de 60 caractères, au présent, sans interprétation, par exemple « Jésus apaise la tempête »), un **verset clé** et la plage de versets.

**Critères d'acceptation**
- [ ] Au moins 60 événements sont annotés sur Marc.
- [ ] Les libellés sont relus par une seconde personne.
- [ ] Le contrôle est vert.

**Tests de validation** : `corpus_tools annotations check --livre Mark --termine`.
**Références** : ANN-B2

#### LUM-036 · Marc : péricopes et versets sensibles
**Relecteur · M · Priorité P0 · J1** · `contenu`
**Dépend de** : LUM-032 · **Bloque** : LUM-046, LUM-049, LUM-037, LUM-094
**Pourquoi P0** : les péricopes alimentent EPISODE et la proximité des distracteurs. Les versets sensibles protègent le vrai/faux contre les contresens.
**Travail à faire** :
1. Valider ou ajuster les péricopes proposées et leur donner un titre neutre.
2. Marquer comme `sensible` les versets qui, isolés, trompent sur le sens : paroles de démons, d'adversaires, de faux témoins (par exemple Marc 3:22, 14:58), questions pièges.

**Critères d'acceptation**
- [ ] Les péricopes couvrent tout Marc sans chevauchement.
- [ ] La liste des versets sensibles est relue.

**Tests de validation** : `corpus_tools annotations check --livre Mark --termine`.
**Références** : ANN-B4, ANN-B5

#### LUM-037 · Mesurer l'effort sur Marc et planifier les livres suivants
**Dev A et Dev B · S · Priorité P1 · J1** · `decision`
**Dépend de** : LUM-033 à LUM-036 · **Bloque** : LUM-038, LUM-039
**Pourquoi P1** : cette mesure fixe la durée de l'annotation de la Genèse (J2) et le rythme des mises à jour après le lancement, mais elle ne bloque pas J1.
**Décision déjà prise (Q2)** : au lancement, le palier B ne couvre que **Marc et la Genèse**. Les 64 autres livres sortent avec les questions automatiques (palier A).
**Travail à faire** : consigner le temps passé par type d'annotation et le taux d'acceptation du pré-annotateur. Estimer le temps de la Genèse. Proposer l'ordre des livres suivants pour les mises à jour après le lancement (proposition : Luc, Jean, Actes, Exode, Matthieu).

**Critères d'acceptation**
- [ ] `docs/annotation/mesures.md` est rempli.
- [ ] L'ordre des livres suivants est consigné.

**Tests de validation** : —
**Références** : Q2, R1

#### LUM-038 · Genèse : annotation palier B complète
**Relecteurs et Dev A · L, découpé en 4 sous-tickets comme Marc (entités, locuteurs, événements, péricopes et sensibles) · Priorité P1 · J2** · `contenu`
**Dépend de** : LUM-037 · **Bloque** : LUM-039, et le calibrage de la grille (section 4.2)
**Pourquoi P1** : la Genèse sert à calibrer la grille, c'est pourquoi elle passe avant les autres livres.
**Travail à faire** : d'abord, écrire les règles de pré-annotation propres à la Genèse : les **deux Lamech** (Genèse 4 et 5), **Abram et Abraham, Saraï et Sara** (même personne, noms différents), **Jacob et Israël**, les **deux Hénoc**. Ensuite, suivre la même procédure que pour Marc.

**Critères d'acceptation**
- [ ] Les mêmes que LUM-033 à LUM-036, appliqués à la Genèse.

**Tests de validation**
- `corpus_tools annotations check --livre Gen --termine`.
- `test/preannotation_genese_test.dart` : Abram et Abraham pointent vers la même entité ; les deux Lamech vers deux entités distinctes.

**Références** : ANN-B1 à B5

#### LUM-039 · Modèle de ticket : palier B d'un livre supplémentaire (après le lancement)
**Relecteurs · L · Priorité P2 · J6** · `contenu`
**Dépend de** : LUM-037, LUM-038 · **Bloque** : —
**Pourquoi P2** : enrichit les patrons B, mais l'application sort avec le palier A seul sur ces livres (D6, Q2). Ces livres arrivent par mises à jour, au jalon J6.
**Travail à faire** : dupliquer ce ticket pour chaque livre, dans l'ordre décidé par LUM-037. Le travail est le même que pour LUM-038, en commençant par les règles d'homonymes propres au livre (par exemple dans les Actes : les différents Jacques, et Saul qui devient Paul). Chaque livre annoté donne lieu à une nouvelle version du corpus et de l'application.

**Critères d'acceptation** (pour chaque livre)
- [ ] Les mêmes critères que LUM-033 à LUM-036, appliqués à ce livre.
- [ ] La relecture d'un échantillon de questions (30 par patron) compte moins de 2 % d'erreurs bloquantes (méthode de LUM-110).
- [ ] La colonne `palier_b` du livre vaut 1 dans le nouveau corpus.

**Tests de validation**
- `corpus_tools annotations check --livre <CODE> --termine`.
- `dart test -t golden` et `dart test -t compatibilite` (LUM-052 et LUM-065) restent verts avec le nouveau corpus.

**Références** : ANN-B1 à B5, epic E13

---

### E4 — Domaine et générateur `epic` `generateur`

#### LUM-040 · Modèles de domaine
**Dev A et Dev B · M · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-004 · **Bloque** : LUM-008, LUM-041, LUM-042, LUM-060, LUM-063, LUM-070, LUM-071, LUM-074, LUM-081, LUM-097, LUM-099, LUM-142
**Pourquoi P0** : c'est le contrat commun aux deux développeurs. Tant qu'il n'existe pas, A et B ne peuvent pas travailler en parallèle.
**Travail à faire** :
1. Dans `packages/domain/lib/model/`, créer les classes immuables de la section 8 de la feuille de route : corpus, jeu, journal et projections. La `Question` y fixe dès maintenant la structure de la réponse attendue (liste de trous, formes acceptées pour chacun, sévérité), dont dépend le validateur (LUM-063).
2. Écrire `toJson` et `fromJson` à la main, ou avec `json_serializable` (voir le choix ci-dessous).
3. Les énumérations : `PatternId` (7 valeurs), `AnswerStatus` (juste, faux : D24), `SeriesKind` (découverte, révision), `SeriesState`, `Severity` (souple, normal, strict).
4. Créer `lib/config/parametres.dart`, qui regroupe tous les paramètres de la section 15 de la feuille de route.
5. Vérifier que le paquet **n'importe ni Flutter ni Drift**.
6. **Interfaces communes** (signatures seulement, dans `lib/ports/`) : `CorpusRepository`, `GenerateurSeries`, `Validateur`, `Progression`, `Encouragements`. Chacun code contre ces interfaces, jamais contre l'implémentation de l'autre.
7. **Doublures de test** dans `lib/testing/` : `InMemoryCorpus` (quelques versets en mémoire) et `FauxGenerateur` (une question fixe de chaque patron). Elles permettent à Dev B de construire la progression et les écrans sans attendre le générateur.
8. Ajouter un fichier `CODEOWNERS` : toute modification de `packages/domain/lib/model/` et `lib/ports/` doit être approuvée par les **deux** développeurs.

Ce ticket se fait **à deux**, en début de J1 : c'est le contrat qui permet ensuite de travailler chacun de son côté (section 1, « Répartition du travail »).

**Choix technique : JSON écrit à la main ou `json_serializable`**
- **`json_serializable` (recommandé)**. **Pour** : moins d'erreurs, et `build_runner` est de toute façon nécessaire pour Drift. **Contre** : une étape de génération de code.
- **À la main** : aucune génération, mais beaucoup de code répétitif, et des fautes de frappe dans les clés.

**Critères d'acceptation**
- [ ] Tous les modèles existent, avec `==` et `hashCode`.
- [ ] Le paquet compile avec `dart compile` sans dépendre de Flutter.
- [ ] Les interfaces de `lib/ports/` et les doublures de `lib/testing/` existent, et `CODEOWNERS` est actif.

**Tests de validation**
- `test/model/json_roundtrip_test.dart` : un aller-retour JSON redonne un objet égal, pour chaque modèle.
- `test/model/no_flutter_import_test.dart` : un script parcourt `lib/` et échoue s'il trouve `package:flutter` ou `package:drift`.
- `test/testing/faux_generateur_test.dart` : `FauxGenerateur` renvoie une question valide de chacun des 7 patrons.

**Références** : DOM, PR-4

#### LUM-041 · Accès au corpus depuis le domaine
**Dev A · S · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-040, LUM-016 · **Bloque** : LUM-043, LUM-045
**Pourquoi P0** : le générateur et la progression doivent lire le corpus sans dépendre de Drift ni de la plateforme.
**Travail à faire** :
1. Compléter l'interface `CorpusRepository` définie dans LUM-040, avec par exemple `versetsDuNiveau(livre, niveau)`, `annotation(versetId)`, `entitesDuLivre(livre)`, `evenements(livre)`, `pericopes(livre)`, `chapitres(livre)`.
2. Compléter l'implémentation en mémoire `InMemoryCorpus` (LUM-040) pour qu'elle passe les tests de contrat.
3. Fournir une implémentation de test qui lit le vrai `corpus.sqlite` avec `package:sqlite3`, dans `corpus_tools`. L'application aura sa propre implémentation via Drift (LUM-091, LUM-092).
4. Créer un **corpus de test réduit** (`test/fixtures/mini_corpus.sqlite`, avec Marc 1 à 4), **généré par le vrai pipeline**, pour des tests rapides. Il remplace le mini-corpus provisoire écrit à la main par Dev B (LUM-008).

**Critères d'acceptation**
- [ ] Les deux implémentations passent la même batterie de tests de contrat.

**Tests de validation**
- `test/corpus/corpus_contract_test.dart`, exécuté sur `InMemoryCorpus` et sur l'implémentation SQLite.

**Références** : PR-4

#### LUM-042 · Graine, générateur pseudo-aléatoire et empreinte
**Dev A · S · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-040 · **Bloque** : LUM-043, LUM-045, LUM-048
**Pourquoi P0** : c'est le cœur du déterminisme (PR-5). Une erreur ici rend toutes les références de test instables, et le Web produirait des questions différentes d'Android.
**Travail à faire** :
1. Écrire un générateur **sur 32 bits** (Mulberry32 ou xorshift32), avec un masque `& 0xFFFFFFFF` après chaque opération. **Interdit** : `dart:math Random`, et toute opération sur 64 bits.
2. `graineSerie = premiers 32 bits de SHA-256("profil|livre|niveau|type|index")`. La graine de chaque question est dérivée de la graine de série et de son rang.
3. Fonctions utilitaires : `entier(max)`, `melanger(liste)` (Fisher-Yates), `tirerPondere(poids)`.
4. `empreinte = SHA-256(generatorVersion|patron|supports triés|paramètres|réponse)`, tronquée à 128 bits, en hexadécimal.
5. Une constante `generatorVersion`, à incrémenter à chaque modification du générateur.

**Critères d'acceptation**
- [ ] Une même graine donne la même suite, **sur la VM et dans Chrome**.
- [ ] La distribution de `entier(max)` est uniforme (test du χ²).

**Tests de validation**
- `test/determinisme/prng_test.dart` : 10 000 valeurs comparées à une suite de référence enregistrée, exécuté avec `dart test -p vm,chrome -t determinisme`.
- `test/proprietes/prng_prop_test.dart` (glados) : `melanger` est une permutation (aucun élément perdu) ; les valeurs de `entier(max)` restent dans [0, max).

**Références** : GEN-01 à 03, section 2.3

#### LUM-043 · Patron TROU_CHOIX
**Dev A · M · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-041, LUM-042, LUM-024 · **Bloque** : LUM-044, LUM-047, LUM-050, LUM-052
**Pourquoi P0** : c'est le patron le plus utilisé, et il suffit à lui seul pour une série jouable.
**Travail à faire** :
1. Masquer de 1 à `nbTrous` mots, choisis parmi les mieux notés, avec un tirage pondéré.
2. Choisir les distracteurs selon la proximité de la ligne de grille (tableau 4.3) : même catégorie, différents de la bonne réponse et de ses variantes. Pour un nom propre, exclure tout homonyme d'affichage.
3. Mélanger les choix de façon déterministe.
4. Remplir `Question` : énoncé avec `____`, contexte (±k versets), supports, réponse, choix, justification.

**Critères d'acceptation**
- [ ] Jamais de trou sur un mot vide seul, jamais de distracteur égal à la bonne réponse.
- [ ] 50 questions générées sur Marc sont relues sans erreur bloquante (grille CSV dans `docs/relectures/`).

**Tests de validation**
- `test/patterns/trou_choix_test.dart` : déterminisme, nombre de choix, catégorie des distracteurs, absence de doublons, respect de la proximité sur les lignes 1, 6 et 9.
- Test de propriété : pour 1 000 graines, la bonne réponse figure exactement une fois parmi les choix.

**Références** : table des patrons, GEN-06, GEN-07, section 4.3

#### LUM-044 · Patron TROU_LIBRE
**Dev A · S · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-043 · **Bloque** : LUM-050, LUM-052
**Pourquoi P0** : c'est le patron des lignes 4 à 10, et il fait le lien avec le validateur.
**Travail à faire** : reprendre le masquage de TROU_CHOIX, sans choix proposés. La réponse attendue est une liste de trous, chacun avec ses formes acceptées (canonique et variantes du lexique) et la sévérité de la ligne.

**Critères d'acceptation**
- [ ] La `Question` contient tout ce dont le validateur a besoin, sans nouvel accès au corpus.

**Tests de validation**
- `test/patterns/trou_libre_test.dart` : structure de la réponse attendue, sévérité conforme à la ligne de grille.

**Références** : table des patrons

#### LUM-045 · Patron CHAPITRE
**Dev A · S · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-041, LUM-042 · **Bloque** : LUM-046, LUM-050, LUM-052
**Pourquoi P0** : c'est le second patron de palier A, nécessaire pour qu'une série ne soit pas faite que de trous.
**Travail à faire** : afficher le verset (sans référence) avec la question « Dans quel chapitre de … se trouve ce verset ? ». Choisir les distracteurs selon les écarts du tableau 4.3. Si le livre a moins de chapitres que de choix prévus, réduire le nombre de choix ; un livre d'un seul chapitre n'a pas ce patron.

**Critères d'acceptation**
- [ ] Les distracteurs respectent les écarts demandés.
- [ ] Le patron est indisponible pour les livres d'un seul chapitre.

**Tests de validation**
- `test/patterns/chapitre_test.dart` : écarts sur Marc (16 chapitres) aux lignes 1 et 9 ; Jude (1 chapitre) donne un patron indisponible.

**Références** : table des patrons, section 4.3

#### LUM-046 · Patron EPISODE
**Dev A · S · Priorité P1 · J1** · `generateur`
**Dépend de** : LUM-045, LUM-036 · **Bloque** : LUM-052, LUM-065, LUM-094
**Pourquoi P1** : sans lui, la redistribution des poids s'applique ; la série reste jouable.
**Travail à faire** : afficher le verset, puis demander « De quel épisode ce verset est-il tiré ? », avec les titres de péricopes comme choix. Distracteurs selon le tableau 4.3.

**Critères d'acceptation**
- [ ] Le patron est indisponible si le livre n'a pas de péricopes.

**Tests de validation**
- `test/patterns/episode_test.dart`.

**Références** : table des patrons

#### LUM-047 · Patron QUI
**Dev A · M · Priorité P1 · J1** · `generateur`
**Dépend de** : LUM-043, LUM-033, LUM-034 · **Bloque** : LUM-049, LUM-052, LUM-065, LUM-094
**Pourquoi P1** : il présente bien l'intérêt du palier B, mais la redistribution le remplace si nécessaire.
**Travail à faire** :
1. Deux variantes. « Qui a dit… ? » : on affiche la parole et le choix porte sur le locuteur. « Qui est désigné ici ? » : on affiche le verset avec la mention masquée.
   Seules les annotations au statut `valide` ou `corrige` sont utilisées ; un locuteur marqué `exclu_qui` n'est jamais proposé (LUM-030, LUM-034).
2. Distracteurs : entités du même type dans le livre, selon la proximité de la grille. **Exclure toute entité dont le nom affiché est identique à celui de la bonne réponse** ; par exemple, on n'oppose jamais Jean à Jean.
3. Afficher les choix avec leur nom affiché, qui comporte une précision quand il le faut (« Jean, fils de Zébédée »).

**Critères d'acceptation**
- [ ] Aucun choix ambigu sur les Jean, Marie, Hérode et Jacques de Marc.

**Tests de validation**
- `test/patterns/qui_test.dart` : Marc 8:29 (« Qui a dit… ? », réponse Pierre) ; une question sur Jean-Baptiste ne propose pas Jean l'apôtre sous le seul nom « Jean ».

**Références** : table des patrons, GEN-06

#### LUM-048 · Patron ORDRE
**Dev A · M · Priorité P1 · J1** · `generateur`
**Dépend de** : LUM-042, LUM-035 · **Bloque** : LUM-052, LUM-065, LUM-094
**Pourquoi P1** : même raison que QUI.
**Travail à faire** :
1. Choisir de 3 à 5 événements d'une **même séquence**, dont les versets clés n'ont pas été vus et appartiennent au budget du niveau.
2. Afficher les libellés mélangés. La réponse est l'ordre des rangs.
3. Écarts entre événements selon le tableau 4.3. Si trop peu d'événements sont disponibles, le patron est indisponible.
4. Seuls les versets clés comptent comme supports, et donc comme vus.

**Critères d'acceptation**
- [ ] L'ordre attendu est toujours celui des rangs annotés.
- [ ] Le patron est indisponible sans palier B ou sans assez d'événements.

**Tests de validation**
- `test/patterns/ordre_test.dart` : 3 événements à la ligne 4 et 5 à la ligne 10 ; mélange jamais identique à l'ordre correct pour au moins 3 éléments (on remélange dans ce cas).

**Références** : table des patrons

#### LUM-049 · Patron VF (vrai ou faux)
**Dev A · M · Priorité P1 · J1** · `generateur`
**Dépend de** : LUM-047, LUM-036 · **Bloque** : LUM-052, LUM-065, LUM-094
**Pourquoi P1** : c'est le patron le plus risqué sur le fond, mais il n'est pas indispensable à une série jouable.
**Travail à faire** :
1. **Toujours afficher le verset exact** (D24) : la question porte sur une **affirmation** à son sujet (« Dans ce verset, c'est Pierre qui parle. »), construite à partir des annotations (locuteur, mention, épisode).
2. Tirer vrai ou faux à parts égales, selon la graine.
3. **Si faux** : l'affirmation nomme une autre entité de même type, citée dans le livre, **non homonyme**, choisie selon la proximité de la grille.
4. **Interdictions** : modifier le texte du verset ; utiliser un verset `sensible` ; une affirmation que le verset et son contexte ne suffisent pas à trancher.
5. Justification : le verset et sa référence.

**Critères d'acceptation**
- [ ] Sur 1 000 questions générées, le passage affiché est **identique** au verset (`questionProblems` ne renvoie rien).
- [ ] 50 questions relues sans contresens.

**Tests de validation**
- `test/patterns/vf_test.dart` : le passage est le texte exact du verset ; aucun verset sensible ; l'entité d'une affirmation fausse n'est pas homonyme de la bonne ; proportion de vrai comprise entre 45 et 55 % sur 1 000 tirages.

**Références** : table des patrons

#### LUM-050 · Construction des séries de découverte
**Dev A · M · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-027, LUM-043, LUM-044, LUM-045 · **Bloque** : LUM-051, LUM-053, LUM-065, LUM-093, LUM-094
**Patrons de palier B** : LUM-046 à LUM-049 s'y branchent dès qu'ils sont prêts. En attendant, la redistribution (point 3) les remplace ; il n'est donc pas nécessaire de les attendre pour terminer ce ticket.
**Pourquoi P0** : c'est la fonction appelée par l'application pour démarrer une partie.
**Travail à faire** :
1. Entrée : livre, niveau, versets déjà vus, index de la série, profil. Sortie : `Series`.
2. Candidats = budget du niveau, moins les versets vus. Si leur nombre est inférieur au minimum, renvoyer `NiveauEpuise`.
3. Tirer le patron de chaque question selon les poids de la ligne, avec **redistribution** si un patron est indisponible.
4. Un même verset ne peut pas servir à deux questions de la série.
5. La longueur suit la grille, réduite au nombre de candidats, jamais sous 10 (5 pour un livre à un seul niveau).
6. Ajouter le contexte (±k versets), en forçant au moins 2 versets de contexte pour un verset sensible.

**Critères d'acceptation**
- [ ] La même entrée donne la même série.
- [ ] La répartition des patrons sur 1 000 séries suit les poids à ±3 points.
- [ ] Les cas limites fonctionnent : livre à un seul niveau, livre sans palier B, pool presque épuisé.
- [ ] Chaque série contient au moins 2 questions à compléter, y compris à la ligne 7 (section 4.2).

**Tests de validation**
- `test/series/decouverte_test.dart` : déterminisme, absence de doublons, longueur, redistribution (ligne 1 sans palier B : 71 et 29 %), `NiveauEpuise`, au moins 2 questions à compléter par série à chaque ligne de 1 à 10.
- `test/proprietes/serie_prop_test.dart` : jamais de verset déjà vu, jamais hors du budget du niveau.

**Références** : GEN-04, GEN-05, GEN-07, GEN-08, section 4.2

#### LUM-051 · Construction des séries de révision
**Dev A · S · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-050, LUM-073 · **Bloque** : LUM-094
**Pourquoi P0** : la révision est la principale nouveauté par rapport au premier projet (on revoit enfin ses erreurs). Elle doit être prête pour J1.
**Travail à faire** : candidats = `RevisionItem` arrivés à échéance dans le livre. Longueur = au plus 10. Pour chaque verset, prendre si possible un patron différent du dernier servi, et ne jamais réutiliser une empreinte déjà servie (sinon changer la graine ou le patron).

**Critères d'acceptation**
- [ ] Aucune empreinte déjà servie n'est réutilisée.
- [ ] Le patron diffère du précédent quand une alternative existe.

**Tests de validation**
- `test/series/revision_test.dart`.

**Références** : GEN-09

#### LUM-052 · Tests de référence du générateur
**Dev A · S · Priorité P0 · J1** · `generateur`
**Dépend de** : LUM-043 à LUM-049 · **Bloque** : J1 (garde-fou contre les régressions)
**Pourquoi P0** : sans eux, une modification anodine peut changer toutes les questions sans que personne ne s'en aperçoive.
**Travail à faire** : générer 100 questions par patron sur le mini-corpus avec des graines fixes, les sérialiser dans `test/golden/*.json`, puis comparer à chaque exécution. Ajouter un script `tool/update_golden.dart`, à n'utiliser **que** si `generatorVersion` a changé.

**Critères d'acceptation**
- [ ] Toute différence fait échouer l'intégration continue.
- [ ] Le script de mise à jour refuse de s'exécuter si la version du générateur n'a pas changé.

**Tests de validation**
- `dart test -t golden`, sur la VM **et** dans Chrome.

**Références** : GEN-11

#### LUM-053 · Performance du générateur
**Dev A · S · Priorité P1 · J2** · `generateur` `qualite`
**Dépend de** : LUM-050, LUM-003 (Q6) · **Bloque** : —
**Pourquoi P1** : à vérifier avant la bêta, mais sans effet sur J1 si la tranche verticale est fluide.
**Travail à faire** : mesurer le temps de génération sur l'appareil Android de référence et dans Chrome. Optimiser si nécessaire : index SQLite, cache des entités par livre.

**Critères d'acceptation**
- [ ] Dans Chrome (navigateur de référence) : moins de 50 ms par question et moins de 300 ms par série. Sur le POCO X5 5G (appareil Android de référence, milieu de gamme) : seuils divisés par deux, soit moins de 25 ms et moins de 150 ms (Q6).

**Tests de validation**
- `apps/mobile/integration_test/perf_generateur_test.dart`, qui produit un rapport de temps.

**Références** : GEN-10

---

### E5 — Validateur des réponses libres `epic` `validateur`

#### LUM-060 · Normalisation et découpage de la saisie
**Dev B · S · Priorité P0 · J1** · `validateur`
**Dépend de** : LUM-040, LUM-013 (fonction `normaliser`), LUM-020 · **Bloque** : LUM-061
**Pourquoi P0** : c'est la première étape de toute correction. Une saisie mal normalisée est refusée à tort.
**Travail à faire** :
1. Normaliser la saisie avec la même fonction `normaliser` que le corpus.
2. Découper sur les espaces et sur l'apostrophe : « l'Éternel » devient `l` et `eternel`.
3. Retirer les mots vides, **sauf les négations**, qui restent toujours dans la liste.
4. Conserver la saisie d'origine pour l'afficher dans le retour.

**Critères d'acceptation**
- [ ] « L’ÉTERNEL, » et « leternel » donnent tous deux une forme qui correspond à `eternel` (le second avec une faute tolérée).
- [ ] « ne … point » est conservé.

**Tests de validation**
- `test/validateur/normalisation_saisie_test.dart` : 40 cas (majuscules, accents absents ou en trop, apostrophes droites et courbes, espaces multiples, ponctuation).

**Références** : VAL-01, VAL-02

#### LUM-061 · Distance de Damerau-Levenshtein et seuils
**Dev B · S · Priorité P0 · J1** · `validateur`
**Dépend de** : LUM-060 · **Bloque** : LUM-062, LUM-063
**Pourquoi P0** : c'est elle qui décide si une faute de frappe est tolérée.
**Travail à faire** :
1. Implémenter la distance de Damerau-Levenshtein, dans sa variante « alignement de chaînes optimal » : lettre insérée, supprimée, remplacée, ou deux lettres voisines inversées.
2. La table des seuils de la section 4.4 est lue dans `parametres.dart`. Le seuil dépend de la **longueur du mot attendu** et de la sévérité.

**Critères d'acceptation**
- [ ] Les valeurs de la table 4.4 sont respectées à chaque bord : 4/5 lettres et 8/9 lettres.

**Tests de validation**
- `test/validateur/distance_test.dart` : `distance("moise","mosie") = 1` (inversion), `distance("abraham","abram") = 2`, symétrie, distance nulle sur des mots identiques.
- `test/validateur/seuils_test.dart` : chaque cellule de la table 4.4.

**Références** : VAL-03, section 4.4

#### LUM-062 · Noms propres et noms voisins
**Dev B · S · Priorité P0 · J1** · `validateur`
**Dépend de** : LUM-061, LUM-022 · **Bloque** : LUM-064
**Pourquoi P0** : c'est le garde-fou contre la pire erreur possible : accepter le mauvais personnage.
**Travail à faire** :
1. Un nom propre attendu tolère **au plus une faute**, quelle que soit la sévérité.
2. **Règle anti-confusion** : refuser la saisie si sa distance à un **autre** nom du lexique est inférieure ou égale à sa distance au nom attendu.
3. Accepter sans faute les variantes du lexique du nom attendu.

**Critères d'acceptation**
- [ ] « Abram » est refusé quand « Abraham » est attendu, sauf dans un passage où le texte dit Abram, auquel cas c'est lui la forme attendue.
- [ ] « Saul » est refusé quand « Saül » est attendu, et inversement.
- [ ] « Marthe » est refusé quand « Marie » est attendue.
- [ ] « Jerusalem », sans accent, est accepté pour « Jérusalem ».

**Tests de validation**
- `test/validateur/noms_propres_test.dart` : les cas ci-dessus, plus 20 paires de noms voisins extraites automatiquement du lexique.

**Références** : VAL-04

#### LUM-063 · Trous multiples, garde-fous et retour à l'utilisateur
**Dev B · M · Priorité P0 · J1** · `validateur`
**Dépend de** : LUM-061, LUM-040 (structure de la réponse attendue d'une `Question`) · **Bloque** : LUM-064, LUM-065, LUM-094, LUM-098
**Pourquoi P0** : l'écran de retour en dépend directement.
**Travail à faire** :
1. Évaluer chaque trou séparément. Statut : tous justes = juste, sinon faux (D24) ; le résultat garde le détail par trou.
2. Dans un trou de plusieurs mots, l'ordre est ignoré en sévérité souple et exigé en sévérité normale ou stricte.
3. **Garde-fous** : une négation ajoutée ou absente donne un refus ; un nom propre en trop, différent de celui attendu, donne aussi un refus.
4. `ValidationResult` contient le statut, la réponse attendue (forme affichée), les mots manquants, les mots superflus qui changent le sens, et la référence du verset.

**Critères d'acceptation**
- [ ] Les deux statuts (juste, faux : D24) sont correctement attribués, avec le détail par trou.
- [ ] Les garde-fous refusent toujours, quelle que soit la sévérité.

**Tests de validation**
- `test/validateur/validation_test.dart` : 2 trous dont 1 juste donnent « faux », avec le trou juste signalé ; « il ne mourut point » contre « il mourut » donne un refus ; un ordre inversé est accepté en souple et refusé en strict.

**Références** : VAL-05 à 07

#### LUM-064 · Corpus de test du validateur
**Dev A et Dev B · M · Priorité P1 · J2** · `validateur` `contenu`
**Dépend de** : LUM-062, LUM-063 · **Bloque** : J2
**Pourquoi P1** : c'est la mesure de la qualité du validateur, pas une fonctionnalité en soi.
**Travail à faire** : écrire `test/fixtures/validateur_cas.yaml` avec au moins 300 cas, chacun avec la réponse attendue, la saisie, la sévérité, le statut attendu et une catégorie : faute de frappe, accent, homonyme, négation, ordre, paraphrase, réponse vide, réponse trop longue. **Une partie doit venir de vraies saisies**, recueillies pendant les tests de J1.

**Critères d'acceptation**
- [ ] 0 acceptation à tort dans les catégories « homonyme » et « négation ».
- [ ] Moins de 5 % de refus à tort au total.

**Tests de validation**
- `test/validateur/corpus_cas_test.dart` : parcourt le fichier et produit un rapport par catégorie.

**Références** : VAL-08

#### LUM-065 · Test de compatibilité entre les modèles
**Dev A et Dev B · M · Priorité P0 · J1** · `generateur` `validateur` `encouragements`
**Dépend de** : LUM-050, LUM-063, LUM-071, LUM-083, LUM-046 à LUM-049 (pour couvrir les 7 patrons) · **Bloque** : LUM-094
**Pourquoi P0** : chaque modèle peut être juste seul, mais faux une fois branché aux autres. Par exemple, le générateur attend « Fils » alors que le validateur compare à une autre forme, ou une erreur ne déclenche aucun message. Ce test garantit qu'ils parlent le même langage, sur le même jeu de données, **avant** la tranche verticale.
**Objectif** : vérifier automatiquement les 5 règles de compatibilité de la section 2.6.
**Travail à faire** :
1. Écrire un test qui, sur le mini-corpus **et** sur tout Marc, génère 1 000 séries (graines fixes, toutes les lignes de grille).
2. Pour chaque question :
   - **TROU_LIBRE** : le validateur **accepte** la réponse attendue, ainsi que chaque variante du lexique ;
   - **TROU_CHOIX, CHAPITRE, EPISODE, QUI, VF, ORDRE** : la bonne réponse est acceptée, et **chaque distracteur est refusé**.
3. Pour chaque statut obtenu (juste, faux), envoyer l'événement à la progression, puis vérifier que le moteur d'encouragement renvoie un message non vide, dont toutes les variables sont remplies (aucune accolade `{…}` ne reste).
4. Vérifier que toutes les questions d'une série portent la même version du corpus que le manifeste.
5. Vérifier la règle des 2 questions à compléter par série.
6. Ajouter un cas écrit à la main pour **Jean 3:16** : un trou sur « Fils » ; « fils », « Fils » et « fls » (une faute) sont acceptés selon la sévérité ; « Esprit » est refusé.

**Critères d'acceptation**
- [ ] Les 5 règles de la section 2.6 sont vérifiées sur 1 000 séries, sans aucune exception.
- [ ] Le cas Jean 3:16 passe.

**Tests de validation**
- `packages/domain/test/compatibilite/modeles_compatibles_test.dart`, exécuté sur la VM **et** dans Chrome : `dart test -p vm,chrome -t compatibilite`.
- Ajouté à l'intégration continue : un échec bloque toute pull request.

**Références** : section 2.6, GEN-01, VAL-05, ENC-05

---

### E6 — Progression et journal `epic` `progression`

#### LUM-070 · Événements et journal en ajout seul
**Dev B · S · Priorité P0 · J1** · `progression`
**Dépend de** : LUM-040 · **Bloque** : LUM-071, LUM-083, LUM-091, LUM-092, LUM-144
**Pourquoi P0** : c'est la source de vérité de toute la progression (décision D2). Tout le reste en est dérivé.
**Travail à faire** :
1. Les événements : `AnswerEvent`, `SeriesEvent` (STARTED, COMPLETED, ABANDONED), `MilestoneEvent`, `EncouragementShownEvent`, `BookResetEvent`. Chacun a un `eventId` (UUID v4), un `profileId`, un `deviceId`, un `occurredAt` (UTC) et des versions (corpus, générateur).
2. Définir l'interface `EventStore` : `append(event)`, `appendAll(events)` (ignore un `eventId` déjà présent, donc idempotent), `all()`, `byBook(livre)`. **Aucune méthode de modification ni de suppression.**
3. Fournir une implémentation en mémoire pour les tests.

**Critères d'acceptation**
- [ ] Ajouter deux fois le même événement ne crée pas de doublon.
- [ ] Aucune API de modification n'existe.

**Tests de validation**
- `test/journal/event_store_test.dart` : idempotence, ordre de lecture, sérialisation JSON de chaque type.

**Références** : DOM, D2

#### LUM-071 · Projections : versets vus, progression par livre, pourcentage et paliers
**Dev B · M · Priorité P0 · J1** · `progression`
**Dépend de** : LUM-070, LUM-008 (et l'interface `CorpusRepository` de LUM-040) · **Bloque** : LUM-072, LUM-073, LUM-095, LUM-100, LUM-065
**Pourquoi P0** : c'est ce que l'utilisateur voit (le pourcentage), et ce que le générateur consulte (les versets vus).
**Travail à faire** :
1. `projeter(evenements, corpus)` produit `EtatUtilisateur` : versets vus par livre, `BookProgress` par livre, paliers déjà affichés.
2. **Marquage** : chaque `AnswerEvent` marque **tous ses versets supports** comme vus, quel que soit le statut de la réponse. Les versets de contexte et les distracteurs ne sont jamais marqués.
3. **Pourcentage** = versets éligibles vus ÷ versets éligibles du livre. On garde la fraction exacte, et on n'affiche que la partie entière (par exemple 99,6 % s'affiche 99 %).
4. **Paliers** : on détecte le franchissement de 10, 25, 50, 75 et 100 % et on renvoie « palier à afficher », sauf si un `MilestoneEvent` existe déjà pour ce palier.
5. Un `BookResetEvent` fait ignorer les événements antérieurs pour ce livre.
6. Ajouter une version **incrémentale** (`appliquer(etat, evenement)`), qui doit donner le même résultat que la projection complète.

**Critères d'acceptation**
- [ ] Le résultat est identique quel que soit l'ordre d'arrivée des événements.
- [ ] La version incrémentale donne le même résultat que la projection complète.

**Tests de validation**
- `test/progression/projection_test.dart` : pourcentage, palier franchi une seule fois, réinitialisation, contexte non marqué.
- `test/proprietes/projection_prop_test.dart` (glados) : pour des journaux aléatoires, l'ordre ne change rien, l'incrémental égale le complet, et le pourcentage ne diminue jamais sans réinitialisation.

**Références** : PROG-01 à 04, DOM-01

#### LUM-072 · Niveaux, validation des séries, épuisement et livre couvert
**Dev B · M · Priorité P0 · J1** · `progression`
**Dépend de** : LUM-071, LUM-008 (niveaux et lignes de grille lus dans le corpus) · **Bloque** : LUM-074, LUM-094, LUM-096
**Pourquoi P0** : sans ces règles, il n'y a ni déverrouillage ni sentiment de progression.
**Travail à faire** : appliquer les règles de la section 4.5.
1. **Score d'une série** : 1 par réponse juste, 0 par réponse fausse, divisé par le nombre de questions (D24).
2. **Seuil de validation** selon la ligne de grille : 60 %, 70 % ou 75 %.
3. **Ouverture** : le niveau 1 est ouvert d'office. Le niveau N+1 s'ouvre après 2 séries validées au niveau N, ou quand le niveau N est épuisé.
4. **Niveau épuisé** : le générateur renvoie `NiveauEpuise`, ou bien le nombre de versets non vus du budget est inférieur au minimum.
5. **Livre couvert** : 100 % des versets éligibles ont été vus.
6. **États** : un niveau est verrouillé, ouvert, en cours, ou terminé (épuisé). Un livre est non commencé, en cours, ou couvert.
7. Il ne peut y avoir qu'**une** série de découverte en cours par livre et par niveau.

**Critères d'acceptation**
- [ ] Chaque transition d'état est couverte par un test.
- [ ] Un livre d'un seul niveau peut être entièrement couvert.

**Tests de validation**
- `test/progression/niveaux_test.dart` : un score de 69 % à la ligne 4 n'est pas validé, 70 % l'est ; deux validations ouvrent le niveau suivant ; un niveau épuisé ouvre le suivant même sans validation ; un livre d'un seul niveau peut atteindre 100 %.

**Références** : PROG-05 à 08, section 4.5

#### LUM-073 · Révision Leitner
**Dev B · M · Priorité P0 · J1** · `progression`
**Dépend de** : LUM-071 · **Bloque** : LUM-051, LUM-099, LUM-094
**À faire tôt** : avec LUM-014, c'est l'un des deux tickets de Dev B dont Dev A a besoin en J1 (pour LUM-051).
**Pourquoi P0** : c'est la réponse au principal défaut du premier projet (on ne revoyait jamais ses erreurs).
**Travail à faire** :
1. Une réponse **fausse en découverte** fait entrer le verset en boîte 1, avec une échéance à `occurredAt` + 1 jour.
2. En révision, une réponse acceptée fait passer à la boîte suivante, avec les intervalles 1, 3, 7, 14 et 30 jours. Le verset sort de la file après une réponse acceptée en boîte 5.
3. En révision, une réponse fausse renvoie en boîte 1.
4. `dus(livre, maintenant)` liste les versets arrivés à échéance. Une série de révision est proposée quand il y en a au moins 5.
5. La révision ne modifie ni le pourcentage ni l'ouverture des niveaux.
6. Les échéances sont calculées à partir de `occurredAt`, jamais de l'heure actuelle au moment du calcul : si l'utilisateur change l'heure de son appareil, rien n'est bloqué.

**Critères d'acceptation**
- [ ] Une simulation sur 60 jours donne les échéances attendues.
- [ ] Le pourcentage reste inchangé après une série de révision.

**Tests de validation**
- `test/progression/leitner_test.dart` : la simulation sur 60 jours avec une horloge factice (un verset réussi à chaque fois sort au 55e jour : 1+3+7+14+30) ; un échec en boîte 4 renvoie en boîte 1 ; la révision n'a aucun effet sur la couverture.

**Références** : PROG-09

#### LUM-074 · Interruption, abandon, réinitialisation et mise à jour du corpus
**Dev B · M · Priorité P1 · J1** · `progression`
**Dépend de** : LUM-072, LUM-040 (modèle `Series` et `FauxGenerateur`) · **Bloque** : LUM-113
**Pourquoi P1** : ce sont des cas rares, mais un bug ici fait perdre la progression. C'est le type de bug qui produit les pires avis sur Google Play.
**Travail à faire** :
1. **Série en cours** : enregistrer la `Series` complète (questions générées comprises) dès son démarrage. À la reprise, rouvrir sur la première question sans réponse.
2. **Abandon** : enregistrer `SeriesEvent ABANDONED`. La série n'est pas validée, et les questions sans réponse ne marquent aucun verset.
3. **Réinitialisation d'un livre** : demander deux confirmations, puis ajouter un `BookResetEvent`.
4. **Mise à jour du corpus** : les versets vus le restent. Un verset devenu non éligible sort du calcul. Une série commencée se termine avec ses questions déjà générées.

**Critères d'acceptation**
- [ ] Les cas limites de la section 11 de la feuille de route sont couverts par des tests.

**Tests de validation**
- `test/progression/cas_limites_test.dart` : arrêt au milieu d'une question, abandon, réinitialisation, mise à jour du corpus (avec deux mini-corpus de versions différentes), import par-dessus un profil existant.

**Références** : PROG-10 à 12

---

### E7 — Encouragements `epic` `encouragements`

#### LUM-080 · Guide éditorial
**Relecteur · S · Priorité P1 · J1** · `contenu`
**Dépend de** : — · **Bloque** : LUM-084
**Pourquoi P1** : il doit exister avant que quiconque rédige un message, mais il ne bloque pas le code.
**Travail à faire** : écrire `docs/guide_editorial.md`. Il couvre :
- le ton : encourageant, respectueux, vouvoiement, sans familiarité excessive ;
- la longueur : 140 caractères au maximum, et 60 pour un message affiché sous une question (section 4.6) ;
- les interdits : promesses doctrinales, jugement sur l'utilisateur, humour sur le texte biblique, citation qui ne soit pas un verset exact du corpus avec sa référence, et mention d'une confession ou d'une Église particulière ;
- des exemples à suivre et des contre-exemples.

**Critères d'acceptation**
- [ ] Le guide est validé par les deux développeurs et par un relecteur extérieur.

**Tests de validation** : relecture humaine.
**Références** : ENC-06

#### LUM-081 · Format de la banque, variables et rendu
**Dev B · S · Priorité P0 · J1** · `encouragements`
**Dépend de** : LUM-040 · **Bloque** : LUM-082, LUM-083, LUM-084
**Pourquoi P0** : la tranche verticale J1 doit afficher au moins un encouragement.
**Travail à faire** :
1. Définir le schéma de `data/encouragements/banque.yaml` : `id`, `trigger`, `conditions` (score_min, score_max, category, level_min, level_max, milestone, revisions_min), `text`, `reviewed_by`, `reviewed_on`, `active` (clés en anglais, D24).
2. Variables autorisées, en **liste fermée** : `{livre.formeNominale}`, `{livre.formeGenitive}`, `{livre.nomCourt}`, `{score}`, `{total}`, `{niveau}`, `{serie}`, `{pourcentage}`, `{categorie}`, `{revisionsDues}`. Le fonctionnement complet est décrit en section 4.6.
3. Le rendu remplace les variables. Une variable inconnue ou un message non relu **fait échouer le build** (via `corpus_tools encouragements check`).
4. La banque est intégrée dans `corpus.sqlite` (table `encouragements`).

**Critères d'acceptation**
- [ ] « Vous avez étudié {pourcentage} % {livre.formeGenitive}. » devient « Vous avez étudié 25 % de l'Évangile selon Marc. »

**Tests de validation**
- `test/encouragements/rendu_test.dart` : rendu correct, variable inconnue rejetée, message non relu rejeté.

**Références** : ENC-02, ENC-03

#### LUM-082 · Grammaires et énumération des combinaisons
**Dev B · M · Priorité P1 · J2** · `encouragements`
**Dépend de** : LUM-081 · **Bloque** : LUM-085
**Pourquoi P1** : apporte de la variété. Une banque de phrases entières suffit pour J1.
**Travail à faire** :
1. Dans `grammaires.yaml`, un message est une suite d'emplacements (`slots` : opening, observation, invitation), et chaque emplacement a une liste de fragments.
2. Le build **énumère toutes les combinaisons**, calcule leur empreinte et vérifie leur présence dans `expansions_relues.txt`. S'il en manque une, il échoue et produit `build/expansions_a_relire.txt`.
3. Limiter le nombre de combinaisons par grammaire à 200, pour que la relecture reste faisable.

**Choix technique : grammaire relue en entier, ou phrases entières seulement**
- **Grammaire relue en entier (retenue)**. **Pour** : beaucoup de variété pour peu de rédaction, et aucune phrase non relue n'est possible (PR-3). **Contre** : il faut relire toutes les combinaisons, d'où la limite de 200.

**Critères d'acceptation**
- [ ] Ajouter un fragment sans relire ses nouvelles combinaisons fait échouer le build.

**Tests de validation**
- `test/encouragements/grammaire_test.dart` : énumération complète, détection d'une combinaison non relue, limite de 200.

**Références** : ENC-04

#### LUM-083 · Sélection sans répétition
**Dev B · S · Priorité P1 · J1** · `encouragements`
**Dépend de** : LUM-081, LUM-070 · **Bloque** : LUM-098, LUM-065, LUM-094
**Pourquoi P1** : l'utilisateur ne doit pas voir le même message deux fois de suite, mais un choix simple suffit à J1.
**Travail à faire** : implémenter l'algorithme de la **section 4.6 b**, en 7 étapes : contexte, filtrage par événement et conditions, exclusion des 5 derniers messages affichés pour ce type (lus dans le journal via `EncouragementShownEvent`), repli générique **toujours** disponible, choix par `hash(eventId)`, remplissage des variables, puis enregistrement de l'affichage. Implémenter aussi la **règle de priorité** de la section 4.6 a : quand plusieurs événements arrivent ensemble, on affiche 2 messages au plus, dans l'ordre palier, niveau ouvert, série, niveau terminé.

**Critères d'acceptation**
- [ ] Aucune répétition dans une fenêtre de 5.
- [ ] Le choix est déterministe.
- [ ] Le repli est utilisé quand aucun message n'est admissible.
- [ ] Lors d'une fin de série qui franchit un palier et ouvre un niveau, seuls le message de palier et celui de niveau ouvert s'affichent.

**Tests de validation**
- `test/encouragements/selection_test.dart` : non-répétition, déterminisme, repli, conditions (`score_min`, `categorie`, `palier`).
- `test/encouragements/priorite_test.dart` : la règle des 2 messages au plus.

**Références** : ENC-05

#### LUM-084 · Rédaction de la banque d'encouragements
**Relecteurs · L, découpé par familles d'événements · Priorité P1 · J2** · `contenu`
**Dépend de** : LUM-080, LUM-081, LUM-014 (formes des livres) · **Bloque** : LUM-085
**Pourquoi P1** : contenu indispensable au lancement, mais une petite banque provisoire suffit pour J1.
**Travail à faire** : rédiger au moins 15 messages pour chacun des événements fréquents (question réussie, ratée, série validée, série non validée) ; au moins 5 par palier de couverture ; au moins 5 pour le niveau ouvert, le niveau terminé, la révision terminée et le retour après une absence.

**Critères d'acceptation**
- [ ] Les volumes sont atteints.
- [ ] Le guide éditorial est respecté.

**Tests de validation** : `corpus_tools encouragements check --stats` affiche les volumes par événement.
**Références** : ENC-01, ENC-07

#### LUM-085 · Relecture de la banque d'encouragements
**Relecteurs · M · Priorité P1 · J2** · `contenu`
**Dépend de** : LUM-084, LUM-082 · **Bloque** : J2
**Pourquoi P1** : il faut 100 % de messages relus avant la bêta (PR-3).
**Travail à faire** : relire chaque message de la banque et chaque combinaison produite par les grammaires (`expansions_relues.txt`) avec le guide éditorial (LUM-080) : ton, vouvoiement, accords avec les formes des livres, longueur. Corriger ou désactiver ce qui ne convient pas, puis renseigner `reviewed_by` et `reviewed_on`. Le relecteur n'est pas l'auteur du message.

**Critères d'acceptation**
- [ ] Chaque message et chaque combinaison porte `reviewed_by` et `reviewed_on`.
- [ ] Le contrôle est vert.

**Tests de validation** : `corpus_tools encouragements check`.
**Références** : ENC-02

---

### E8 — Application Flutter, Android et Web `epic` `app`

#### LUM-090 · Squelette de l'application
**Dev B · M · Priorité P0 · J1** · `app`
**Dépend de** : LUM-004, LUM-007 · **Bloque** : LUM-091, LUM-092, LUM-097, LUM-102, LUM-105, LUM-107, LUM-140
**Pourquoi P0** : c'est le point de départ de tout le front.
**Travail à faire** :
1. Configurer `apps/mobile` pour Android et le Web, avec `flutter_riverpod`, `go_router` et la localisation (`flutter_localizations`, fichiers ARB, français uniquement pour l'instant).
2. Déclarer les routes : `/` (accueil), `/livres`, `/livre/:id`, `/livre/:id/niveau/:n/serie`, `/livre/:id/revision`, `/parametres`, `/a-propos`, `/intro`.
3. Créer un thème clair et un thème sombre, en partant de la couleur de la marque Lumière (LUM-106).
4. Organiser le code : `lib/data/` (Drift), `lib/providers/`, `lib/ui/screens/`, `lib/ui/widgets/`.
5. Ajouter une gestion d'erreurs globale : un écran « Un problème est survenu » avec le bouton « Signaler » (courriel prérempli, Q1).

**Choix technique : Riverpod avec ou sans `riverpod_generator`**
- **Avec le générateur (recommandé)**. **Pour** : moins de code répétitif ; `build_runner` est déjà présent pour Drift. **Contre** : une génération de code de plus.

**Critères d'acceptation**
- [ ] L'application démarre sur l'émulateur Android et dans Chrome.
- [ ] Les URL Web sont propres et le bouton « précédent » du navigateur fonctionne.

**Tests de validation**
- `test/app/routes_test.dart` : chaque route s'affiche.
- `flutter test` et `flutter test --platform chrome`.

**Références** : CLI-02, CLI-09

#### LUM-091 · Couche données Android
**Dev B · M · Priorité P0 · J1** · `app` `android`
**Dépend de** : LUM-090, LUM-008, LUM-070 · **Bloque** : LUM-093, LUM-095, LUM-100, LUM-145
**Pourquoi P0** : sans elle, l'application ne peut ni lire le corpus ni enregistrer de réponses sur Android.
**Travail à faire** :
1. Déclarer `corpus.sqlite` dans les assets (d'abord le mini-corpus provisoire de LUM-008, remplacé par le vrai corpus dans LUM-094). Au démarrage, comparer sa version à celle de la copie locale et, si elle diffère, recopier le fichier dans le dossier de l'application (`path_provider`), puis l'ouvrir **en lecture seule**.
2. Créer `user.sqlite` avec Drift, en tâche de fond (`NativeDatabase.createInBackground`). Tables : `events` (journal), et des tables de cache des projections (facultatives, recalculables).
3. Écrire la migration initiale (version 1) et un test de migration.
4. Implémenter les interfaces `CorpusRepository` et `EventStore` sur Drift.

**Choix technique : deux bases séparées ou une seule**
- **Deux bases (retenu)**. **Pour** : une mise à jour du corpus ne touche jamais aux données de l'utilisateur ; le corpus reste en lecture seule. **Contre** : deux connexions à ouvrir, ce qui est négligeable.

**Critères d'acceptation**
- [ ] Mettre à jour l'application avec un nouveau corpus conserve tout le journal.

**Tests de validation**
- `test/data/android_corpus_copy_test.dart`.
- `test/data/migrations_test.dart` (avec `drift_dev schema`).
- `integration_test/mise_a_jour_corpus_test.dart` : installer le corpus v1, répondre à 3 questions, passer au corpus v2, puis vérifier que les 3 réponses sont toujours là.

**Références** : CLI-03

#### LUM-092 · Couche données Web
**Dev B · M · Priorité P0 · J1** · `app` `web`
**Dépend de** : LUM-090, LUM-008, LUM-070 · **Bloque** : LUM-093, LUM-103, LUM-100, LUM-095, LUM-145
**Pourquoi P0** : sans elle, pas de version Web. C'est le ticket le plus technique de l'application.
**Travail à faire** :
1. Placer dans `apps/mobile/web/` les fichiers `sqlite3.wasm` (tiré des versions publiées de `sqlite3.dart`, **même version** que le paquet Dart) et `drift_worker.js` (compilé à partir de `drift_worker.dart`, selon la documentation de Drift).
2. Ouvrir les bases avec `WasmDatabase.open`. Pour le corpus, utiliser `initializeDatabase` pour charger les octets de `corpus-<version>.sqlite` (d'abord le mini-corpus provisoire de LUM-008, puis le vrai corpus dans LUM-094), téléchargé une seule fois. Si la version change, recharger.
3. Créer la base utilisateur sous un autre nom.
4. Afficher dans les paramètres (en mode debug) le stockage choisi par Drift : OPFS ou IndexedDB.
5. Demander un stockage persistant (`navigator.storage.persist()` via `package:web`). S'il est refusé, afficher un bandeau unique qui conseille d'exporter une sauvegarde (LUM-100).
6. Pendant le premier téléchargement du corpus, afficher un écran de chargement avec une barre de progression.

**Choix technique : SQLite en WebAssembly, ou une autre base pour le Web (Hive, IndexedDB directement)**
- **SQLite WebAssembly via Drift (retenu)**. **Pour** : le **même code**, les mêmes requêtes et les mêmes tests sur Android et sur le Web. **Contre** : environ 1 Mo de WebAssembly à télécharger, et des en-têtes à configurer pour OPFS (LUM-103).
- **Autre base (écartée)** : il faudrait écrire et tester deux couches de données.

**Critères d'acceptation**
- [ ] Le jeu fonctionne dans Chrome, Firefox et Safari.
- [ ] Après un rechargement de la page, la progression est conservée.
- [ ] Sans réseau, après une première visite, l'application démarre si les fichiers sont en cache (à vérifier ; le comportement est documenté dans tous les cas).

**Tests de validation**
- `integration_test/web_persistance_test.dart`, exécuté avec `flutter drive ... -d chrome` : répondre, recharger, vérifier.
- Test manuel consigné dans le ticket sur Firefox et sur Safari (macOS et iPhone).

**Références** : CLI-03, section 5.2

#### LUM-093 · Calculs hors du fil d'interface
**Dev B · M · Priorité P1 · J1** · `app`
**Dépend de** : LUM-091, LUM-092, LUM-050 · **Bloque** : LUM-094
**Pourquoi P1** : sur un téléphone d'entrée de gamme, construire une série directement dans le fil d'interface ferait geler l'écran.
**Travail à faire** :
1. Sur Android, construire les séries et recalculer les projections complètes avec `Isolate.run`.
2. Sur le Web, où les Isolates n'existent pas, passer par le worker de Drift pour les requêtes, et découper la construction de série en étapes avec `await Future.delayed(Duration.zero)` entre deux questions. Si les mesures montrent encore des saccades, passer par un web worker dédié.
3. Ajouter un `provider` qui expose un état de chargement pendant le calcul.

**Critères d'acceptation**
- [ ] Aucune image perdue de plus de 50 ms pendant la construction d'une série sur l'appareil de référence.

**Tests de validation**
- Profilage avec Flutter DevTools, capture d'écran de la frise jointe au ticket.
- `integration_test/perf_serie_test.dart`.

**Références** : CLI-04

#### LUM-094 · Tranche verticale sur Marc (jalon J1)
**Dev A et Dev B · L, découpé en 094a (intégration Android) et 094b (intégration Web) · Priorité P0 · J1** · `app`
**Dépend de** : LUM-016, LUM-050, LUM-051, LUM-065, LUM-093, LUM-097, LUM-098, LUM-099, LUM-063, LUM-072, LUM-073, LUM-083, LUM-046 à LUM-049, LUM-033 à LUM-036 · **Bloque** : J2
**Pourquoi P0** : c'est la preuve que toute la chaîne fonctionne avant de passer à l'échelle. Si la qualité des questions de Marc n'est pas bonne, on corrige **avant** d'annoter 65 autres livres.
**Avant le scénario** : retirer les doublures (mini-corpus provisoire de LUM-008, `FauxGenerateur` de LUM-040) et brancher le vrai corpus (LUM-016) et le vrai générateur (LUM-050).
**Scénario à faire passer, sur Android et dans Chrome** :
1. Ouvrir l'application, choisir Marc, niveau 1.
2. Jouer une série complète, avec **au moins 5 réponses fausses** (c'est le seuil à partir duquel une révision est proposée, section 4.5).
3. Voir le retour de chaque question et l'encouragement de fin de série.
4. Voir le pourcentage de Marc augmenter.
5. Avancer l'horloge d'un jour (horloge de test), puis voir la révision proposée et la faire.
6. Faire apparaître les 7 patrons, si besoin à l'aide d'un écran de debug qui force la ligne de grille.
7. Fermer brutalement l'application au milieu d'une série, la rouvrir, et reprendre sur la même question.

**Critères d'acceptation**
- [ ] Le scénario passe sur Android et dans Chrome.
- [ ] Une revue de 50 questions générées sur Marc ne trouve aucune erreur bloquante.

**Tests de validation**
- `integration_test/j1_tranche_verticale_test.dart`, exécuté sur l'émulateur Android **et** dans Chrome.
- Tous les tests de `packages/domain` et `packages/corpus_tools` restent verts, y compris `dart test -t compatibilite` (LUM-065).

**Références** : jalon J1

#### LUM-095 · Écran catalogue des livres
**Dev B · S · Priorité P1 · J2** · `app`
**Dépend de** : LUM-071, LUM-091, LUM-092 · **Bloque** : LUM-101
**Pourquoi P1** : pour J1, un accès direct à Marc suffit. Le catalogue est nécessaire pour les 66 livres.
**Travail à faire** : afficher les 8 catégories, et pour chaque livre son nom, une barre de pourcentage, un badge « Couvert » à 100 % et le nombre de révisions dues. Le pourcentage se met à jour dès qu'une réponse est enregistrée, via un `provider` qui observe le journal.

**Critères d'acceptation**
- [ ] Les 66 livres sont listés dans l'ordre canonique.
- [ ] Les pourcentages sont exacts.

**Tests de validation**
- `test/ui/catalogue_test.dart`, un test de widget avec un journal factice.

**Références** : CLI-01

#### LUM-096 · Écran livre
**Dev B · S · Priorité P1 · J1** · `app`
**Dépend de** : LUM-072 · **Bloque** : LUM-101
**Pourquoi P1** : c'est l'écran qui affiche les niveaux. Une version simple suffit pour J1.
**Travail à faire** : pour J1, on y accède directement (Marc). Au jalon J2, on y accède depuis le catalogue (LUM-095). L'écran affiche la liste des niveaux avec leur état (verrouillé, ouvert, en cours, terminé), le score de la dernière série, le bouton « Continuer » ou « Nouvelle série », et le bouton de révision avec le nombre de versets dus.

**Critères d'acceptation**
- [ ] L'écran est conforme aux règles de LUM-072.
- [ ] Un niveau verrouillé explique comment l'ouvrir (« Validez 2 séries du niveau précédent »).

**Tests de validation**
- `test/ui/livre_test.dart`.

**Références** : CLI-01

#### LUM-097 · Écran question, avec ses 4 modes de réponse
**Dev B · L, découpé en 097a (choix), 097b (saisie), 097c (ordre) et 097d (vrai/faux) · Priorité P0 · J1** · `app`
**Dépend de** : LUM-090, LUM-040 (structure de `Question` et `FauxGenerateur`) · **Bloque** : LUM-098, LUM-104, LUM-094, LUM-101
**Pourquoi P0** : c'est l'écran principal du jeu.
**Travail à faire** :
1. **Commun** : la progression dans la série (« 3/12 »), le contexte affiché (versets voisins en gris), la référence cachée tant qu'on n'a pas répondu (sauf si le patron la donne), un bouton « Abandonner » avec confirmation.
2. **097a, choix** : des boutons larges, puis une validation.
3. **097b, saisie** : un champ par trou dans le verset ; la touche Entrée valide sur le Web ; la correction automatique du clavier est désactivée.
4. **097c, ordre** : une liste qu'on peut réordonner par glisser-déposer **et** avec des boutons ↑ et ↓ (accessibilité).
5. **097d, vrai ou faux** : deux grands boutons.

**Critères d'acceptation**
- [ ] Les 4 modes fonctionnent au toucher et au clavier.
- [ ] La réponse est enregistrée dans le journal au moment où on la valide.

**Tests de validation**
- `test/ui/question_choix_test.dart`, `question_saisie_test.dart`, `question_ordre_test.dart`, `question_vf_test.dart`.
- Exécution avec `flutter test` et avec `--platform chrome`.

**Références** : CLI-01, CLI-06

#### LUM-098 · Retour, bilan de série et encouragement
**Dev B · M · Priorité P0 · J1** · `app`
**Dépend de** : LUM-097, LUM-063, LUM-083 · **Bloque** : LUM-099, LUM-094, LUM-101
**Pourquoi P0** : c'est là que se jouent l'apprentissage (la correction) et la motivation (l'encouragement).
**Travail à faire** :
1. **Après chaque question** : le statut (couleur et icône, **jamais la couleur seule**), la réponse attendue, les mots manquants, la référence et le verset complet, puis un message d'encouragement court (60 caractères au plus, section 4.6 a).
2. **Fin de série** : le score, « validée » ou « non validée » avec le seuil, le pourcentage du livre avant et après, puis **2 messages d'encouragement au plus**, selon la priorité de la section 4.6 a (palier, niveau ouvert, série, niveau terminé).
3. Enregistrer `EncouragementShownEvent` et `MilestoneEvent`.

**Critères d'acceptation**
- [ ] Le statut est lisible sans les couleurs.
- [ ] Le message de palier ne s'affiche qu'une fois.

**Tests de validation**
- `test/ui/retour_test.dart` et `test/ui/bilan_test.dart`.

**Références** : CLI-01, VAL-07, ENC-01, ENC-05

#### LUM-099 · Interface de la série de révision
**Dev B · S · Priorité P1 · J1** · `app`
**Dépend de** : LUM-098, LUM-073, LUM-040 (`FauxGenerateur` pour les séries de révision) · **Bloque** : LUM-094, LUM-101
**Pourquoi P1** : la révision doit être visible dès J1, mais elle réutilise les écrans existants.
**Travail à faire** : ajouter un accès depuis l'accueil (« 7 versets à revoir ») et depuis l'écran livre. La série de révision réutilise l'écran question. Le bilan est propre à la révision : il indique combien de versets avancent d'une boîte, et ne parle pas de validation.

**Critères d'acceptation**
- [ ] La révision n'apparaît que lorsqu'au moins 5 versets sont dus.
- [ ] Le bilan est spécifique à la révision.

**Tests de validation**
- `test/ui/revision_test.dart`.

**Références** : PROG-09

#### LUM-100 · Export et import de la sauvegarde
**Dev B · M · Priorité P1 · J2** · `app`
**Dépend de** : LUM-091, LUM-092, LUM-071 · **Bloque** : LUM-113
**Pourquoi P1** : jusqu'aux comptes (J5), c'est le seul moyen de ne pas perdre sa progression (changement de téléphone, navigateur vidé). Après J5, elle reste utile à ceux qui ne veulent pas de compte.
**Travail à faire** :
1. Exporter le journal en JSON compressé (gzip), avec un en-tête (version du format, date, nombre d'événements, SHA-256 du contenu), sous le nom `lumiere-sauvegarde-AAAA-MM-JJ.json.gz`.
2. Sur Android, passer par la feuille de partage (`share_plus`). Sur le Web, proposer un téléchargement.
3. L'import passe par un sélecteur de fichier (`file_picker`). Il vérifie la somme de contrôle et la version, **fait l'union** avec le journal existant, puis affiche ce qui a été importé (« 312 réponses ajoutées »).
4. Refuser proprement un fichier corrompu ou d'une version inconnue.

**Critères d'acceptation**
- [ ] Un aller-retour Android → Web → Android conserve exactement le pourcentage et la révision.

**Tests de validation**
- `test/sauvegarde/export_import_test.dart` : un aller-retour égal, un fichier corrompu refusé, un import en double sans effet.
- Test manuel inter-plateformes consigné dans le ticket.

**Références** : CLI-05

#### LUM-101 · Accessibilité
**Dev B · M · Priorité P1 · J2** · `app` `qualite`
**Dépend de** : LUM-095 à LUM-099 · **Bloque** : J2
**Pourquoi P1** : une partie du public cible est âgée. La taille du texte et la lisibilité sont essentielles pour elle.
**Travail à faire** :
- le texte reste lisible jusqu'à 200 % sans être tronqué ;
- des libellés `Semantics` sur tous les boutons et sur les états (accepté, refusé) ;
- les contrastes sont conformes AA ;
- les cibles tactiles mesurent au moins 48 dp ;
- la navigation au clavier fonctionne sur le Web (Tab, Entrée, Échap) ;
- la remise en ordre est utilisable sans glisser-déposer.

**Critères d'acceptation**
- [ ] Un parcours complet est possible avec TalkBack, et avec un lecteur d'écran sur le Web.

**Tests de validation**
- `test/ui/accessibilite_test.dart`, qui utilise `meetsGuideline(androidTapTargetGuideline)`, `textContrastGuideline` et `labeledTapTargetGuideline`.
- Audit manuel avec TalkBack, consigné dans le ticket.

**Références** : CLI-06

#### LUM-102 · Introduction, paramètres, licences et page « À propos »
**Dev B · S · Priorité P1 · J2** · `app`
**Dépend de** : LUM-090, LUM-001, LUM-025 (attribution) · **Bloque** : LUM-114
**Pourquoi P1** : les mentions légales sont obligatoires avant la publication.
**Travail à faire** :
1. **Introduction** en 3 écrans : le principe, la révision, l'absence de compte avec le conseil de faire des sauvegardes.
2. **Paramètres** : taille du texte, thème, sauvegarde (LUM-100), réinitialisation d'un livre, « Signaler un problème », et l'interrupteur « Envoyer les rapports de plantage » (LUM-107), activé par défaut.
3. **À propos** :
   - Bible Louis Segond 1910 (domaine public), canon de 66 livres ;
   - « Références croisées : OpenBible.info, licence CC-BY » ;
   - licences des bibliothèques (`showLicensePage`) ;
   - version de l'application et du corpus ;
   - lien vers la politique de confidentialité.

**Critères d'acceptation**
- [ ] Toutes les mentions sont présentes, et l'introduction ne s'affiche qu'au premier lancement.

**Tests de validation**
- `test/ui/a_propos_test.dart` : le texte d'attribution est présent.

**Références** : CLI-01, D10

#### LUM-103 · Déploiement Web sur Cloudflare Pages
**Dev B · S · Priorité P1 · J1** · `deploiement` `web`
**Dépend de** : LUM-092 · **Bloque** : LUM-108, LUM-121, LUM-131, LUM-112, LUM-140
**Pourquoi P1, et en J1** : pouvoir ouvrir l'application sur n'importe quel téléphone par un simple lien facilite énormément les tests du binôme et des relecteurs, dès J1.
**Travail à faire** :
1. Créer le projet Cloudflare Pages, lié au dépôt `God-s-children/Lumi-re_apps` (Cloudflare demande l'accès à l'organisation GitHub).
2. Construire dans GitHub Actions (`flutter build web --release --wasm`), puis publier avec l'action officielle de Cloudflare. Pour le build de Flutter, c'est plus fiable que le build de Cloudflare.
3. Ajouter un fichier `web/_headers` :
   ```
   /*
     Cross-Origin-Opener-Policy: same-origin
     Cross-Origin-Embedder-Policy: require-corp
   /*.wasm
     Content-Type: application/wasm
   ```
4. Ajouter un fichier `web/_redirects` (copié lui aussi dans `build/web/`) pour que les URL de `go_router` renvoient vers `index.html` (`/* /index.html 200`).
5. Environnements : **aperçu** à chaque pull request, **production** à chaque tag `v*`.
6. Stocker les secrets (jeton Cloudflare, identifiant de compte) dans les secrets GitHub.

**Critères d'acceptation**
- [ ] Chaque pull request a une URL d'aperçu.
- [ ] Drift indique OPFS dans Chrome.
- [ ] Recharger une URL profonde (`/livre/Mark`) fonctionne.

**Tests de validation**
- Une étape de l'intégration continue fait un `curl -I` sur l'aperçu pour vérifier la présence des en-têtes COOP et COEP.
- Test manuel sur un téléphone Android et un iPhone (Safari), consigné dans le ticket.

**Références** : section 5.2

#### LUM-104 · Adaptation au Web
**Dev B · S · Priorité P1 · J2** · `app` `web`
**Dépend de** : LUM-097 · **Bloque** : LUM-111
**Pourquoi P1** : sans adaptation, l'application est étirée sur grand écran.
**Travail à faire** : limiter la largeur du contenu (environ 720 px) et le centrer ; ajouter des raccourcis clavier (Entrée pour valider, 1 à 5 pour choisir une réponse, Échap pour fermer) ; régler le titre de l'onglet et l'icône du site ; vérifier Safari sur iPhone (clavier, zoom au focus).

**Critères d'acceptation**
- [ ] L'application est confortable sur un écran de 1 440 px et sur un iPhone.

**Tests de validation**
- `test/ui/responsive_test.dart` : largeurs de 360, 768 et 1 440 px.
- Test manuel sur Safari iOS, consigné dans le ticket.

**Références** : CLI-01

#### LUM-105 · Chaîne de publication Android
**Dev B · M · Priorité P1 · J3** · `deploiement` `android`
**Dépend de** : LUM-090, LUM-106, LUM-107 · **Bloque** : LUM-115, LUM-120, LUM-111, LUM-112, LUM-140
**Pourquoi P1** : nécessaire à la bêta, pas à J1 ni à J2.
**Travail à faire** :
1. Générer la **clé d'envoi** (`keytool`) et la conserver à deux endroits sûrs : un coffre de mots de passe partagé, et les secrets GitHub, encodée en base64. **Jamais dans le dépôt.**
2. Configurer `android/app/build.gradle` : `signingConfigs` lus depuis l'environnement, `minifyEnabled`, `versionCode` passé par `--build-number`.
3. Vérifier le niveau d'API cible exigé par Google à ce moment-là.
4. Écrire `.github/workflows/release.yml` : sur un tag `v*`, construire l'AAB signé et l'envoyer comme artefact. L'envoi vers la piste se fait à la main.
5. Activer **Play App Signing** lors du premier envoi.
6. Ajouter à `release.yml` l'envoi des symboles et du mapping de l'offuscation à Sentry (commande préparée par LUM-107).

**Critères d'acceptation**
- [ ] Un tag produit un AAB signé, accepté par la Play Console sur la piste interne.

**Tests de validation**
- Envoi sur la piste de **test interne** et installation sur un téléphone.

**Références** : section 5.1

#### LUM-106 · Identité de l'application
**Dev B, avec décision commune · S · Priorité P0 · J2** · `app` `decision`
**Dépend de** : LUM-003 · **Bloque** : LUM-105, LUM-114
**Pourquoi P0** : l'**identifiant d'application ne pourra jamais être changé** après la première publication sur Google Play. C'est une décision irréversible : on la prend une fois, posément.
**Travail à faire** :
1. Choisir l'`applicationId`, par exemple `org.godschildren.lumiere`. Vérifier qu'il n'existe pas déjà sur Google Play.
2. Fixer le nom affiché : « Lumière », ou « Lumière – Quiz biblique » si le nom seul est déjà pris sur Google Play.
3. Créer l'icône adaptative Android (`flutter_launcher_icons`), le favicon et les icônes du manifeste Web, ainsi que l'écran de démarrage (`flutter_native_splash`).
4. Choisir la couleur principale de la marque et la reporter dans le thème (LUM-090).

**Critères d'acceptation**
- [ ] L'`applicationId` est validé par écrit par les deux développeurs (`docs/decisions/D18-application-id.md`).
- [ ] Les icônes sont nettes sur Android et sur le Web.

**Tests de validation**
- Installation sur un appareil, puis vérification visuelle sur l'écran d'accueil du téléphone et dans l'onglet du navigateur.

**Références** : section 5.1

#### LUM-107 · Rapports de plantage (Sentry, Android et Web)
**Dev B · M · Priorité P1 · J2** · `app` `qualite`
**Dépend de** : LUM-090, LUM-003 (Q1) · **Bloque** : LUM-105, LUM-114, LUM-120
**Pourquoi P1** : pendant la bêta et après le lancement, c'est le seul moyen de voir les plantages que les utilisateurs ne signalent pas. Ce n'est pas nécessaire pour J1, où vous testez vous-mêmes.
**Objectif** : recevoir automatiquement chaque plantage, sur Android et sur le Web, sans collecter de donnée personnelle.
**Choix technique**

| Option | Pour | Contre | Verdict |
| --- | --- | --- | --- |
| **Sentry, offre gratuite « Developer »** | **Un seul outil pour Android et le Web** (`sentry_flutter`). Gratuit : l'offre Developer est gratuite sans limite de durée, mais ne compte qu'**un seul utilisateur** et 5 000 erreurs par mois. Regroupement des erreurs, alertes par courriel | Un seul compte. Les deux développeurs reçoivent les alertes via une adresse commune (par exemple `dev@…`). Au-delà, l'offre Team coûte 26 $ par mois (facturation annuelle), avec des utilisateurs illimités | ✅ **Retenu** |
| Firebase Crashlytics | Gratuit, très répandu sur Android | **Ne couvre pas le Web** : il faudrait un second outil pour le site. Projet Firebase à gérer | ❌ |
| Les deux (Crashlytics pour Android, Sentry pour le Web) | Gratuit pour chaque plateforme | Deux tableaux de bord et deux configurations | ❌ |

**Travail à faire** :
1. Créer le compte Sentry et un projet « lumiere-flutter ». Stocker le DSN (l'adresse d'envoi des rapports) dans les secrets GitHub, injecté avec `--dart-define=SENTRY_DSN=…`. Il n'est **jamais écrit en dur** dans le code.
2. Initialiser avec `SentryFlutter.init` dans `main.dart` en réglant les options suivantes :
   - `sendDefaultPii = false` : aucune adresse IP, aucun identifiant ;
   - `environment` : `dev`, `beta` ou `prod` ;
   - `release` : `lumiere@<version>+<build>` ;
   - `tracesSampleRate = 0`, pour rester dans le quota gratuit ;
   - session replay désactivé ;
   - un filtre `beforeSend` qui retire tout texte saisi par l'utilisateur.
3. Ne **jamais** joindre au rapport le contenu du journal, les réponses saisies ou l'identifiant de profil. Seuls partent l'erreur, la trace, la version, l'appareil et le navigateur.
4. Ajouter l'interrupteur « Envoyer les rapports de plantage » dans les paramètres (LUM-102), activé par défaut et respecté immédiatement.
5. Sur le Web, envoyer les *source maps* à Sentry dans le workflow de déploiement de LUM-103, pour avoir des traces lisibles. Sur Android, préparer la commande d'envoi des symboles et du mapping de l'offuscation ; LUM-105 l'ajoute à `release.yml` quand il le crée.
6. Créer une règle d'alerte : un courriel pour toute nouvelle erreur en `beta` ou en `prod`.
7. Mettre à jour la politique de confidentialité et le formulaire « Sécurité des données » (LUM-114).

**Critères d'acceptation**
- [ ] Un plantage provoqué volontairement (bouton caché en mode debug) apparaît dans Sentry, avec une trace lisible, depuis Android **et** depuis le Web.
- [ ] Aucun rapport ne contient d'adresse IP, de texte saisi ni d'identifiant de profil (vérifié sur 3 rapports).
- [ ] Une fois l'interrupteur désactivé, plus aucun rapport n'est envoyé.

**Tests de validation**
- `test/crash/sentry_filter_test.dart` : `beforeSend` retire bien les champs interdits.
- `test/crash/opt_out_test.dart` : désactivé, aucun envoi (client Sentry factice).
- Test manuel sur les environnements `beta` Android et Web, avec captures d'écran de Sentry jointes au ticket.

**Références** : Q1, CLI-08

#### LUM-108 · Nom de domaine : achat et branchement du site
**Dev B · S · Priorité P0 · J3** · `deploiement` `web` `decision`
**Dépend de** : LUM-003, LUM-103 · **Bloque** : LUM-114, LUM-131, LUM-132, LUM-141
**Pourquoi P0** : l'application Web est publiée sur votre domaine dès le lancement. La politique de confidentialité, demandée par Google Play, doit aussi avoir une adresse stable. À partir de J5, le site et le serveur **doivent** être sur le même domaine pour que la connexion fonctionne sur le Web. Le faire pendant J3 laisse le temps à la propagation DNS et aux certificats.
**Objectif** : posséder le domaine, servir le site en HTTPS dessus, et avoir une adresse électronique de contact.
**Travail à faire** :
1. **Choisir le nom** : court, facile à dicter, sans tiret si possible. Exemples à vérifier : `lumiere-bible.fr`, `lumierebible.com`, `quizlumiere.fr`. Vérifier aussi qu'aucune marque déposée proche n'existe (recherche sur le site de l'INPI).
2. **Choisir l'extension** :
   - **.fr** : réservé aux particuliers et organismes résidant dans l'Union européenne, ce qui est rassurant pour un public francophone ;
   - **.com** : international.
   Le choix est consigné dans `docs/decisions/D22-nom-de-domaine.md`.
3. **Acheter** le domaine **au nom de l'équipe**, avec une adresse électronique partagée, pas l'adresse personnelle d'un seul développeur. Activer le renouvellement automatique et la double authentification du compte du registraire.
4. **DNS chez Cloudflare** (le site y est déjà) :
   - le domaine racine `<domaine>` pointe vers le projet Cloudflare Pages (domaine personnalisé) ;
   - `www.<domaine>` redirige vers `<domaine>` ;
   - `api.<domaine>` est réservé pour J5 (LUM-141).
5. **Adresse de contact** : créer `contact@<domaine>` avec le **routage de courriels de Cloudflare** (gratuit), qui fait suivre les messages vers vos boîtes. Elle servira au support (LUM-132), à la fiche Google Play et à la suppression de compte (LUM-147).
6. Publier la **politique de confidentialité** à l'adresse `https://<domaine>/confidentialite` (LUM-114).

**Choix technique : registraire**
| Option | Pour | Contre |
| --- | --- | --- |
| **Cloudflare Registrar (recommandé si l'extension choisie y est proposée)** | Domaine vendu au prix coûtant, DNS et site déjà chez Cloudflare, un seul compte | Toutes les extensions ne sont pas proposées : vérifier `.fr` au moment de l'achat |
| Un registraire français (OVHcloud, Gandi…) | Propose `.fr`, support en français | Un compte de plus. Il faut pointer les serveurs DNS vers Cloudflare |

**Critères d'acceptation**
- [ ] Le domaine appartient au compte de l'équipe, et le renouvellement automatique est actif.
- [ ] `https://<domaine>` affiche l'application avec un certificat valide, et `www` redirige vers le domaine racine.
- [ ] Un courriel envoyé à `contact@<domaine>` arrive chez les deux développeurs.
- [ ] Les en-têtes COOP et COEP sont présents sur le domaine personnalisé (comme pour LUM-103).

**Tests de validation**
- `curl -I https://<domaine>` : code 200, et les en-têtes COOP et COEP sont présents.
- `curl -I https://www.<domaine>` : code 301 vers `https://<domaine>`.
- Envoi d'un courriel de test à `contact@<domaine>`.

**Références** : section 5.2, Q9

---

### E9 — Tests internes et qualité `epic` `qualite`

#### LUM-110 · Relecture théologique d'un échantillon de questions
**Relecteurs · L, découpé par livre · Priorité P0 · J3** · `contenu` `qualite`
**Dépend de** : J2 (tous les livres construits), LUM-028 · **Bloque** : LUM-120, LUM-115
**Pourquoi P0** : c'est le principal risque du projet (R2). Une question fausse sur la Bible coûte la confiance des utilisateurs.
**Travail à faire** :
1. Ajouter une commande `corpus_tools questions-sample` qui génère, pour chaque livre de palier B, 30 questions par patron, et pour chaque livre de palier A, 10 questions, puis les exporte en CSV.
2. Le relecteur classe chaque question : OK, mineure (formulation) ou **bloquante** (fausse, ambiguë, contresens).
3. Chaque erreur bloquante est remontée **à sa cause** (règle, annotation, lexique) et corrigée **là**, jamais en retouchant la question elle-même.

**Critères d'acceptation**
- [ ] Moins de 2 % d'erreurs bloquantes après correction.
- [ ] Les CSV sont versionnés dans `docs/relectures/questions/`.

**Tests de validation**
- `corpus_tools questions-report` calcule les taux par livre et par patron.

**Références** : P9-L1, R2

#### LUM-111 · Matrice d'appareils et de navigateurs
**Dev A et Dev B · M · Priorité P1 · J3** · `qualite`
**Dépend de** : LUM-104, LUM-105 · **Bloque** : LUM-120, LUM-115
**Pourquoi P1** : un bug propre à un appareil ne doit pas être découvert par les testeurs.
**Travail à faire** : exécuter le scénario de LUM-094, étendu aux 66 livres, sur :
- un Android d'entrée de gamme (2 à 3 Go de RAM), un Android récent, une tablette Android ;
- Chrome, Firefox et Edge sur ordinateur ;
- Safari sur macOS ;
- Safari sur iPhone ;
- Chrome sur Android.

**Critères d'acceptation**
- [ ] Le parcours est complet sur chaque cible, et chaque anomalie a son propre ticket.

**Tests de validation**
- Matrice remplie dans `docs/qualite/matrice.md`.

**Références** : P9-L2

#### LUM-112 · Poids, mémoire et temps de démarrage
**Dev B · S · Priorité P1 · J3** · `qualite`
**Dépend de** : LUM-003, LUM-105, LUM-103 · **Bloque** : —
**Pourquoi P1** : un premier chargement trop long sur le Web fait fuir les visiteurs.
**Travail à faire** : mesurer, sur les appareils de référence (Q6), la taille de l'application installée, la mémoire utilisée pendant une série et le temps de démarrage à froid sur Android ; sur le Web, le poids téléchargé au premier chargement (WebAssembly, corpus) et le temps avant la première question. Optimiser si besoin (compression, chargement différé du corpus, suppression des ressources inutiles), puis consigner les résultats dans `docs/qualite/performances.md`.

**Critères d'acceptation**
- [ ] L'application Android pèse moins de 50 Mo une fois installée.
- [ ] Elle démarre en moins de 3 secondes sur un appareil d'entrée de gamme, soit moins de 1,5 seconde sur le POCO X5 5G de référence (Q6).
- [ ] Le premier chargement Web (corpus compris) est mesuré sur une connexion 4G simulée, et un objectif est consigné.

**Tests de validation**
- `flutter build appbundle --analyze-size`.
- Lighthouse et l'onglet réseau de Chrome DevTools, avec les résultats joints au ticket.

**Références** : CLI-07

#### LUM-113 · Tests de robustesse
**Dev A et Dev B · M · Priorité P1 · J3** · `qualite`
**Dépend de** : LUM-074, LUM-100 · **Bloque** : LUM-120, LUM-115
**Pourquoi P1** : ce sont des cas rares, mais ce sont eux qui font perdre une progression, et donc des utilisateurs.
**Travail à faire** : écrire les tests automatiques des cas ci-dessous quand c'est possible, et une liste de vérification manuelle pour les autres (mode avion réel, stockage du navigateur vidé, deux onglets). Pour deux onglets Web ouverts, vérifier que Drift partage bien la base entre onglets, ou à défaut afficher un message qui demande de fermer l'autre onglet. Chaque anomalie trouvée donne un ticket.

**Critères d'acceptation**
- [ ] Ces cas passent : arrêt brutal pendant une question, mode avion, changement d'heure et de fuseau, import d'une sauvegarde, stockage du navigateur vidé (avec le message adéquat), deux onglets Web ouverts en même temps.
- [ ] Aucun bloqueur ne reste ouvert.

**Tests de validation**
- `integration_test/robustesse_test.dart`, plus une liste de vérification manuelle dans `docs/qualite/robustesse.md`.

**Références** : P9-L4

#### LUM-114 · Fiche Google Play, politique de confidentialité, sécurité des données
**Dev A · S · Priorité P1 · J3** · `qualite` `android`
**Dépend de** : LUM-003, LUM-106, LUM-102, LUM-107, LUM-108 · **Bloque** : LUM-120, LUM-147
**Pourquoi P1** : Google bloque toute piste de test si ces éléments manquent.
**Travail à faire** :
1. **Fiche** : titre (au plus 30 caractères), description courte (au plus 80), description longue avec les mots-clés « quiz biblique », « Bible en français », « Louis Segond », « étude biblique », captures d'écran, icône, image de présentation. Mentionner le canon de 66 livres.
2. **Politique de confidentialité** : une page publiée sur le site, à l'adresse `https://<domaine>/confidentialite` (LUM-108). Elle indique que la progression reste sur l'appareil ou dans le navigateur. Elle précise aussi que des **rapports de plantage** (informations techniques : modèle d'appareil, version, trace de l'erreur, sans nom ni adresse électronique) sont envoyés à Sentry, qu'ils servent seulement à corriger les bugs, et qu'on peut les désactiver dans les paramètres.
3. **Formulaire « Sécurité des données »** : déclarer les **diagnostics de plantage**, collectés pour la « surveillance des performances et des plantages », non partagés à des fins publicitaires, chiffrés en transit, et facultatifs via le paramètre de l'application. Le formulaire doit rester cohérent avec la politique.
4. **Classification du contenu** : remplir le questionnaire IARC.
5. **Public cible** : il ne s'agit pas d'une application destinée aux enfants (sinon, les règles « Familles » de Google s'appliquent ; à décider explicitement).

**Critères d'acceptation**
- [ ] La Play Console n'affiche plus aucun avertissement bloquant.

**Tests de validation** : relecture croisée, puis vérification dans le tableau de bord de la Play Console.
**Références** : P9-L5

#### LUM-115 · Builds signés et kit de recrutement
**Dev A et Dev B · S · Priorité P1 · J3** · `beta`
**Dépend de** : LUM-105, LUM-110, LUM-111, LUM-113 · **Bloque** : LUM-120, LUM-122
**Pourquoi P1** : c'est la dernière étape avant d'inviter des inconnus.
**Travail à faire** :
1. Produire l'AAB signé `v0.9.0`.
2. Rédiger le kit de recrutement : un texte par canal (en français, et en anglais pour les canaux anglophones), les instructions d'inscription Android, le lien de la bêta Web.
3. Préparer la liste de tâches pour les testeurs : une série sur Marc, une série ratée puis la révision le lendemain, un livre court (Jude), un évangile, un export puis un import de sauvegarde.
4. Créer le formulaire de retour (Google Forms ou Tally, gratuits).

**Critères d'acceptation**
- [ ] Le kit est relu, et le formulaire est testé par un des développeurs.

**Tests de validation** : un des développeurs suit le kit de bout en bout comme s'il était un testeur.
**Références** : section 17 de la feuille de route

---

### E10 — Bêta `epic` `beta`

#### LUM-120 · Test fermé Google Play
**Dev A · S · Priorité P0 · J3** · `beta` `android`
**Dépend de** : LUM-005, LUM-105, LUM-107, LUM-110, LUM-111, LUM-113, LUM-114, LUM-115 · **Bloque** : LUM-122
**Pourquoi P0** : avec un compte personnel, c'est **obligatoire** avant toute mise en production. Les 14 jours ne commencent qu'une fois la piste en place.
**Travail à faire** :
1. Créer la piste de test fermé et y envoyer l'AAB `v0.9.0`.
2. Créer un Google Group « lumiere-testeurs » et l'associer à la piste.
3. **Attendre que Google ait validé la piste** avant de diffuser le lien. Sinon, les testeurs voient une erreur.
4. Récupérer le lien d'inscription officiel.

**Critères d'acceptation**
- [ ] Un compte de test (extérieur au binôme) peut s'inscrire et installer l'application depuis Google Play.

**Tests de validation** : inscription d'essai avec un compte Gmail de test.
**Références** : section 17 de la feuille de route

#### LUM-121 · Bêta Web
**Dev B · S · Priorité P1 · J3** · `beta` `web`
**Dépend de** : LUM-103 · **Bloque** : LUM-122
**Pourquoi P1** : elle élargit le nombre de testeurs, notamment les utilisateurs d'iPhone, mais elle ne compte pas pour le quota Google.
**Travail à faire** : publier le tag `v0.9.0` en production Web, avec une mention « Bêta » visible et un lien vers le formulaire de retour dans les paramètres.

**Critères d'acceptation**
- [ ] L'URL publique fonctionne, avec la mention « Bêta » et le lien vers le formulaire.

**Tests de validation** : ouverture de l'URL sur un iPhone et sur un ordinateur.

**Références** : section 17 de la feuille de route (bêta Web), P10-L2

#### LUM-122 · Publication sur les 12 canaux de recrutement
**Dev A et Dev B · M · Priorité P0 · J3** · `beta`
**Dépend de** : LUM-120, LUM-121, LUM-115 · **Bloque** : LUM-123, LUM-124
**Pourquoi P0** : sans testeurs, pas de quota, donc pas de mise en production.
**Travail à faire** : publier, en respectant les règles de chaque communauté et en honorant les échanges « test contre test », sur :
1. `r/AndroidClosedTesting`
2. `r/TestMyApp`
3. `r/alphaandbetausers`
4. `r/betatests`
5. `r/droidapptesters`
6. Testers Community (pack gratuit)
7. Les serveurs Discord d'entraide au bêta-test (SnapMonk, T/R QA & Launch Lab, et le serveur japonais pour le quota seulement)
8. Les groupes Facebook anglophones « Android Closed Testing »
9. Les groupes Facebook chrétiens francophones, **après accord des administrateurs**
10. Betabound
11. Le forum Frandroid
12. Indie Hackers

Ne **pas** publier sur `r/androiddev` ni `r/iOSProgramming`.

**Critères d'acceptation**
- [ ] Au moins 15 inscriptions effectives sur Google Play, en 7 jours au plus.

**Tests de validation** : le tableau de suivi (LUM-123).
**Références** : section 17 de la feuille de route

#### LUM-123 · Suivi des inscriptions pendant 14 jours
**Dev A · M · Priorité P0 · J3** · `beta`
**Dépend de** : LUM-122 · **Bloque** : LUM-130
**Pourquoi P0** : si le nombre de testeurs passe sous 12, le compteur des 14 jours peut être remis à zéro.
**Travail à faire** :
1. Tenir un tableau avec une ligne par testeur : invité le, inscrit le, a installé, retours, parti le.
2. Le vérifier chaque jour, relancer les inscriptions manquantes au bout de 48 heures, et remplacer tout départ dans la journée.
3. Encourager une vraie utilisation (la liste de tâches du kit) : Google tient aussi compte de l'engagement.
4. Faire des captures d'écran de la Play Console aux jours 1, 7 et 14 (preuve du quota).

**Critères d'acceptation**
- [ ] Au moins 12 testeurs inscrits **sans interruption** pendant 14 jours, avec la preuve dans `docs/beta/`.

**Tests de validation** : les captures de la Play Console.
**Références** : section 17 de la feuille de route

#### LUM-124 · Traitement des retours et build correctif
**Dev A et Dev B · M · Priorité P0 · J3** · `beta`
**Dépend de** : LUM-122 · **Bloque** : LUM-130, LUM-131
**Pourquoi P0** : la bêta n'a de sens que si on corrige ce qu'elle révèle.
**Travail à faire** : trier chaque retour (bug, contenu, idée), créer un ticket par anomalie, corriger les bloqueurs, publier un AAB `v0.9.x` (le compteur de testeurs n'est pas remis à zéro par un nouveau build sur la même piste) et mettre à jour le Web.

**Critères d'acceptation**
- [ ] Il ne reste aucun bloqueur ouvert.
- [ ] Une synthèse des retours est rédigée dans `docs/beta/synthese.md`.

**Tests de validation** : tous les tests de l'intégration continue sont verts sur la version corrigée, et le scénario J1 repasse.
**Références** : section 17 de la feuille de route

---

### E11 — Lancement public `epic`

#### LUM-130 · Demande d'accès à la production Google Play
**Dev A · S · Priorité P0 · J4** · `deploiement` `android`
**Dépend de** : LUM-123, LUM-124 · **Bloque** : J4
**Pourquoi P0** : c'est le lancement.
**Travail à faire** : répondre au questionnaire de Google (déroulement du test, retours reçus, modifications faites, préparation à la production) à partir de `docs/beta/synthese.md`. Une fois l'accès accordé, promouvoir l'AAB `v1.0.0` en production, éventuellement par paliers (par exemple 20 %, puis 100 %).

**Critères d'acceptation**
- [ ] L'application est publique sur Google Play.

**Tests de validation** : installation depuis Google Play sur un appareil qui n'a jamais été testeur.

**Références** : P11-L1, section 17 de la feuille de route

#### LUM-131 · Mise en ligne du site Web
**Dev B · S · Priorité P0 · J4** · `deploiement` `web`
**Dépend de** : LUM-103, LUM-108, LUM-124 · **Bloque** : J4
**Pourquoi P0** : c'est le lancement du Web, et l'accès des utilisateurs d'iPhone.
**Travail à faire** : retirer la mention « Bêta », taguer `v1.0.0`, et vérifier que la production répond sur `https://<domaine>` (branché par LUM-108), la redirection de `www` comprise.

**Critères d'acceptation**
- [ ] La version Web correspond à la version Android `v1.0.0`.

**Tests de validation** : le scénario J1 joué sur l'URL de production.

**Références** : P11-L2, section 5.2

#### LUM-132 · Support et checklist de maintenance
**Dev A · S · Priorité P1 · J4** · `deploiement`
**Dépend de** : LUM-108 · **Bloque** : —
**Pourquoi P1** : nécessaire dès les premiers utilisateurs, mais sans effet sur la publication elle-même.
**Travail à faire** : mettre en service l'adresse de support `contact@<domaine>` (créée avec le domaine dans LUM-108) et la citer dans la fiche Google Play et la page « À propos ». Écrire `docs/runbooks/maintenance.md` : procédure de publication d'une nouvelle version du corpus, d'une correction d'annotation, d'un nouvel encouragement, et vérification mensuelle des avis Google Play.

**Critères d'acceptation**
- [ ] Le canal de support est en place, et le runbook est relu.

**Tests de validation** : envoyer un message de test au canal de support, puis faire relire le runbook par l'autre développeur, qui le suit à blanc pour une fausse mise à jour du corpus.

**Références** : P11-L3

---

### E12 — Comptes et synchronisation (jalon J5) `epic` `serveur` `compte`

**Objectif de l'epic** : permettre à un utilisateur **qui le souhaite** de se connecter avec son compte Google et de retrouver sa progression sur son téléphone et sur le Web. L'application reste **entièrement utilisable sans compte**. Le serveur ne fait que **stocker et redistribuer** les événements du journal : il ne génère ni ne corrige rien.

**Architecture cible**
```
Application (Android / Web)                     Instance Oracle Cloud A1 (ARM64, région UE)
  journal local (user.sqlite)                   ┌───────────────────────────────────────────┐
  ── HTTPS ──>  api.<domaine>  ──────────────>  │ Caddy (HTTPS automatique, Let's Encrypt)  │
                                                │   └─> API Dart (Shelf), conteneur         │
                                                │         └─> PostgreSQL, conteneur          │
                                                │             (jamais exposé à Internet)    │
                                                └───────────────────────────────────────────┘
                                                  sauvegarde chiffrée quotidienne ─> stockage externe
```

**Prérequis communs** : un **nom de domaine** (Q9) pour `api.<domaine>`, avec le site Web servi sur le même domaine (par exemple `lumiere.<domaine>` ou `<domaine>`). C'est indispensable pour les cookies de session sur le Web (LUM-143). Le domaine est acheté et branché dès le lancement (LUM-108).

**Chemin** : 140 → 143 ; 141 → 148 ; 142 → 143 → 144 → 145 → 146 → 147 ; 148 et 147 → 149.

#### LUM-140 · Connexion Google : choix et preuve de faisabilité sur Android et sur le Web
**Dev B · M · Priorité P0 · J5** · `compte` `decision`
**Dépend de** : LUM-090, LUM-103, LUM-105 (empreinte du certificat de signature) · **Bloque** : LUM-143, LUM-146
**Pourquoi P0** : c'est le point le plus risqué de J5. Sur le Web, les en-têtes qui donnent le stockage rapide (COOP et COEP, LUM-103) **peuvent empêcher la fenêtre de connexion de Google de fonctionner**. Il faut le prouver ou le contourner **avant** de construire le reste.

**Choix de la méthode de connexion**
| Option | Pour | Contre | Verdict |
| --- | --- | --- | --- |
| **Connexion Google uniquement** | Aucun mot de passe à stocker, aucun service d'envoi de courriels, quasiment tous les utilisateurs Android ont un compte Google | Un utilisateur sans compte Google ne peut pas synchroniser (il garde le mode local et la sauvegarde manuelle) | ✅ **Retenu** |
| Lien magique par courriel | Fonctionne pour tout le monde | Il faut un service d'envoi de courriels, gérer la délivrabilité (spams) et sécuriser des liens | Pour plus tard, si des utilisateurs le demandent |
| Courriel et mot de passe | Classique | Stockage de mots de passe (hachage, réinitialisation, fuites) : trop de risques pour un binôme | ❌ |

Sans application iPhone native, la règle de l'App Store sur la connexion Apple ne s'applique pas.

**Travail à faire** :
1. Créer un projet Google Cloud « Lumière ». Configurer l'**écran de consentement OAuth** : nom, logo, adresse de la politique de confidentialité, domaine. Demander seulement les portées de base : `openid`, `email`, `profile`.
2. Créer les **identifiants OAuth** :
   - un client **Android**, avec le nom de paquet (LUM-106) et l'empreinte SHA-1 des **deux** certificats, celui de la clé d'envoi **et** celui de Play App Signing, visible dans la Play Console ;
   - un client **Web**, avec les origines autorisées (`https://<domaine>` du site, branché par LUM-108, et l'aperçu `pages.dev` pour les tests).
3. **Android** : avec le paquet `google_sign_in`, obtenir un **ID token** destiné au client Web (c'est lui que le serveur vérifiera).
4. **Web**, à tester dans cet ordre :
   - (a) bouton Google Identity Services **avec** les en-têtes COOP et COEP en place. Si la connexion échoue (fenêtre qui ne renvoie rien) :
   - (b) utiliser une **page de connexion dédiée** `/connexion` servie **sans** COOP ni COEP (règle propre à ce chemin dans `_headers`), en **mode redirection** (pas de fenêtre surgissante). Google renvoie vers `/connexion/retour`, et la page transmet le jeton à l'application ;
   - (c) en dernier recours, passer COOP en `same-origin-allow-popups` et accepter le stockage IndexedDB, plus lent.
5. Écrire un petit serveur de test (Dart) qui **vérifie l'ID token** :
   - signature RS256 avec les clés publiques de Google (`https://www.googleapis.com/oauth2/v3/certs`, mises en cache) ;
   - `iss` égal à `accounts.google.com` ou `https://accounts.google.com` ;
   - `aud` égal à l'identifiant du client Web ;
   - `exp` non dépassé.
   La bibliothèque doit être maintenue ; elle est notée dans la décision D19.
6. Consigner l'option retenue pour le Web dans `docs/decisions/D19-connexion-web.md`.

**Critères d'acceptation**
- [ ] Sur Android (build signé, piste interne) **et** sur le Web (aperçu Cloudflare avec les en-têtes réels), on obtient un ID token que le serveur de test accepte.
- [ ] Sur le Web, après la connexion, Drift utilise toujours le stockage prévu, ou la décision D19 documente le compromis.
- [ ] Un jeton modifié, expiré ou destiné à un autre client est refusé.

**Tests de validation**
- `apps/server/test/auth/google_token_verifier_test.dart` : jetons signés avec une clé de test (bon, expiré, mauvais `aud`, mauvais `iss`, signature altérée).
- Test manuel sur Android et dans Chrome, Firefox et Safari (iPhone), consigné dans le ticket avec des captures d'écran.

**Références** : SRV-01, SRV-05, Q8

#### LUM-141 · Instance Oracle Cloud : création, sécurisation et maîtrise des coûts
**Dev A · M · Priorité P0 · J5** · `serveur` `infra`
**Dépend de** : LUM-108 (nom de domaine) · **Bloque** : LUM-148
**Pourquoi P0** : sans machine, pas de serveur. Deux erreurs ici coûtent cher : une **région** mal choisie ne peut plus être changée, et une instance non protégée est attaquée en quelques heures.
**Travail à faire** :
1. Créer le compte Oracle Cloud (une carte bancaire est demandée pour vérifier l'identité). ⚠️ Choisir la **région principale dans l'UE** (par exemple Paris, Marseille ou Francfort) : elle **ne peut plus être changée**, et les ressources gratuites n'existent que dans cette région.
2. **Passer le compte en paiement à l'usage**. Les instances gratuites inactives d'un compte resté en offre gratuite seule peuvent être **récupérées par Oracle** (règle d'inactivité sur 7 jours). Rester dans les limites gratuites, puis créer **tout de suite** une **alerte budgétaire** à 1 €, avec un courriel aux deux développeurs.
3. Créer une instance **Ampere A1 Flex** dans les limites gratuites actuelles (depuis le 15 juin 2026 : 2 OCPU et 12 Go de RAM au total), sous Ubuntu LTS, avec une **adresse IP publique réservée**. Si Oracle répond « out of host capacity », réessayer dans un autre domaine de disponibilité ou plus tard.
4. **Réseau** : dans la liste de sécurité du réseau virtuel, ouvrir seulement 80 et 443 à tous, et 22 uniquement depuis vos adresses IP. ⚠️ Les images Ubuntu d'Oracle ont aussi des règles `iptables` locales : il faut **également** y ouvrir 80 et 443.
5. **Système** :
   - connexion SSH par clé uniquement, sans mot de passe ni accès `root` direct ;
   - `unattended-upgrades` pour les mises à jour de sécurité automatiques ;
   - `fail2ban` ;
   - un utilisateur dédié `lumiere` ;
   - fuseau horaire en UTC.
6. Installer **Docker Engine** et l'extension `compose`.
7. **DNS** : un enregistrement `A` de `api.<domaine>` vers l'adresse IP réservée (DNS chez Cloudflare, déjà utilisé pour le site).
8. Écrire `docs/runbooks/serveur.md` : accès, sécurité, et recréation de l'instance de zéro.

**Critères d'acceptation**
- [ ] L'instance tourne, et l'alerte budgétaire est active (capture d'écran).
- [ ] Depuis Internet, seuls les ports 80 et 443 répondent. Le port 22 n'est accessible que depuis vos adresses IP.
- [ ] Une connexion SSH par mot de passe est refusée.

**Tests de validation**
- `nmap -Pn api.<domaine>` depuis une autre connexion : seuls 80 et 443 sont ouverts.
- `ssh -o PreferredAuthentications=password …` est refusé.
- Résultats joints au ticket.

**Références** : SRV-03, D9

#### LUM-142 · Base PostgreSQL : schéma, migrations, environnement local
**Dev A · M · Priorité P0 · J5** · `serveur`
**Dépend de** : LUM-004, LUM-040 (modèles des événements) · **Bloque** : LUM-143, LUM-144
**Pourquoi P0** : c'est la mémoire du serveur. Son schéma doit être juste dès le départ, car modifier une base en production est délicat.
**Travail à faire** :
1. Créer `apps/server/` (`dart create -t server-shelf`), relié au paquet `domain` pour **réutiliser les modèles d'événements**.
2. Écrire `apps/server/docker-compose.dev.yml`, qui lance PostgreSQL en local (version stable actuelle, figée dans le fichier).
3. Écrire le schéma, en fichiers SQL numérotés dans `apps/server/migrations/` :
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY,
  google_sub TEXT NOT NULL UNIQUE,      -- identifiant Google stable de la personne
  email TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE devices (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  platform TEXT NOT NULL,               -- 'android' | 'web'
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ
);
CREATE TABLE refresh_tokens (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_id UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
  token_hash BYTEA NOT NULL UNIQUE,     -- SHA-256 du jeton, jamais le jeton en clair
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  replaced_by UUID
);
CREATE TABLE events (
  event_id UUID PRIMARY KEY,            -- l'eventId généré par l'application
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  server_seq BIGSERIAL UNIQUE,          -- ordre d'arrivée, sert de curseur de synchronisation
  type TEXT NOT NULL,
  book_id TEXT,
  occurred_at TIMESTAMPTZ NOT NULL,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  payload JSONB NOT NULL
);
CREATE INDEX idx_events_user_seq ON events(user_id, server_seq);
CREATE TABLE schema_migrations (version INTEGER PRIMARY KEY, applied_at TIMESTAMPTZ NOT NULL DEFAULT now());
```
4. Écrire un petit **outil de migration en Dart**. Au démarrage de l'API, il applique dans l'ordre les fichiers absents de `schema_migrations`, chacun dans une transaction.
5. Accéder à la base avec le paquet `postgres` (pilote Dart), via des requêtes **toujours paramétrées** (jamais de concaténation de chaînes).

**Choix technique : SQL écrit à la main ou ORM**
- **SQL à la main et petit outil de migration (retenu)**. **Pour** : 4 tables seulement, un contrôle total, aucune magie. **Contre** : un peu de code de correspondance entre lignes et objets.
- **ORM ou framework (Serverpod, écarté en D8)** : trop lourd pour ce besoin, et contraire à PR-4.

**Critères d'acceptation**
- [ ] `docker compose -f docker-compose.dev.yml up` lance une base vide. L'API, au démarrage, y applique les migrations.
- [ ] Appliquer les migrations deux fois ne fait rien la seconde fois.

**Tests de validation**
- `apps/server/test/db/migrations_test.dart`, exécuté contre un vrai PostgreSQL. Dans l'intégration continue, on utilise un *service container* `postgres` de GitHub Actions.
- Commande : `dart test apps/server -t db`.

**Références** : SRV-02

#### LUM-143 · API Shelf : socle, sécurité et sessions
**Dev A · L, découpé en 143a (socle et sécurité) et 143b (sessions) · Priorité P0 · J5** · `serveur` `compte`
**Dépend de** : LUM-140, LUM-142 · **Bloque** : LUM-144, LUM-146, LUM-148
**Pourquoi P0** : toutes les autres routes reposent sur ce socle et sur l'authentification.
**Travail à faire, 143a (socle)** :
1. `shelf` et `shelf_router`. Configuration par variables d'environnement : `DATABASE_URL`, `GOOGLE_WEB_CLIENT_ID`, `JWT_SECRET`, `ALLOWED_ORIGIN`, `SENTRY_DSN`. Aucune valeur secrète dans le code.
2. Intergiciels (*middlewares*) :
   - journalisation **sans donnée personnelle** (ni jeton, ni courriel) ;
   - **CORS** limité à l'origine du site, avec `Access-Control-Allow-Credentials: true` ;
   - taille maximale du corps de requête : 1 Mo ;
   - **limitation du débit** : par exemple 60 requêtes par minute et par adresse IP, et 600 par heure et par utilisateur ;
   - erreurs JSON homogènes `{ "erreur": "code", "message": "…" }` ;
   - rapports d'erreurs vers Sentry (paquet Dart `sentry`).
3. `GET /v1/sante` : renvoie 200 et `{"ok": true, "version": "…"}` si la base répond.

**Travail à faire, 143b (sessions)** :
1. `POST /v1/auth/google`, avec `{ idToken, plateforme }` :
   - vérifier le jeton (vérificateur de LUM-140) ;
   - créer ou retrouver l'utilisateur par `google_sub` ;
   - créer l'appareil ;
   - renvoyer un **jeton d'accès** (JWT HS256, valable 15 minutes, contenant `sub` = identifiant interne et `dev` = identifiant de l'appareil) et un **jeton de rafraîchissement** (256 bits aléatoires, valable 60 jours, stocké **haché**).
2. `POST /v1/auth/rafraichir` : **rotation** à chaque usage (l'ancien jeton est révoqué, `replaced_by` est renseigné). Si un jeton déjà révoqué est réutilisé, **révoquer toute la chaîne** de cet appareil : c'est le signe d'un vol.
3. `POST /v1/auth/deconnexion` : révoque le jeton de rafraîchissement de l'appareil.
4. Remise des jetons :
   - **Android** : dans le corps de la réponse. L'application les stocke avec `flutter_secure_storage` ;
   - **Web** : le jeton de rafraîchissement est placé dans un **cookie `HttpOnly; Secure; SameSite=Strict`**, limité à `api.<domaine>`, et n'est **jamais** lisible par JavaScript. Le jeton d'accès reste en mémoire. Cela n'est possible que si le site et l'API sont sur le **même domaine enregistré** (prérequis de l'epic).

**Choix technique : cookie ou stockage local du navigateur pour le Web**
- **Cookie `HttpOnly` (retenu)**. **Pour** : un script malveillant injecté dans la page ne peut pas voler le jeton. **Contre** : il faut le même domaine pour le site et l'API, et une configuration CORS précise.
- **`localStorage` (écarté)** : lisible par n'importe quel script de la page.

**Critères d'acceptation**
- [ ] Le cycle complet fonctionne : connexion, appel authentifié, rafraîchissement, déconnexion.
- [ ] La réutilisation d'un jeton de rafraîchissement révoque toute la chaîne.
- [ ] Aucun jeton ni courriel n'apparaît dans les journaux du serveur.

**Tests de validation**
- `apps/server/test/api/sante_test.dart`, `cors_test.dart`, `limite_debit_test.dart`.
- `apps/server/test/api/auth_test.dart` : connexion (avec un vérificateur Google factice), rafraîchissement, rotation, réutilisation détectée, jeton expiré, déconnexion.
- `apps/server/test/api/journaux_sans_pii_test.dart`.

**Références** : SRV-01, SRV-05

#### LUM-144 · API : envoi et réception des événements
**Dev A · M · Priorité P0 · J5** · `serveur`
**Dépend de** : LUM-142, LUM-143, LUM-070 · **Bloque** : LUM-145, LUM-148
**Pourquoi P0** : c'est la synchronisation elle-même.
**Travail à faire** :
1. `POST /v1/evenements` (authentifié) :
   - lots de 500 événements au plus ;
   - chaque événement est validé avec les modèles du paquet `domain` (type connu, champs obligatoires, `occurred_at` pas plus de 24 heures dans le futur) ;
   - insertion avec `ON CONFLICT (event_id) DO NOTHING`, ce qui rend l'envoi **idempotent** ;
   - réponse : `{ acceptes, ignores, dernierSeq }`.
2. `GET /v1/evenements?depuis=<seq>&limite=500` (authentifié) :
   - renvoie **uniquement** les événements de l'utilisateur connecté, triés par `server_seq` ;
   - réponse : `{ evenements, prochainSeq, encore }`.
3. Un événement dont l'`event_id` existe déjà **pour un autre utilisateur** est rejeté et signalé dans Sentry : c'est une anomalie.

**Critères d'acceptation**
- [ ] Envoyer deux fois le même lot ne crée aucun doublon.
- [ ] La pagination renvoie tous les événements, sans trou ni doublon.
- [ ] L'utilisateur A ne peut **jamais** lire les événements de l'utilisateur B.

**Tests de validation**
- `apps/server/test/api/evenements_test.dart` : idempotence, validation, pagination sur 1 200 événements, isolation entre deux utilisateurs, lot trop gros refusé (413).
- Test de contrat partagé `packages/domain/test/contrat/evenement_json_test.dart` : le JSON produit par l'application est accepté tel quel par le serveur.

**Références** : SRV-01, SYNC-02

#### LUM-145 · Synchronisation dans l'application (Android et Web)
**Dev B · L, découpé en 145a (file d'envoi et réception) et 145b (déclencheurs, erreurs, indicateur) · Priorité P0 · J5** · `app` `compte`
**Dépend de** : LUM-144, LUM-091, LUM-092 · **Bloque** : LUM-146
**Pourquoi P0** : c'est ce que l'utilisateur attend des comptes : retrouver sa progression partout.
**Travail à faire** :
1. Migration de `user.sqlite` en version 2 : ajouter `server_seq` (nul tant que l'événement n'est pas confirmé) et `synced` à la table `events`. Ajouter une table `sync_state` (dernier `server_seq` reçu).
2. **Envoi** : prendre les événements non synchronisés, par lots de 500 dans l'ordre de création, puis les marquer synchronisés à la réception de la réponse.
3. **Réception** : demander ce qui a changé depuis le dernier `server_seq` reçu. Ajouter les événements reçus au journal local (idempotent), puis **recalculer les projections**.
4. **Déclencheurs** : au démarrage, au retour au premier plan, à la fin de chaque série, et toutes les 5 minutes tant que l'application est ouverte. Jamais pendant une question.
5. **Erreurs** :
   - pas de réseau : on réessaie plus tard, avec un délai qui double (30 s, 1 min, 2 min… jusqu'à 30 min) ;
   - erreur 401 : on rafraîchit le jeton, puis on réessaie une fois ;
   - échec du rafraîchissement : on passe en « déconnecté », **sans rien perdre** localement.
6. **Indicateur** dans les paramètres et sur l'écran du compte : « Synchronisé il y a 2 min », « En attente de connexion » ou « Non connecté ».
7. Garder le **calcul des graines** basé sur le `profileId` local de chaque appareil : deux appareils ne génèrent donc pas les mêmes séries.

**Critères d'acceptation**
- [ ] Une partie jouée hors ligne sur Android apparaît sur le Web après le retour du réseau, avec le même pourcentage et les mêmes révisions dues.
- [ ] Couper le réseau au milieu d'un envoi ne crée ni perte ni doublon.

**Tests de validation**
- `apps/mobile/test/sync/sync_service_test.dart` : avec un faux serveur, envoi par lots, réception paginée, idempotence, délais entre essais, erreur 401 puis rafraîchissement.
- `integration_test/sync_bout_en_bout_test.dart` contre l'API locale (Docker) : deux « appareils » simulés convergent vers le même état.
- Test de propriété `packages/domain/test/proprietes/convergence_prop_test.dart` : deux journaux quelconques, une fois unis, donnent la même projection dans n'importe quel ordre.

**Références** : SYNC-01 à 03

#### LUM-146 · Écran Compte, première connexion et cas particuliers
**Dev B · M · Priorité P0 · J5** · `app` `compte`
**Dépend de** : LUM-145, LUM-140, LUM-143 · **Bloque** : LUM-147, LUM-149
**Pourquoi P0** : c'est là que se jouent les pertes de données : mauvaise fusion, mauvais compte.
**Travail à faire** :
1. **Écran Compte**, dans les paramètres : bouton « Se connecter avec Google », explication (« Votre progression sera sauvegardée et retrouvée sur vos autres appareils »), lien vers la politique de confidentialité.
2. **Première connexion sur un appareil** :
   - envoyer tout le journal local, puis recevoir celui du compte (union) ;
   - afficher le résultat : « 312 réponses de cet appareil ont été ajoutées à votre compte ».
3. **Cas particulier** : si l'appareil a déjà été synchronisé avec un **autre** compte Google, **refuser la fusion**, expliquer le problème, et proposer « Effacer les données de cet appareil puis se connecter », avec une double confirmation.
4. **Déconnexion** : demander « Garder la progression sur cet appareil ? ». Par défaut, on la garde.
5. L'application reste **entièrement utilisable sans compte**. La connexion n'est jamais imposée.

**Critères d'acceptation**
- [ ] Les quatre parcours fonctionnent sur Android et sur le Web : première connexion avec des données locales, appareil neuf, autre compte, déconnexion.

**Tests de validation**
- `apps/mobile/test/ui/compte_test.dart` : un test de widget par parcours.
- `integration_test/compte_parcours_test.dart` contre l'API locale.

**Références** : SYNC-01

#### LUM-147 · Suppression et export du compte, mise en conformité
**Dev A et Dev B · M · Priorité P0 · J5** · `compte` `qualite`
**Dépend de** : LUM-146, LUM-114 · **Bloque** : LUM-149
**Pourquoi P0** : Google exige qu'une application qui permet de créer un compte permette aussi de le **supprimer**, depuis l'application **et** depuis une page Web. Le RGPD impose aussi l'export et l'effacement des données. Sans cela, la mise à jour sera refusée.
**Travail à faire** :
1. **API** :
   - `DELETE /v1/compte` (authentifié) : supprime l'utilisateur, ses appareils, ses jetons et ses événements en **une transaction** ;
   - `GET /v1/compte/export` (authentifié) : renvoie toutes les données de l'utilisateur, au format JSON.
2. **Application** : boutons « Exporter mes données » et « Supprimer mon compte ». La suppression demande une double confirmation, rappelle que la progression locale est conservée sur l'appareil, puis déconnecte l'utilisateur.
3. **Page Web** `/supprimer-compte` : explique comment supprimer son compte depuis l'application et propose une adresse électronique pour ceux qui n'ont plus l'application. Déclarer cette adresse dans la Play Console.
4. **Politique de confidentialité**, mise à jour :
   - données collectées : adresse électronique et identifiant Google, progression (événements du jeu), rapports de plantage ;
   - finalités ;
   - hébergeur : Oracle Cloud, région UE ;
   - durée de conservation : jusqu'à la suppression du compte, puis 30 jours dans les sauvegardes ;
   - droits RGPD et contact.
5. **Formulaire « Sécurité des données »** : ajouter les informations personnelles (adresse électronique), les identifiants (identifiant d'utilisateur) et l'activité dans l'application (progression), toutes collectées pour la **fonctionnalité de l'application**, non partagées, chiffrées en transit, avec suppression possible.
6. **Écran de consentement Google** : publier l'application en mode « En production », avec la politique de confidentialité et le domaine vérifiés.

**Critères d'acceptation**
- [ ] Après la suppression, plus aucune ligne de cet utilisateur n'existe dans la base (vérifié par une requête).
- [ ] L'export contient tous les événements.
- [ ] La Play Console n'affiche plus d'avertissement sur la suppression de compte ni sur la sécurité des données.

**Tests de validation**
- `apps/server/test/api/compte_test.dart` : suppression complète, et suppression en cascade vérifiée table par table, export complet.
- `apps/mobile/test/ui/suppression_compte_test.dart`.

**Références** : SRV-05

#### LUM-148 · Déploiement du serveur en production
**Dev A · M · Priorité P0 · J5** · `serveur` `deploiement`
**Dépend de** : LUM-141, LUM-143, LUM-144 · **Bloque** : LUM-149
**Pourquoi P0** : sans déploiement reproductible, chaque mise à jour du serveur devient un risque.
**Travail à faire** :
1. **Image de l'API** : `Dockerfile` en deux étapes. On compile avec `dart compile exe`, puis on construit une image minimale. ⚠️ L'instance A1 est en **ARM64** : il faut construire l'image pour `linux/arm64` (`docker buildx`).
2. Publier l'image sur **GitHub Container Registry** (`ghcr.io/god-s-children/lumiere-api`), en privé.
3. Écrire `docker-compose.prod.yml` :
   - `caddy` : HTTPS automatique pour `api.<domaine>`, en-têtes de sécurité, redirection de HTTP vers HTTPS ;
   - `api` ;
   - `postgres` : volume persistant, **aucun port publié** vers l'extérieur ;
   - une limite de mémoire pour chaque service, et `restart: unless-stopped`.
4. Placer les secrets dans `/opt/lumiere/.env` sur le serveur (droits `600`), **jamais dans le dépôt**.
5. Écrire `.github/workflows/server.yml` : sur un tag `server-v*`, lancer les tests, construire l'image arm64, la publier, puis la déployer par SSH (clé dédiée dans les secrets GitHub) avec `docker compose pull && docker compose up -d`. Vérifier ensuite `/v1/sante`.
6. **Retour arrière** : redéployer l'étiquette précédente. La procédure est écrite dans le runbook.

**Critères d'acceptation**
- [ ] `https://api.<domaine>/v1/sante` répond 200, avec un certificat valide.
- [ ] Un tag déploie sans intervention manuelle.
- [ ] Le retour arrière a été testé une fois.
- [ ] PostgreSQL n'est pas joignable depuis Internet.

**Tests de validation**
- Dernière étape du workflow : `curl -f https://api.<domaine>/v1/sante`.
- `nmap -p 5432 api.<domaine>` : port fermé.
- Test de retour arrière consigné dans le ticket.

**Références** : SRV-03

#### LUM-149 · Sauvegardes, surveillance et recette de J5
**Dev A et Dev B · M · Priorité P0 · J5** · `serveur` `qualite`
**Dépend de** : LUM-146, LUM-147, LUM-148 · **Bloque** : J5
**Pourquoi P0** : une base sans sauvegarde testée, c'est la progression de tous les utilisateurs à la merci d'une panne ou d'une décision d'Oracle.
**Travail à faire** :
1. **Sauvegarde quotidienne** par une tâche planifiée sur le serveur :
   - `pg_dump` compressé ;
   - **chiffré** avec `age` (la clé privée est conservée **hors du serveur**, dans le coffre de mots de passe) ;
   - envoyé vers un stockage **hors de l'instance**, par exemple le stockage objet OCI (vérifier ce qui est gratuit) ou un autre stockage gratuit ;
   - conservation de 30 jours.
2. **Restauration testée** : restaurer la sauvegarde de la veille dans un PostgreSQL local, puis vérifier le nombre d'utilisateurs et d'événements. Le faire **avant** J5, puis **chaque mois**. Une case dans le runbook à cocher à chaque fois.
3. **Surveillance** : un service gratuit de surveillance externe interroge `/v1/sante` toutes les 5 minutes et alerte par courriel. Les erreurs de l'API sont envoyées à Sentry. Une alerte se déclenche si le disque dépasse 80 %.
4. **Recette de J5**, scénario complet :
   - jouer hors ligne sur Android, puis se connecter ;
   - ouvrir le Web avec le même compte et y retrouver la progression ;
   - jouer sur le Web, puis voir le résultat sur Android ;
   - se déconnecter, puis se reconnecter ;
   - supprimer le compte et vérifier qu'il est effacé.
5. Mettre à jour `docs/runbooks/serveur.md` : sauvegarde, restauration, incident, renouvellement des secrets.

**Critères d'acceptation**
- [ ] Une sauvegarde chiffrée existe chaque jour hors de l'instance.
- [ ] Une restauration a réussi (date et résultat consignés).
- [ ] Une alerte de surveillance a été déclenchée volontairement et bien reçue.
- [ ] Le scénario de recette passe sur Android et sur le Web.

**Tests de validation**
- `integration_test/j5_recette_test.dart` (avec un compte de test).
- Procès-verbal de restauration dans `docs/runbooks/restaurations.md`.

**Références** : SRV-04, SRV-06

---

### E13 — Enrichissement du contenu (jalon J6) `epic` `contenu`

Après le lancement, chaque mise à jour ajoute l'annotation manuelle (palier B) d'un nouveau livre, dans l'ordre fixé par LUM-037. On utilise pour chaque livre le modèle **LUM-039**. Ensuite, on publie une nouvelle version du corpus, sur Google Play et sur le Web, en suivant le runbook de maintenance (LUM-132). Il n'y a pas de date de fin : c'est le travail courant de l'équipe.

---

### E14 — Jeu entre joueurs (jalon J7) `epic` `jeu`

**Objectif de l'epic** : permettre à **2, 3 ou 4 comptes connectés** de jouer la même série de questions, chacun avec son score, de désigner le gagnant, d'échanger **par écrit** et **à la voix**, et de **devenir camarades**.

**Contexte** : le quiz seul (jalons J1 à J4) se joue sur un seul appareil, sans compte. Les comptes et le serveur arrivent au jalon J5 (E12). Une partie entre plusieurs personnes a besoin de savoir qui est qui : elle vient donc **après** LUM-143 (sessions) et LUM-146 (écran Compte). Sans connexion, l'entrée « Jouer ensemble » explique qu'un compte est nécessaire et mène à l'écran Compte. Le quiz seul ne change pas.

Les questions et la correction sont celles du générateur et du validateur déjà en place (LUM-050, LUM-063). Aucune question n'est écrite à la main. Aucun modèle d'IA n'intervient. Le ton des textes de l'interface reste celui du guide éditorial. Les messages des joueurs sont les leurs.

La partie **n'écrit rien dans le journal** du livre. Elle ne débloque pas un niveau et ne change pas le pourcentage d'étude. Le score de la partie n'existe que pour cette partie.

**Ce que vit le joueur**
1. Il choisit « Jouer ensemble », puis le livre, le niveau (1 à 10) et le nombre de places : 2, 3 ou 4.
2. L'application affiche un code. Les autres le saisissent, ou acceptent une invitation d'un camarade.
3. Quand le nombre choisi est atteint, la partie commence. Dix questions, les mêmes pour tout le monde.
4. Chacun répond sur son écran. Le bandeau vert ou rouge reste le sien. La bonne réponse n'apparaît pour personne tant que tout le monde n'a pas répondu, ou que le temps est écoulé.
5. Entre les questions, discussion écrite et vocale. Pendant une question ouverte, les deux sont fermées, pour que la réponse ne circule pas.
6. À la fin : le classement, le score de chacun, le gagnant, ou « Égalité » si plusieurs ont le même score le plus haut. Chacun peut proposer aux autres de devenir camarades.

**Règles communes** (détaillées et testées dans LUM-150)
- Une bonne réponse vaut **1 point**. Une mauvaise réponse, une absence de réponse, ou le temps écoulé, vaut **0**. Seule la première réponse compte.
- Temps : 20 s pour un choix, un vrai/faux, un chapitre, un épisode ou un « qui » ; 30 s pour un ordre ; 45 s pour un trou à saisir ; 30 s pour une référence ; 90 s pour un verset à écrire.
- Le code dure 30 minutes si la partie n'a pas commencé. Un joueur déconnecté en cours de partie a **60 secondes** pour revenir. Passé ce délai, il est absent : ses questions restantes valent 0, les autres continuent.
- En salle d'attente, l'hôte peut annuler, ou baisser le nombre de places sans descendre sous le nombre de joueurs déjà présents, et jamais sous 2.

**Architecture**
```
Téléphones et navigateurs (comptes Google)
  questions affichées sans la clé de réponse
  réponse envoyée au serveur
  voix en direct entre les appareils (WebRTC), sans enregistrement
        │
        │  HTTPS + WebSocket, jeton de LUM-143
        ▼
Serveur Shelf
  crée la salle, tire la série (générateur du paquet domain, corpus embarqué)
  corrige avec le validateur du paquet domain
  tient le score, classe, ferme la discussion pendant la question
        │
        ▼
PostgreSQL
  salle, joueurs, réponses, camarades, blocages
  pas de message conservé après la fin de la salle
  pas d'audio
```

**Choix technique : qui corrige**
- **Le serveur corrige, avec le même validateur que le jeu seul (retenu).** **Pour** : le score ne dépend pas du téléphone, et la clé de réponse ne part pas vers les clients avant la fin de la question. **Contre** : le serveur doit embarquer le corpus.
- **Chaque téléphone corrige et annonce son score (écarté)** : un client modifié pourrait s'attribuer les points.

**Choix technique : qui peut entrer**
- **Code à 6 caractères, ou invitation d'un camarade (retenu).** L'alphabet est `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (sans 0, O, 1, I). **Pour** : les joueurs se connaissent, ou se retrouvent par un code qu'ils se sont donné. **Contre** : pas de rencontre au hasard.
- **File d'attente publique avec des inconnus (écartée)** : la voix et l'écrit entre inconnus demandent une modération que le binôme n'a pas.

**Chemin** : 150 → 151 → 152 → 153 ; 152 → 154 ; 152 et 147 → 155. La discussion vocale (154) et les camarades (155) se font en parallèle une fois la partie jouable.

**Hors feuille de route v2.** Décidé avec Elie224 le 14 décembre 2026. Priorité P2 : le lancement et les comptes ne dépendent pas de cet epic.

#### LUM-150 · Règles de la partie : score, temps, égalité, absence
**Dev A · M · Priorité P2 · J7** · `jeu` `generateur` `validateur`
**Dépend de** : LUM-040, LUM-050, LUM-063 · **Bloque** : LUM-151, LUM-152, LUM-153, LUM-154, LUM-155
**Pourquoi P2** : ces règles sont le contrat du jeu entre joueurs. Elles ne bloquent ni le quiz seul, ni les comptes.

**Contexte** : aujourd'hui, une série est calculée sur l'appareil et corrigée sur l'appareil. Pour une partie à plusieurs, il faut des règles pures, sans écran et sans réseau, que le serveur et les tests pourront appeler. Le générateur et le validateur existants sont réutilisés. On n'ajoute pas de patron de question.

**Objectif** : un module Dart pur qui, à partir des réponses de 2 à 4 joueurs, produit le score, le classement, le gagnant ou l'égalité, et l'état d'une salle.

**Travail à faire** :
1. Dans `packages/domain`, modèles :
   - `PlacesPartie` : 2, 3 ou 4 seulement ;
   - `StatutSalle` : `attente`, `enCours`, `terminee`, `annulee` ;
   - `JoueurPartie` : identifiant de compte, nom affiché (jamais le courriel), présent ou absent ;
   - `ReponsePartie` : indice de question, réponse brute, instant, ou `tempsEcoule` ;
   - `BilanPartie` : score par joueur, rang, liste des gagnants (un ou plusieurs en cas d'égalité).
2. `tempsImparti(PatternId)` : 20 s (`fillBlankChoice`, `chapter`, `episode`, `who`, `trueFalse`), 30 s (`order`), 45 s (`fillBlankTyped`), 30 s (`citeReference`), 90 s (`writeVerse`).
3. `pointsDe(reponse, cle)` : 1 si le validateur de LUM-063 dit que la première réponse est juste, sinon 0. `tempsEcoule` vaut 0.
4. `classement(scores)` : tri par score décroissant, puis par nom affiché. Les joueurs du score le plus haut sont tous gagnants. Un seul gagnant produit le libellé « Gagnant ». Plusieurs produisent « Égalité ».
5. `apresAbsence(joueur, delai)` : un joueur sans nouvelle depuis 60 s passe absent. Ses questions encore ouvertes valent 0. Les autres joueurs continuent. S'il ne reste qu'un joueur présent, la partie va au bout et le bilan s'affiche quand même.
6. `serieDePartie(livre, niveau, graine)` : exactement **10** questions, via le générateur de découverte de ce niveau. La graine est celle de la salle, pas celle du profil local (LUM-145 reste inchangé pour le jeu seul).
7. `QuestionPublique` : la question envoyée aux téléphones, **sans** forme acceptée, sans index correct, sans ordre correct, sans booléen correct. La clé reste sur le serveur jusqu'à la clôture de la question.

**Critères d'acceptation**
- [ ] 2, 3 et 4 places sont acceptées. 1 et 5 sont refusées.
- [ ] Une bonne réponse vaut 1, une mauvaise vaut 0, le temps écoulé vaut 0, une deuxième réponse sur la même question est ignorée.
- [ ] Deux joueurs au même score le plus haut sont tous les deux gagnants, libellé « Égalité ». Un score strictement supérieur produit un seul gagnant.
- [ ] Un joueur absent depuis 60 s marque 0 sur le reste, sans arrêter la partie.
- [ ] Une série de partie contient 10 questions, et la même graine produit la même série.
- [ ] `QuestionPublique` ne contient aucune clé de réponse.
- [ ] Aucun événement de journal de livre n'est produit par ces fonctions.

**Tests de validation**
- `packages/domain/test/partie/regles_partie_test.dart` : places, points, première réponse seule, temps écoulé, égalité, un gagnant, absence à 60 s, série de 10 questions stable pour une graine, question publique sans clé.
- `packages/domain/test/partie/question_publique_test.dart` : pour chaque `PatternId`, le JSON public n'a ni `acceptedForms`, ni `correctIndex`, ni `correctOrder`, ni `correctBool`.
- Commande : depuis `packages/domain`, `dart test test/partie`.

**Références** : hors feuille de route v2. S'appuie sur GEN (LUM-050) et sur le validateur (LUM-063).

#### LUM-151 · Salon : choix des places, code, attente
**Dev A + Dev B · L, découpé en 151a (serveur) et 151b (écrans) · Priorité P2 · J7** · `jeu` `serveur` `app`
**Dépend de** : LUM-150, LUM-143, LUM-146 · **Bloque** : LUM-152
**Pourquoi P2** : sans salon, les joueurs ne peuvent pas se retrouver. Cela ne bloque pas le quiz seul.

**Contexte** : l'utilisateur a demandé de **choisir** 2, 3 ou 4 joueurs, puis de jouer ensemble une fois ce choix fait. Le salon est cette attente. L'identité vient du jeton de LUM-143. Le nom affiché est le prénom du compte Google, jamais le courriel.

**Objectif** : créer une salle, la rejoindre par un code, voir qui est là, et démarrer seulement quand le nombre choisi est complet.

**Travail à faire, 151a (serveur)** :
1. Migration PostgreSQL : tables `salles` (code, hôte, livre, niveau, places, statut, graine, créée_le, expire_le) et `salle_joueurs` (salle, compte, nom affiché, rejoint_le, absent).
2. `POST /v1/parties` (authentifié) : corps `{ livre, niveau, places }`. `places` vaut 2, 3 ou 4. `niveau` vaut 1 à 10. Le livre doit avoir assez de versets pour ce niveau, sinon erreur `livre_insuffisant` et aucune salle créée. Réponse : `{ code, places, expireLe }`. Le code est tiré dans l'alphabet de l'epic, unique parmi les salles non terminées.
3. `POST /v1/parties/{code}/rejoindre` (authentifié). Refus si le code est inconnu, expiré (30 min sans démarrage), annulé, complet, ou si le compte est déjà dedans (dans ce cas, la réponse est idempotente : le joueur retrouve sa place).
4. `POST /v1/parties/{code}/quitter`. Si l'hôte quitte pendant l'attente, la salle passe `annulee` et les autres sont prévenus. Un autre joueur qui quitte libère une place.
5. `POST /v1/parties/{code}/places` : l'hôte seul peut baisser le nombre, pas sous le nombre de présents, pas sous 2, pas au-dessus de 4.
6. WebSocket authentifié `/v1/parties/{code}` : à chaque arrivée, départ ou changement de places, le serveur envoie la liste des présents. Quand le nombre de présents égale `places`, le statut passe `enCours` et LUM-152 prend le relais.
7. Limitation du débit : 10 créations de salle par heure et par compte. Journalisation sans code secret inutilement recopié dans un autre système, et **sans courriel**.

**Travail à faire, 151b (écrans)** :
1. Entrée « Jouer ensemble » depuis l'écran des livres. Sans compte : texte « Connectez-vous pour jouer avec d'autres personnes » et lien vers l'écran Compte. Le quiz seul reste accessible.
2. Écran de création : livre, niveau, choix exclusif 2, 3 ou 4, bouton « Créer la partie ».
3. Écran d'attente : le code en grand, bouton pour le copier, liste des présents, nombre encore attendu. L'hôte voit « Annuler » et, s'il y a déjà au moins 2 présents, « Commencer à ce nombre » qui appelle la baisse de places.
4. Écran « Rejoindre » : champ du code, 6 caractères, majuscules automatiques. Erreurs lisibles : code inconnu, salle pleine, salle expirée, salle annulée.
5. Les mêmes écrans sur une largeur de téléphone (360 dp) et dans la colonne Web (720 px, LUM-104).

**Critères d'acceptation**
- [ ] Un compte crée une salle à 2, à 3 et à 4 places, et reçoit un code de 6 caractères de l'alphabet prévu.
- [ ] La partie ne démarre pas tant que le nombre choisi n'est pas atteint.
- [ ] Le joueur dont l'arrivée complète la salle fait passer la salle à `enCours`.
- [ ] Une salle pleine refuse un joueur de plus. Un code expiré ou annulé est refusé. Rejoindre deux fois le même code ne crée pas deux places.
- [ ] Si l'hôte annule, les autres quittent l'attente et voient « La partie a été annulée ».
- [ ] L'hôte peut démarrer avec moins de places seulement si au moins 2 joueurs sont là, et le nombre affiché devient le nombre de présents.
- [ ] Un livre trop court pour le niveau choisi ne crée pas de salle.
- [ ] Sans compte, « Jouer ensemble » mène au compte et ne crée pas de salle.
- [ ] Le courriel n'apparaît ni dans l'API, ni à l'écran.

**Tests de validation**
- `apps/server/test/api/parties_salon_test.dart` : création 2/3/4, refus de 1 et de 5, code dans l'alphabet, rejoindre, idempotence, salle pleine, expiration à 30 min, annulation par l'hôte, baisse de places, livre insuffisant, isolation (un compte ne lit pas une salle dont il n'est pas membre).
- `apps/mobile/test/ui/salon_partie_test.dart` : choix 2/3/4, code affiché, liste des présents, erreurs de code, écran sans compte, pas de débordement à 360×640.
- Commandes : depuis `apps/server`, `dart test test/api/parties_salon_test.dart` ; depuis `apps/mobile`, `flutter test test/ui/salon_partie_test.dart`.

**Références** : hors feuille de route v2. Sessions : LUM-143. Compte : LUM-146.

#### LUM-152 · Partie, scores et gagnant
**Dev A + Dev B · L, découpé en 152a (serveur) et 152b (écran de question) · Priorité P2 · J7** · `jeu` `serveur` `app` `validateur`
**Dépend de** : LUM-151, LUM-150 · **Bloque** : LUM-153, LUM-154, LUM-155
**Pourquoi P2** : c'est le cœur demandé, une fois le salon prêt. Le quiz seul n'en dépend pas.

**Contexte** : les joueurs sont dans la salle. Il faut leur poser **les mêmes** questions, garder **un score chacun**, et afficher **le gagnant** à la fin. Le bandeau de correction déjà en place (vert si juste, rouge s'il rate, avec la réponse et le verset) sert pour le joueur qui vient de répondre. Les autres ne voient pas sa saisie. Ils voient seulement, après la clôture, s'il a eu juste ou raté, et le nouveau score.

**Objectif** : jouer 10 questions synchronisées, corriger côté serveur, terminer par un classement.

**Travail à faire, 152a (serveur)** :
1. Au passage `enCours`, tirer la série de 10 questions (LUM-150) et la conserver **avec** les clés, côté serveur seulement.
2. Envoyer la question courante en `QuestionPublique`, plus le temps imparti et les scores actuels.
3. Recevoir la réponse d'un joueur : `{ index, reponse }`. Corriger avec le validateur. Enregistrer 0 ou 1. Ignorer une seconde réponse. Si le joueur est absent, refuser.
4. Clôturer la question quand chaque joueur présent a répondu, ou quand le temps imparti est écoulé. Alors seulement, envoyer la correction officielle (réponse attendue, verset, référence) et, pour chaque joueur, juste ou raté, plus le score cumulé.
5. Passer à la question suivante. Après la dixième clôture, calculer le `BilanPartie`, passer la salle à `terminee`, envoyer le classement.
6. Déconnexion : le WebSocket qui se tait 60 s marque le joueur absent (LUM-150). Un retour avant 60 s le remet présent, sur la question en cours, sans récupérer une question déjà close.
7. La correction **n'ajoute aucun événement** au journal de progression du livre (LUM-070).

**Travail à faire, 152b (écran)** :
1. Réutiliser l'écran de question du jeu seul pour afficher l'énoncé et saisir la réponse. Le bouton « Valider » envoie au serveur. Il reste gris tant qu'il n'y a rien à envoyer, comme en solo.
2. Après l'envoi, le joueur voit « Réponse envoyée » et le score des autres, sans la bonne réponse.
3. À la clôture, le bandeau du jeu seul s'affiche pour **sa** réponse : vert et « Juste ! », ou rouge et « Ce n'est pas la bonne réponse. », avec la réponse attendue et le verset. Les autres joueurs apparaissent avec une coche ou une croix et leur score.
4. Écran de fin : rang, score sur 10, « Gagnant : … » ou « Égalité : … ». Bouton « Retour aux livres ». Les boutons camarades sont ceux de LUM-155.
5. Si la salle est annulée ou si le joueur est seul après le départ de tous les autres, l'écran le dit et propose de quitter. S'il reste au moins deux présents, la partie continue.

**Critères d'acceptation**
- [ ] Les 2, 3 ou 4 joueurs reçoivent les mêmes 10 questions, dans le même ordre, sans la clé.
- [ ] Une réponse juste donne 1 point, une réponse fausse donne 0, le silence jusqu'au bout du temps donne 0.
- [ ] Personne ne reçoit la bonne réponse avant la clôture.
- [ ] À la clôture, chaque joueur voit son bandeau selon **sa** réponse, et le score de chacun.
- [ ] Le bilan nomme un gagnant, ou tous les joueurs à égalité au score le plus haut.
- [ ] Un joueur revenu avant 60 s reprend la question en cours. Après 60 s, il reste à 0 sur la suite et les autres finissent.
- [ ] Après la partie, le pourcentage du livre et le journal de chaque compte sont inchangés.
- [ ] Le même scénario tient sur un téléphone et dans le navigateur.

**Tests de validation**
- `apps/server/test/api/parties_jeu_test.dart` : deux puis quatre clients factices, mêmes questions, clé absente du message public, point juste, zéro si faux, zéro si temps écoulé, seconde réponse ignorée, clôture quand tout le monde a répondu, clôture au temps, égalité, un gagnant, absence à 60 s, retour avant 60 s, aucun événement de journal écrit.
- `apps/mobile/test/ui/partie_test.dart` : envoi, attente sans la bonne réponse, bandeau vert, bandeau rouge, classement, égalité, départ d'un joueur.
- `packages/domain/test/partie/regles_partie_test.dart` reste vert (LUM-150).
- Commandes : `dart test test/api/parties_jeu_test.dart` dans `apps/server` ; `flutter test test/ui/partie_test.dart` dans `apps/mobile`.

**Références** : hors feuille de route v2. Règles : LUM-150. Salon : LUM-151.

#### LUM-153 · Discussion écrite
**Dev A + Dev B · M · Priorité P2 · J7** · `jeu` `serveur` `app`
**Dépend de** : LUM-152 · **Bloque** : —
**Pourquoi P2** : l'écrit est demandé pour que les joueurs échangent pendant la rencontre. La partie et le score n'en dépendent pas.

**Contexte** : la discussion sert dans la salle d'attente, entre deux questions (une fois la correction affichée), et sur l'écran du gagnant. Elle est **fermée tant qu'une question est ouverte**, sinon un joueur enverrait la réponse aux autres. Les messages ne sont pas un historique à conserver : ils disparaissent à la fin de la salle. Ils ne font pas partie de l'export du compte (LUM-147).

**Objectif** : envoyer et lire des messages courts entre les membres de la salle, et nulle part ailleurs.

**Travail à faire** :
1. Message WebSocket `{ "type": "message", "texte": "…" }`, réservé aux membres de la salle.
2. Refus si le texte est vide, dépasse **200 caractères**, ou si le joueur a déjà envoyé **10 messages dans la minute**.
3. Refus avec l'erreur `question_en_cours` tant que la question n'est pas close. Les messages déjà à l'écran restent visibles, on ne peut plus en ajouter.
4. Les autres membres reçoivent le prénom et le texte. Pas le courriel.
5. À `terminee` ou `annulee`, le serveur oublie les messages. Aucune table ne les garde. Un joueur qui rouvre l'application ne les retrouve pas.
6. Un compte bloqué (LUM-155) ne peut ni envoyer ni recevoir dans une salle où l'autre est présent : le rejoindre est déjà refusé par LUM-155. Ce ticket vérifie seulement qu'un message n'est pas diffusé à un socket qui n'est plus membre.
7. Écran : fil sous la salle d'attente, sous le bandeau entre deux questions, et sous le classement. Champ et bouton « Envoyer ». Le champ est désactivé pendant la question, avec la phrase « La discussion reprend après la correction. ».

**Critères d'acceptation**
- [ ] Un message d'un membre est lu par les autres membres de la même salle, et par personne d'autre.
- [ ] Un message vide ou de plus de 200 caractères est refusé. Le onzième message dans la minute est refusé.
- [ ] Pendant une question ouverte, l'envoi est refusé et le champ est désactivé.
- [ ] Après la correction, l'envoi redevient possible, jusqu'à la question suivante.
- [ ] Après la fin ou l'annulation, plus aucun message n'est lisible, ni par l'API, ni dans l'export du compte.
- [ ] Le courriel n'apparaît pas dans le fil.

**Tests de validation**
- `apps/server/test/api/messages_partie_test.dart` : diffusion aux membres seulement, vide, 201 caractères, 11e message, refus pendant la question, acceptation entre les questions, oubli à la clôture, absence dans l'export.
- `apps/mobile/test/ui/discussion_partie_test.dart` : envoi, réception, champ désactivé pendant la question, phrase « La discussion reprend après la correction. ».
- Commandes : `dart test test/api/messages_partie_test.dart` dans `apps/server` ; `flutter test test/ui/discussion_partie_test.dart` dans `apps/mobile`.

**Références** : hors feuille de route v2. Partie : LUM-152. Export : LUM-147.

#### LUM-154 · Discussion vocale
**Dev A + Dev B · L, découpé en 154a (mise en relation) et 154b (micro dans l'application) · Priorité P2 · J7** · `jeu` `serveur` `app`
**Dépend de** : LUM-152 · **Bloque** : —
**Pourquoi P2** : la voix est demandée en plus de l'écrit. Si elle échoue sur un appareil, l'écrit de LUM-153 suffit pour terminer la partie. Le score n'en dépend pas.

**Contexte** : avec 4 personnes au plus, chaque appareil peut parler directement aux autres. Le serveur ne transporte pas la voix : il ne fait qu'échanger les messages de mise en relation (WebRTC). **Rien n'est enregistré**, ni sur le téléphone, ni sur le serveur, ni dans PostgreSQL. Il n'y a pas de colonne audio, ni de fichier.

La voix suit les mêmes fenêtres que l'écrit : salle d'attente, entre deux questions, écran du gagnant. Elle est coupée pendant une question ouverte.

**Objectif** : parler en direct, en appuyant sur un bouton, sans que la voix survive à la partie.

**Travail à faire, 154a (mise en relation)** :
1. Messages WebSocket `offre`, `reponse`, `candidat`, relayés uniquement aux membres de la salle, sans être écrits en base.
2. Quand un joueur quitte, envoyer `voix_finie` aux autres pour qu'ils coupent ce flux.
3. Vérifier par le schéma de migration qu'aucune table de J7 n'a de colonne audio, texte de message durable, ou objet binaire.

**Travail à faire, 154b (micro)** :
1. Bouton « Parler », maintenu pour parler, relâché pour couper. Un appui dure 30 s au plus, puis le micro se ferme.
2. Demander l'autorisation du micro la première fois. Si elle est refusée, le bouton disparaît et une phrase reste : « Le micro est désactivé. La discussion écrite reste disponible. » La partie continue.
3. Si la mise en relation échoue, la même phrase s'affiche. Aucun score n'est perdu.
4. Pendant une question ouverte, le bouton est désactivé et un flux encore ouvert est coupé.
5. Android : permission `RECORD_AUDIO`, demandée au moment du bouton, pas au lancement de l'application. Web : `getUserMedia` au même moment. Aucune API d'enregistrement (`MediaRecorder`, fichier, ou équivalent) n'est appelée.
6. Sur un navigateur sans micro, l'écrit reste utilisable.

**Critères d'acceptation**
- [ ] Deux comptes dans la même salle échangent la mise en relation. Un compte hors de la salle ne reçoit pas ces messages.
- [ ] Aucune donnée audio n'est écrite en base, dans l'export du compte, ni dans un fichier de l'application.
- [ ] Relâcher le bouton, ou atteindre 30 s, coupe l'envoi.
- [ ] Pendant une question, le micro est coupé et le bouton est inactif.
- [ ] Micro refusé ou mise en relation impossible : la partie et l'écrit fonctionnent encore, avec la phrase prévue.
- [ ] Le départ d'un joueur coupe sa voix pour les autres.

**Tests de validation**
- `apps/server/test/api/voix_partie_test.dart` : relais `offre` / `reponse` / `candidat` aux membres seulement, `voix_finie` au départ, aucun écrit en base pendant un échange de signalisation.
- `apps/mobile/test/ui/voix_partie_test.dart` : bouton « Parler », coupure à 30 s, bouton inactif pendant la question, phrase de repli si le micro est refusé, aucun appel d'enregistrement (doublure du micro).
- Essai manuel, consigné dans `docs/PASSATION.md` au moment de la réalisation : deux téléphones, ou un téléphone et Chrome, s'entendent dans l'attente, se taisent pendant la question, et ne produisent aucun fichier audio.
- Commandes : `dart test test/api/voix_partie_test.dart` dans `apps/server` ; `flutter test test/ui/voix_partie_test.dart` dans `apps/mobile`.

**Références** : hors feuille de route v2. Partie : LUM-152. Écrit de repli : LUM-153.

#### LUM-155 · Camarades : demande, acceptation, retrait, blocage
**Dev A + Dev B · M · Priorité P2 · J7** · `jeu` `compte` `app` `serveur`
**Dépend de** : LUM-146, LUM-150, LUM-152, LUM-147 · **Bloque** : —
**Pourquoi P2** : devenir camarade est demandé à la fin de la partie. La partie peut se terminer sans cela. La suppression de compte (LUM-147) doit emporter ces liens, d'où la dépendance.

**Contexte** : à l'écran du gagnant, chaque joueur peut proposer aux autres de devenir camarades. **Les deux doivent être d'accord.** Tant que l'autre n'a pas accepté, rien n'est affiché comme un lien établi. On peut aussi retirer un camarade, ou bloquer quelqu'un. Un blocage retire le lien s'il existait, empêche une nouvelle demande, et empêche de se retrouver dans la même salle.

Le nom affiché est le prénom. Le courriel n'est pas montré. La liste des camarades fait partie des données du compte : elle est dans l'export, et elle est effacée avec le compte.

**Objectif** : une liste de camarades acceptés, des invitations depuis la partie, et un blocage qui sépare vraiment les deux comptes.

**Travail à faire** :
1. Table `liens` : `compte_a`, `compte_b` (toujours rangés pour qu'une paire n'existe qu'une fois), `statut` (`demande`, `accepte`, `bloque`), `demandeur`, `cree_le`.
2. `POST /v1/camarades` `{ compte }` crée une demande, ou accepte si l'autre a déjà demandé. Demander deux fois ne crée pas deux lignes. Se demander à soi-même renvoie `soi_meme`. Si un blocage existe dans un sens ou dans l'autre, renvoie `bloque`.
3. `POST /v1/camarades/{compte}/accepter` et `POST /v1/camarades/{compte}/refuser`. Refuser efface la demande.
4. `DELETE /v1/camarades/{compte}` retire un camarade accepté.
5. `POST /v1/blocages` `{ compte }` pose `bloque`, efface un lien accepté, et annule une demande en cours. `DELETE /v1/blocages/{compte}` lève le blocage, **sans** recréer le lien : il faudra une nouvelle demande.
6. Rejoindre une salle (LUM-151) échoue avec `bloque` si l'un des présents a bloqué l'arrivant, ou l'inverse.
7. Invitation : depuis la liste des camarades, « Inviter » crée une salle (livre, niveau, places) et envoie le code aux camarades choisis qui sont connectés au WebSocket. S'ils ne sont pas connectés, le code les attend 24 h sur `GET /v1/invitations`, puis il expire. Accepter l'invitation rejoint la salle.
8. Écrans : sur le bilan, « Devenir camarades » par joueur, puis « Demande envoyée » ou « Camarades ». Dans le compte, la liste, « Retirer », « Bloquer », et les demandes reçues (« Accepter », « Refuser »).
9. Suppression du compte (LUM-147) : effacer toutes les lignes `liens` du compte, et les invitations. L'export du compte contient la liste des prénoms camarades, pas les messages, pas la voix.

**Critères d'acceptation**
- [ ] A propose à B. B n'est pas camarade tant qu'il n'a pas accepté. Après acceptation, chacun voit l'autre dans sa liste.
- [ ] B peut refuser. A peut retirer le lien ensuite. Une demande en double ne crée pas deux lignes. Personne ne peut se demander à soi-même.
- [ ] Bloquer retire le lien, annule la demande, et empêche de rejoindre une salle où l'autre est présent. Lever le blocage ne recrée pas le lien.
- [ ] Une invitation mène à la salle si le code est encore valable, et expire au bout de 24 h.
- [ ] Supprimer le compte retire les liens, les blocages et les invitations. L'export ne contient ni message de salle, ni audio.
- [ ] Le courriel n'est affiché nulle part sur ces écrans.

**Tests de validation**
- `apps/server/test/api/camarades_test.dart` : demande, double demande, acceptation, refus, retrait, soi-même, blocage, salle refusée, levée du blocage sans recréer le lien, invitation, expiration 24 h, suppression de compte, export sans message ni audio.
- `apps/mobile/test/ui/camarades_test.dart` : bouton sur le bilan, « Demande envoyée », liste du compte, accepter, refuser, retirer, bloquer.
- Commandes : `dart test test/api/camarades_test.dart` dans `apps/server` ; `flutter test test/ui/camarades_test.dart` dans `apps/mobile`.

**Références** : hors feuille de route v2. Compte : LUM-146. Suppression et export : LUM-147. Bilan de partie : LUM-152.

---

### Ce qui n'est pas prévu, et pourquoi

| Élément | Pourquoi il n'est pas prévu | Comment l'ajouter si vous changez d'avis |
| --- | --- | --- |
| **Application iPhone native (App Store)** | Le compte Apple coûte 99 $ par an. Le site Web fonctionne déjà sur iPhone (Safari, testé par LUM-104 et LUM-111). | Le code Flutter est réutilisable. Il faudra : un compte Apple, un Mac pour construire l'application, des icônes et des autorisations iOS, TestFlight, et une fiche App Store. Si la connexion Google est proposée, il faudra vérifier la règle 4.8 de l'App Store sur l'option de connexion respectueuse de la vie privée, ce qui peut imposer la connexion Apple. Comptez 6 à 8 tickets. |
| **IA ou ML (par exemple pour accepter les paraphrases)** | Ce n'est pas nécessaire pour des trous portant sur des mots précis. Ce serait risqué : « Caïn tua Abel » et « Abel tua Caïn » paraissent presque identiques pour un modèle. Ce serait aussi lourd (environ 118 Mo). | En complément seulement, désactivable, et sans jamais pouvoir faire accepter une erreur critique (section 2.4). |
| **Publicité** | Contraire au but du projet (une application gratuite et sobre autour de la Bible). | — |
| **Connexion par courriel** | La connexion Google couvre la grande majorité des utilisateurs Android, et elle ne demande aucun service d'envoi de courriels. | Lien magique par courriel, si des utilisateurs le demandent (LUM-140). |

---

## 9. Récapitulatif de tous les tickets

| Ticket | Titre | Resp. | Taille | Prio. | Jalon | Dépend de |
| --- | --- | --- | --- | --- | --- | --- |
| 000 | **Présentation du projet** | A+B | S | P0 | J1 | — |
| 001 | Licence Segond | A | S | P0 | J1 | — |
| 002 | Registre des décisions | A+B | S | P1 | J1 | — |
| 003 | Questions ouvertes | A+B | S | P0 | J1 | — |
| 004 | Monorepo et CI | A | M | P0 | J1 | 007 |
| 005 | Compte Google Play | Resp. | S | P1 | J2 | 003 |
| 006 | Projet GitHub | Resp. | S | P0 | J1 | — |
| 007 | Environnement de dev | A+B | S | P0 | J1 | — |
| 008 | Mini-corpus provisoire | B | S | P0 | J1 | 004, 040 |
| 010 | Télécharger la Segond | A | S | P0 | J1 | 001, 004 |
| 011 | Parseur USFM | A | M | P0 | J1 | 010 |
| 012 | Identifiants OSIS | A | S | P0 | J1 | 011 |
| 013 | Normalisation | A | S | P0 | J1 | 011 |
| 014 | Métadonnées des livres (Marc en J1, les 66 en J2) | B+rel. | M | P1 | J1 | 012 |
| 015 | Intégrité | A | M | P1 | J2 | 012 |
| 016 | corpus.sqlite | A | M | P0 | J1 | 012, 013, 014, 024, 027 |
| 020 | Mots vides | A | S | P0 | J1 | 013 |
| 021 | Extraction des noms propres | A | M | P0 | J1 | 013 |
| 022 | Relecture du lexique | A+rel. | M | P0 | J1 | 021 |
| 023 | Éligibilité | A | M | P0 | J1 | 020, 022 |
| 024 | Mots masquables | A | M | P0 | J1 | 020, 022, 023 |
| 025 | Notoriété | A | M | P1 | J1 | 003, 023 |
| 026 | Difficulté | A | S | P1 | J1 | 025 |
| 027 | Allocation | A | M | P0 | J1 | 023, 026 |
| 028 | Outil d'échantillon | A | S | P1 | J2 | 024 |
| 029 | Relecture des 66 livres | Rel. | L | P1 | J2 | 028 |
| 030 | Format des annotations | A | M | P0 | J1 | 012 |
| 031 | Pré-annotateur des entités | A | L | P0 | J1 | 022, 030 |
| 032 | Pré-annotateur des locuteurs et péricopes | B | M | P1 | J1 | 030 |
| 033 | Marc : entités | Rel.+A | L | P0 | J1 | 031 |
| 034 | Marc : locuteurs | Rel. | M | P0 | J1 | 032, 033 |
| 035 | Marc : événements | Rel. | L | P0 | J1 | 030 |
| 036 | Marc : péricopes et sensibles | Rel. | M | P0 | J1 | 032 |
| 037 | Mesure de l'effort et ordre des livres | A+B | S | P1 | J1 | 033–036 |
| 038 | Genèse : palier B | Rel.+A | L | P1 | J2 | 037 |
| 039 | Palier B, livres suivants (un ticket par livre) | Rel. | L | P2 | J6 | 037, 038 |
| 040 | Modèles de domaine | A+B | M | P0 | J1 | 004 |
| 041 | Accès au corpus | A | S | P0 | J1 | 040, 016 |
| 042 | Graine, PRNG, empreinte | A | S | P0 | J1 | 040 |
| 043 | TROU_CHOIX | A | M | P0 | J1 | 041, 042, 024 |
| 044 | TROU_LIBRE | A | S | P0 | J1 | 043 |
| 045 | CHAPITRE | A | S | P0 | J1 | 041, 042 |
| 046 | EPISODE | A | S | P1 | J1 | 045, 036 |
| 047 | QUI | A | M | P1 | J1 | 043, 033, 034 |
| 048 | ORDRE | A | M | P1 | J1 | 042, 035 |
| 049 | VF | A | M | P1 | J1 | 047, 036 |
| 050 | Série de découverte | A | M | P0 | J1 | 027, 043, 044, 045 |
| 051 | Série de révision | A | S | P0 | J1 | 050, 073 |
| 052 | Tests de référence (golden) | A | S | P0 | J1 | 043–049 |
| 053 | Performance du générateur | A | S | P1 | J2 | 050, 003 |
| 060 | Normalisation de la saisie | B | S | P0 | J1 | 040, 013, 020 |
| 061 | Distance et seuils | B | S | P0 | J1 | 060 |
| 062 | Noms propres voisins | B | S | P0 | J1 | 061, 022 |
| 063 | Trous multiples et garde-fous | B | M | P0 | J1 | 040, 061 |
| 064 | Corpus de test du validateur | A+B | M | P1 | J2 | 062, 063 |
| 065 | Test de compatibilité entre les modèles | A+B | M | P0 | J1 | 046–049, 050, 063, 071, 083 |
| 070 | Journal | B | S | P0 | J1 | 040 |
| 071 | Projections | B | M | P0 | J1 | 008, 040, 070 |
| 072 | Niveaux et séries | B | M | P0 | J1 | 008, 071 |
| 073 | Leitner | B | M | P0 | J1 | 071 |
| 074 | Cas limites | B | M | P1 | J1 | 040, 072 |
| 080 | Guide éditorial | Rel. | S | P1 | J1 | — |
| 081 | Banque et rendu | B | S | P0 | J1 | 040 |
| 082 | Grammaires | B | M | P1 | J2 | 081 |
| 083 | Sélection sans répétition | B | S | P1 | J1 | 081, 070 |
| 084 | Rédaction de la banque | Rel. | L | P1 | J2 | 080, 081, 014 |
| 085 | Relecture de la banque | Rel. | M | P1 | J2 | 084, 082 |
| 090 | Squelette de l'app | B | M | P0 | J1 | 004, 007 |
| 091 | Données Android | B | M | P0 | J1 | 090, 008, 070 |
| 092 | Données Web | B | M | P0 | J1 | 090, 008, 070 |
| 093 | Calculs hors du fil d'interface | B | M | P1 | J1 | 091, 092, 050 |
| 094 | **Tranche verticale Marc** | A+B | L | P0 | J1 | (voir ticket) |
| 095 | Catalogue | B | S | P1 | J2 | 091/092, 071 |
| 096 | Écran livre | B | S | P1 | J1 | 072 |
| 097 | Écran question | B | L | P0 | J1 | 090, 040 |
| 098 | Retour et bilan | B | M | P0 | J1 | 097, 063, 083 |
| 099 | Interface de révision | B | S | P1 | J1 | 040, 073, 098 |
| 100 | Sauvegarde | B | M | P1 | J2 | 091, 092, 071 |
| 101 | Accessibilité | B | M | P1 | J2 | 095–099 |
| 102 | Intro, paramètres, À propos | B | S | P1 | J2 | 090, 001, 025 |
| 103 | Déploiement Web | B | S | P1 | J1 | 092 |
| 104 | Adaptation Web | B | S | P1 | J2 | 097 |
| 105 | Publication Android | B | M | P1 | J3 | 090, 106, 107 |
| 106 | Identité de l'app | B | S | P0 | J2 | 003 |
| 107 | Rapports de plantage (Sentry) | B | M | P1 | J2 | 090, 003 |
| 108 | Nom de domaine : achat et branchement | B | S | P0 | J3 | 003, 103 |
| 110 | Relecture des questions | Rel. | L | P0 | J3 | J2, 028 |
| 111 | Matrice d'appareils | A+B | M | P1 | J3 | 104, 105 |
| 112 | Poids et performance | B | S | P1 | J3 | 003, 105, 103 |
| 113 | Robustesse | A+B | M | P1 | J3 | 074, 100 |
| 114 | Fiche Play et confidentialité | A | S | P1 | J3 | 003, 106, 102, 107, 108 |
| 115 | Builds et kit de recrutement | A+B | S | P1 | J3 | 105, 110, 111, 113 |
| 120 | Test fermé Google Play | A | S | P0 | J3 | 005, 105, 107, 110, 111, 113, 114, 115 |
| 121 | Bêta Web | B | S | P1 | J3 | 103 |
| 122 | Recrutement sur 12 canaux | A+B | M | P0 | J3 | 120, 121, 115 |
| 123 | Suivi des 14 jours | A | M | P0 | J3 | 122 |
| 124 | Retours et correctif | A+B | M | P0 | J3 | 122 |
| 130 | Production Google Play | A | S | P0 | J4 | 123, 124 |
| 131 | Production Web | B | S | P0 | J4 | 103, 108, 124 |
| 132 | Support et maintenance | A | S | P1 | J4 | 108 |
| 140 | Connexion Google : choix et faisabilité | B | M | P0 | J5 | 090, 103, 105 |
| 141 | Instance Oracle Cloud | A | M | P0 | J5 | 108 |
| 142 | Base PostgreSQL | A | M | P0 | J5 | 004, 040 |
| 143 | API : socle et sessions | A | L | P0 | J5 | 140, 142 |
| 144 | API : événements | A | M | P0 | J5 | 142, 143, 070 |
| 145 | Synchronisation dans l'app | B | L | P0 | J5 | 144, 091, 092 |
| 146 | Écran Compte et cas particuliers | B | M | P0 | J5 | 145, 140, 143 |
| 147 | Suppression, export, conformité | A+B | M | P0 | J5 | 146, 114 |
| 148 | Déploiement du serveur | A | M | P0 | J5 | 141, 143, 144 |
| 149 | Sauvegardes, surveillance, recette J5 | A+B | M | P0 | J5 | 146, 147, 148 |
| 150 | Règles de la partie : score, temps, égalité, absence | A | M | P2 | J7 | 040, 050, 063 |
| 151 | Salon : choix des places, code, attente | A+B | L | P2 | J7 | 150, 143, 146 |
| 152 | Partie, scores et gagnant | A+B | L | P2 | J7 | 151, 150 |
| 153 | Discussion écrite | A+B | M | P2 | J7 | 152 |
| 154 | Discussion vocale | A+B | L | P2 | J7 | 152 |
| 155 | Camarades : demande, acceptation, retrait, blocage | A+B | M | P2 | J7 | 146, 150, 152, 147 |

**Total : 116 tickets** (le ticket de présentation, 99 tickets de J1 à J4, 10 tickets pour J5, et 6 tickets pour J7). Une fois découpés les tickets de taille L, on en compte environ 140. Le jalon J6 ajoute ensuite un ticket par livre enrichi (modèle LUM-039). Les tickets J7 sont aussi sur GitHub : #207 à #213.

## 10. Questions encore ouvertes

| Question | Recommandation | Ticket |
| --- | --- | --- |
| Q1 : rapports de plantage | ✅ Décidé : oui, avec Sentry (gratuit), sur Android et sur le Web | LUM-107 |
| Q2 : livres du palier B au lancement | ✅ Décidé : Marc et la Genèse. Les autres livres arrivent après le lancement, dans l'ordre fixé par LUM-037 | LUM-037, LUM-039 |
| Q5 : type de compte Google Play | ✅ Décidé : compte personnel, d'où le test fermé de 12 testeurs pendant 14 jours | LUM-005, E10 |
| Q6 : appareils de référence | Un Android d'entrée de gamme (2 à 3 Go de RAM) et Chrome sur un ordinateur portable ordinaire | LUM-003 |
| Q7 : seuils de validation | 60, 70 et 75 % (section 4.5), à revoir après J1 | LUM-003 |
| Q9 : nom de domaine | ✅ Décidé : le site sur votre domaine dès le lancement, l'API sur `api.<domaine>` à J5. Il reste à choisir le nom exact | LUM-108 |
| Q8 : méthode de connexion | ✅ Proposé : Google uniquement. L'option Web est confirmée par le test de faisabilité | LUM-140 |
| Application destinée aux enfants ? | Non, pour ne pas relever des règles « Familles » de Google | LUM-114 |
| `applicationId` | `org.godschildren.lumiere`, à valider (irréversible) | LUM-106 |
