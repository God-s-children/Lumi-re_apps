# Feuille de route — Application de quiz biblique

Document de cadrage, de spécification et de planification. **Version 2 du 3 décembre 2026, révisée le 4 décembre 2026** pour l'aligner sur les décisions prises avec l'équipe et sur les tickets (`docs/Lumiere-Tickets.md`). En cas de doute, ce sont les tickets qui font foi.

**Lumière** : application Flutter pour **Android et le Web** (le site fonctionne aussi sur iPhone ; pas d'application iPhone native), francophone, qui propose un parcours de quiz sur toute la Bible, de la Genèse à l'Apocalypse. Les questions sont générées de façon déterministe à partir d'un corpus biblique annoté, sans modèle de langage et sans banque de questions écrites à la main. Il n'y a **pas de versions** (V1, V2…) : un seul plan pour l'application complète, découpé en **jalons J1 à J6**. Jusqu'au lancement (J4), l'application fonctionne entièrement sur l'appareil, sans compte. Les comptes Google facultatifs et la synchronisation entre appareils arrivent au jalon J5, sur un backend Dart et PostgreSQL.

---

## Ce qui change par rapport à la version 1

**Révision du 4 décembre 2026** : Android et Web dès J1, pas d'application iPhone (D14) ; aucun modèle d'IA ni de ML (D15) ; Web sur Cloudflare Pages et sur votre propre nom de domaine (D16, Q9) ; compte Google Play personnel (D17) ; rapports de plantage avec Sentry (Q1) ; plus de versions mais des jalons J1 à J6 (D20) ; connexion Google uniquement au jalon J5 (D21, Q8) ; 12 canaux de recrutement, le canal TestFlight étant retiré. Les mentions « V1 », « V1.1 » et « V2 » ci-dessous ont été remplacées par les jalons.

Changements de la version 2 par rapport à la version 1 :

1. **Lancement sans serveur.** Jusqu'au lancement (J4), l'application est jouable entièrement hors ligne, avec un profil local anonyme. Le backend Dart, PostgreSQL et Oracle Cloud arrivent au jalon J5 (décision D1).
2. **Journal d'événements.** Toute la progression est dérivée d'un journal de réponses en ajout seul. La synchronisation (J5) devient une simple union de journaux, sans conflit possible (D2).
3. **Couverture et révision séparées.** Le pourcentage d'étude ne fait que monter, mais un verset raté revient en révision (répétition espacée de type Leitner) au lieu d'être perdu pour toujours (D3).
4. **Pourcentage sur les versets éligibles.** Les généalogies et les listes impropres aux questions ne bloquent plus l'accès à 100 % (D4).
5. **Budget de versets par niveau.** Chaque niveau reçoit sa propre tranche de versets, calculée à la construction du corpus. Les passages célèbres ne sont plus tous consommés au niveau 1, et le nombre de niveaux s'adapte à la taille du livre (D5).
6. **Annotation, une phase à part entière.** Elle se fait en deux paliers : un palier automatique (A) et un palier manuel (B) (D6).
7. **Pas de ML.** Le validateur est purement lexical. Aucun modèle d'IA ni de ML n'est prévu (D7, remplacée par D15).
8. **Backend Shelf.** Serverpod est écarté, car incompatible avec un domaine en Dart pur (D8).
9. **Oracle Cloud.** Le plan d'hébergement tient compte de la réduction du Always Free du 15 juin 2026 et de la règle d'inactivité (D9).
10. **Recrutement bêta.** Show HN est retiré. Avec le retrait de TestFlight (révision du 4 décembre), il reste 12 canaux.

---

## Table des matières

0. [Conventions de lecture](#0-conventions-de-lecture)
1. [Vision, objectifs et principes](#1-vision-objectifs-et-principes)
2. [Décisions structurantes](#2-décisions-structurantes)
3. [Glossaire](#3-glossaire)
4. [Périmètre par jalon](#4-périmètre-par-jalon)
5. [Architecture](#5-architecture)
6. [Corpus biblique (CORP)](#6-corpus-biblique-corp)
7. [Annotation et allocation des niveaux (ANN)](#7-annotation-et-allocation-des-niveaux-ann)
8. [Modèles de domaine (DOM)](#8-modèles-de-domaine-dom)
9. [Générateur de questions (GEN)](#9-générateur-de-questions-gen)
10. [Validateur de réponses (VAL)](#10-validateur-de-réponses-val)
11. [Moteur de progression (PROG)](#11-moteur-de-progression-prog)
12. [Moteur d'encouragement (ENC)](#12-moteur-dencouragement-enc)
13. [Client Flutter (CLI)](#13-client-flutter-cli)
14. [Jalon J5 : comptes, backend et synchronisation (SRV, SYNC)](#14-jalon-j5--comptes-backend-et-synchronisation-srv-sync)
15. [Paramètres réglables](#15-paramètres-réglables)
16. [Phases, lots et jalons](#16-phases-lots-et-jalons)
17. [Bêta-test pré-lancement et recrutement](#17-bêta-test-pré-lancement-et-recrutement)
18. [Pile technique](#18-pile-technique)
19. [Coûts](#19-coûts)
20. [Risques](#20-risques)
21. [Questions ouvertes](#21-questions-ouvertes)

---

## 0. Conventions de lecture

- Chaque exigence porte un identifiant stable (`CORP-03`, `GEN-07`, etc.). Les tickets y font référence.
- Chaque phase est découpée en lots (`P4-L2`, etc.). En règle générale, **un lot donne un ticket** (une epic s'il est gros), et ses critères d'acceptation reprennent ceux du lot.
- « Doit » signifie obligatoire, « devrait » recommandé, « peut » optionnel.
- Les valeurs chiffrées des règles sont des **paramètres** (section 15). Elles ne sont pas codées en dur et seront calibrées sur Marc et Genèse.

---

## 1. Vision, objectifs et principes

### Vision

L'utilisateur parcourt la Bible livre par livre et niveau par niveau, dans des séries de 10 à 20 questions. Les questions sont produites par des algorithmes déterministes à partir d'un corpus biblique structuré et annoté. Les réponses libres sont corrigées par un validateur souple qui accepte une faute de frappe, refuse une erreur nette et indique ce qui manque. Après chaque question ou série, l'application encourage l'utilisateur avec des messages en français, tous relus et validés à l'avance.

L'application vise l'**étude**, pas seulement le jeu. On mesure ce qu'on a parcouru (la couverture) et on retravaille ce qu'on a raté (la révision).

### Objectifs

- Proposer un quiz biblique francophone sur les 66 livres, sur Android et sur le Web (y compris Safari sur iPhone).
- Garantir la fidélité du texte grâce à une traduction française libre de droits : la Louis Segond 1910, sous réserve du contrôle de l'édition numérique exacte.
- Générer toutes les questions par algorithme, sans banque statique ni modèle de langage.
- Fonctionner entièrement hors ligne, sans compte. Seuls les rapports de plantage, sans donnée personnelle, quittent l'appareil (Q1). Les comptes restent facultatifs, même après J5.
- Publier sur Google Play et sur le Web après un vrai bêta-test, dont le test fermé Android obligatoire.

### Principes non négociables

- **PR-1** Aucun modèle génératif pour rédiger des questions, des corrections ou des encouragements.
- **PR-2** Aucune banque de questions écrites à la main comme contenu de production. Les **métadonnées** du corpus (entités, événements, notoriété), elles, peuvent être saisies à la main. C'est même nécessaire.
- **PR-3** Seuls des textes relus et validés s'affichent : versets du corpus, gabarits de questions validés, messages d'encouragement validés.
- **PR-4** Le domaine métier est écrit en Dart pur, sans dépendance à Flutter, Drift ou Shelf, et il est testable hors interface.
- **PR-5** À entrée identique, le générateur produit exactement la même question.
- **PR-6** L'hébergement (site Web, puis serveur à J5) vise 0 € par mois, hors nom de domaine.

---

## 2. Décisions structurantes

Chaque décision peut être remise en cause. La colonne « Si on revient dessus » indique les tickets touchés.

| ID | Décision | Alternative écartée | Si on revient dessus |
| --- | --- | --- | --- |
| D1 | Jusqu'au lancement (J4) : hors ligne, profil local anonyme, sans compte ni serveur. Comptes et synchronisation au jalon J5. | Compte et synchronisation dès le lancement | La phase 12 remonte avant la phase 10. Ajouter la suppression de compte et la fiche de données dès la bêta. |
| D2 | L'état utilisateur est dérivé d'un **journal d'événements en ajout seul** (`AnswerEvent`, `SeriesEvent`). Les tables d'état ne sont que des projections recalculables. | Tables d'état modifiées directement | Il faudrait écrire une politique de conflit pour chaque table à J5. |
| D3 | La **couverture** (les versets vus) est distincte du **pool de génération**. Les versets ratés entrent dans une **file de révision** de type Leitner. | Un verset vu n'est jamais resservi, même raté (v1) | Supprimer PROG-09 et les séries de révision. |
| D4 | Le pourcentage d'étude est calculé sur les **versets éligibles** du livre. | Calcul sur le total des versets (v1) | 100 % devient inatteignable pour les livres à généalogies. |
| D5 | Chaque niveau reçoit un **budget de versets** fixé à la construction du corpus, par tri sur un score de difficulté. Le nombre de niveaux va de 1 à 10 selon la taille du livre. | Pool unique partagé par tous les niveaux (v1) | Retour au problème des versets célèbres consommés au niveau 1. |
| D6 | L'annotation se fait en deux paliers. **A** : automatique, relu par échantillon, sur les 66 livres. **B** : manuel, sur une liste de livres prioritaires (Q2). Les patrons qui exigent le palier B ne sont actifs que sur les livres annotés en B. | Tout annoter à la main avant le lancement | Planning de la phase 3 beaucoup plus long. |
| D7 | Pas de modèle ML. Validateur lexical uniquement. **Remplacée par D15.** | Embeddings INT8 embarqués (environ 118 Mo) | Voir « Ce qui n'est pas prévu » dans les tickets. |
| D8 | Backend (J5) en **Shelf**. | Serverpod, dont les modèles générés contredisent PR-4 | — |
| D9 | Hébergement du serveur (J5) sur Oracle Cloud Always Free, **compte converti en paiement à l'usage** avec alerte budgétaire, PostgreSQL installé et administré soi-même. | Rester en compte gratuit seul, exposé à la récupération des instances inactives | Réévaluer en phase 12 (voir R4). |
| D10 | Louis Segond 1910, canon protestant de 66 livres, sans deutérocanoniques. Cette limite est annoncée dans la fiche de l'application. | — | Il faudrait une autre traduction et un autre corpus. |
| D11 | **Marc** sert de livre pilote pour toute la chaîne. **Genèse** sert à calibrer la grille des niveaux. | Genèse seule | — |
| D12 | Un verset devient « vu » quand la question qui le porte **reçoit une réponse**, pas quand elle s'affiche. Une série interrompue est restaurée à l'identique. | Marquage à l'affichage (v1) | — |
| D13 | Le vouvoiement est utilisé dans toute l'interface et dans les encouragements. | Tutoiement | Reprendre la banque d'encouragements. |
| D14 | **Android et Web**, pas d'application iPhone native (le site fonctionne sur Safari iPhone). | iOS natif (compte Apple à 99 $ par an) | Voir « Ce qui n'est pas prévu » dans les tickets. |
| D15 | Aucun modèle d'IA ni de ML : cinq algorithmes écrits par l'équipe (générateur, validateur, progression, encouragements, pré-annotateur). | Modèle de langage ou embeddings | — |
| D16 | Site Web sur **Cloudflare Pages**, avec les en-têtes COOP et COEP pour le stockage rapide (OPFS). | Firebase Hosting, GitHub Pages | Changer d'hébergeur ne touche que le déploiement. |
| D17 | Compte Google Play **personnel** (d'où le test fermé de 12 testeurs pendant 14 jours). | Compte organisation (D-U-N-S) | Le test fermé n'est plus obligatoire. |
| D18 | Identifiant d'application Android (écrit par LUM-106). | — | Irréversible après la première publication. |
| D19 | Méthode de connexion Google sur le Web (écrite par LUM-140). | — | — |
| D20 | **Pas de versions** : un seul plan, découpé en jalons J1 à J6. | V1, V1.1, V2 | — |
| D21 | Comptes **Google uniquement** et synchronisation au jalon J5. | Courriel et mot de passe, lien magique | Lien magique possible plus tard. |
| D22 | Nom de domaine choisi (écrit par LUM-108). | — | — |

---

## 3. Glossaire

| Terme | Définition |
| --- | --- |
| Verset éligible | Verset qui peut porter une question (ANN-A1). Les autres restent affichables comme contexte. |
| Verset support | Verset sur lequel porte une question. Une fois la question répondue, il est marqué vu. Les versets affichés comme contexte et les distracteurs ne sont **pas** des versets supports. |
| Couverture | Ensemble des versets éligibles vus dans un livre. Elle ne fait que croître. Le pourcentage d'étude en découle. |
| Budget de niveau | Sous-ensemble des versets éligibles d'un livre attribué à un niveau (ANN-ALLOC). |
| Pool de découverte | Versets du budget d'un niveau qui n'ont pas encore été vus. Les séries de découverte y puisent. |
| File de révision | Versets ratés, planifiés selon des boîtes Leitner (PROG-09). |
| Série de découverte | Série construite à partir du pool de découverte d'un niveau. Elle compte pour la validation et le déverrouillage. |
| Série de révision | Série construite à partir de la file de révision. Elle ne change ni la couverture ni les déverrouillages. |
| Patron | Type de question (`TROU_CHOIX`, `VF`, etc.) avec ses règles de génération. |
| Empreinte | Identifiant stable d'une question générée (GEN-03). |
| Palier d'annotation | A = automatique, B = manuel (section 7). |
| Palier de couverture | Seuils de 10, 25, 50, 75 et 100 % qui déclenchent un encouragement. |
| Profil | Identité locale anonyme (UUID). Elle peut être rattachée à un compte Google à partir de J5. |
| Niveau épuisé | Niveau dont le pool de découverte ne suffit plus pour une série de longueur minimale. |
| Livre couvert | Livre dont tous les versets éligibles ont été vus (100 %). |

---

## 4. Périmètre par jalon

| Fonction | Jusqu'au lancement (J1 à J4) | J5 | J6 |
| --- | --- | --- | --- |
| 66 livres, patrons de palier A | ✔ | | |
| Patrons de palier B | Livres prioritaires (Q2) | Extension progressive | Tous les livres visés |
| Séries de découverte, 1 à 10 niveaux par livre | ✔ | | |
| Révision des erreurs (Leitner) | ✔ | | |
| Encouragements et paliers de couverture | ✔ | | |
| Profil local, export et import d'une sauvegarde | ✔ | | |
| Comptes, synchronisation multi-appareils | | ✔ | |
| Suppression et export du compte (exigences de Google Play, RGPD) | | ✔ | |
| Android (Google Play) et Web (Cloudflare Pages, votre domaine) | ✔ | ✔ | ✔ |
| Rapports de plantage (Sentry), sans donnée personnelle | ✔ | ✔ | ✔ |
| Application iPhone native, validateur sémantique (ML) | Non prévus (D14, D15) | | |

---

## 5. Architecture

### Jusqu'au lancement (J1 à J4) : tout sur l'appareil

```mermaid
flowchart TB
  subgraph app ["Application Flutter (Android, Web)"]
    UI["Présentation\nRiverpod + go_router"]
    DOM["Paquet domaine (Dart pur)\ngénérateur, validateur,\nprogression, encouragements"]
    CORPUS[("corpus.sqlite\nlecture seule, embarqué\ntextes + annotations + allocation")]
    USER[("user.sqlite (Drift)\njournal d'événements\n+ projections")]
    UI --> DOM
    DOM --> CORPUS
    DOM --> USER
  end
```

### Jalon J5 : ajout de la synchronisation

```mermaid
flowchart LR
  APP["Application\n(journal local)"] -->|"HTTPS : push / pull d'événements"| API["API REST Dart (Shelf)"]
  API --> PG[("PostgreSQL\nOracle Cloud, instance A1")]
  PG -->|"pg_dump chiffré quotidien"| BK[("Stockage hors instance")]
```

### Organisation du dépôt (monorepo)

```
/packages/domain          Dart pur : modèles, générateur, validateur, progression, encouragements
/packages/corpus_tools    CLI Dart : import, annotation A, contrôles, allocation, construction de corpus.sqlite
/data/source              texte source + fiche de licence + somme de contrôle
/data/annotations/<LIVRE> annotations B (YAML ou CSV), revues par pull request
/data/encouragements      banque et grammaires (YAML), liste des expansions relues
/apps/mobile              application Flutter
/apps/server              backend Shelf (J5)
```

Deux bases distinctes sur l'appareil : `corpus.sqlite` est remplacée à chaque mise à jour de l'application, tandis que `user.sqlite` n'est jamais écrasée. Une mise à jour du corpus ne touche donc jamais aux données de l'utilisateur.

L'intégration continue exécute les tests du domaine, les tests de référence du générateur, les contrôles d'annotation et le contrôle des expansions d'encouragement à chaque pull request.

---

## 6. Corpus biblique (CORP)

- **CORP-01 Source.** Le texte provient d'une édition numérique de la Segond 1910 dont la licence est vérifiée (domaine public confirmé pour **cette** édition). La fiche de licence indique la source, l'URL, la date de récupération et la somme de contrôle SHA-256 du fichier.
- **CORP-02 Identifiants.** Les identifiants sont stables, au format `LIVRE.CHAP.VERS` avec les codes de livres OSIS (`Gen.1.1`, `Mark.4.39`). Ils ne changent jamais d'une version du corpus à l'autre. Un verset supprimé garde son identifiant, qui n'est jamais réutilisé.
- **CORP-03 Normalisation.** Le texte est normalisé en Unicode NFC. Le texte affiché garde sa typographie d'origine (apostrophes, espaces insécables). Une forme normalisée distincte sert aux comparaisons (VAL-01).
- **CORP-04 Métadonnées des livres.** Pour chaque livre : identifiant, nom court, nom long, **forme nominale** (« le livre de la Genèse », « l'Évangile selon Marc », « l'épître aux Romains »), **forme génitive** (« du livre de la Genèse », « de l'Évangile selon Marc »), testament, catégorie et rang. Les encouragements utilisent ces formes pour éviter les fautes d'accord.
- **CORP-05 Catégories.** Pentateuque, Livres historiques, Livres poétiques, Prophètes, Évangiles, Actes, Épîtres, Apocalypse.
- **CORP-06 Versification.** Les écarts avec d'autres traditions sont documentés (par exemple Malachie 4 dans la Segond, 3 Jean à 15 versets). La référence affichée est celle de la Segond.
- **CORP-07 Rapport d'intégrité.** Il vérifie la présence des 66 livres, le nombre de chapitres par livre, le nombre de versets par chapitre (comparé à une table de référence de l'édition), les versets vides, les doublons et les caractères inattendus. Le build échoue si une anomalie n'est pas justifiée.
- **CORP-08 Versionnement.** Le corpus a un numéro de version sémantique. Le build produit `corpus.sqlite` et un `manifest.json` (version, somme de contrôle, nombres de livres, de versets et de versets éligibles, version de l'allocation).
- **CORP-09 Taille.** `corpus.sqlite` avec ses annotations doit rester sous 25 Mo (paramètre `CORPUS_TAILLE_MAX`). Depuis le 14 décembre 2026, la limite porte sur le fichier **embarqué et servi**, `corpus.sqlite.gz` (la base compressée en gzip, environ le quart de sa taille) : c'est lui que Cloudflare Pages limite à 25 Mio et qui pèse dans l'application. La base décompressée reste décrite par le manifeste (empreinte SHA-256 et taille).

---

## 7. Annotation et allocation des niveaux (ANN)

Le générateur ne peut produire de bonnes questions qu'à partir d'un corpus enrichi. L'annotation est le chantier le plus long du projet. Elle est donc découpée en deux paliers.

### Palier A : automatique, relu par échantillon, sur les 66 livres

- **ANN-A1 Éligibilité.** Chaque verset reçoit un indicateur `eligible` et un `motifExclusion`. Règles par défaut : moins de `ELIG_MIN_MOTS` mots porteurs de sens, ou verset de liste ou de généalogie (proportion de noms propres supérieure à `ELIG_MAX_NOMS_PROPRES`, ou motif « engendra… », recensements). Une liste de dérogations manuelles, dans un sens comme dans l'autre, est versionnée.
- **ANN-A2 Lexiques.** Liste française de mots vides, étendue au vocabulaire de la Segond (« car », « voici », « alors »…). Les négations, dont « point », n'en font jamais partie. Lexique des noms propres bibliques, extrait du corpus (majuscule hors début de phrase) puis validé à la main, avec leurs variantes orthographiques. Liste des titres divins (l'Éternel, Dieu, Seigneur, Christ…). Les noms propres et les titres divins ne sont **jamais** traités comme des mots vides.
- **ANN-A3 Mots masquables.** Pour chaque verset éligible, une liste ordonnée des mots porteurs de sens, classés par score (nom propre, puis rareté dans le livre façon IDF, puis longueur), avec leur catégorie (nom propre, titre divin, autre).
- **ANN-A4 Notoriété.** Un score de 0 à 1 par verset, calculé à partir d'une source ouverte servant d'indicateur (par exemple le nombre de références croisées ; licence à vérifier, voir Q3), avec des corrections manuelles possibles par passage.
- **ANN-A5 Difficulté.** Un score de 0 à 1 qui combine (1 − notoriété), la longueur du verset et la densité de noms propres, selon les poids `DIFF_POIDS_*`.
- **ANN-A6 Relecture par échantillon.** Pour chaque livre, `ANN_ECHANTILLON` versets tirés au hasard sont vérifiés : éligibilité correcte, mots masquables pertinents. Le taux d'erreur doit rester sous `ANN_ERREUR_MAX`, sinon on corrige les règles et on relance.

### Palier B : manuel, sur les livres prioritaires

- **ANN-B1 Entités.** Personnes et lieux, chacun avec un identifiant **désambiguïsé** (`PERS:jean-baptiste`, `PERS:jean-apotre`, `PERS:herode-le-grand`, `PERS:herode-antipas`, `LIEU:bethleem`) et un type. Les **mentions** relient chaque verset aux entités qu'il cite, avec la forme exacte du mot dans le texte.
- **ANN-B2 Événements.** Chaque événement a un identifiant, un libellé court relu (par exemple « Jésus apaise la tempête »), un **verset clé**, des versets supports, une **séquence** (le récit auquel il appartient) et un rang chronologique dans cette séquence. On ne compare que des événements d'une même séquence.
- **ANN-B3 Locuteurs.** Pour chaque parole rapportée, on indique qui parle (une entité).
- **ANN-B4 Péricopes.** Titre de l'épisode et plage de versets correspondante.
- **ANN-B5 Prudence.** L'indicateur `sensibleHorsContexte` marque les versets qui, isolés, trompent sur le sens : paroles d'adversaires, discours des amis de Job, « Il n'y a point de Dieu » (Psaume 14:1)… Ces versets sont exclus du patron vrai/faux et ne sont jamais affichés sans contexte.
- **ANN-B6 Format et contrôle.** Les annotations sont stockées dans des fichiers YAML ou CSV par livre dans `/data/annotations`. Un script vérifie que les références existent, que les entités sont définies, que les rangs sont cohérents et que chaque mention correspond à une forme réellement présente dans le texte. Toute modification passe par une pull request relue.

### Allocation des niveaux

- **ANN-ALLOC-1 Nombre de niveaux.** `nbNiveaux(livre) = clamp(floor(N_éligibles / VERSETS_MIN_PAR_NIVEAU), 1, 10)`. Par exemple, avec `VERSETS_MIN_PAR_NIVEAU = 30` : Genèse et Marc ont 10 niveaux, Ruth 2, Abdias, Philémon, Jude, 2 Jean et 3 Jean un seul.
- **ANN-ALLOC-2 Répartition.** Les versets éligibles sont triés par (difficulté croissante, identifiant), puis découpés en `nbNiveaux` tranches contiguës de tailles égales à une unité près. Le niveau 1 reçoit la tranche la plus facile.
- **ANN-ALLOC-3 Stockage.** Le résultat est stocké dans `corpus.sqlite` (table `level_allocation`) avec un numéro de version. Le calcul est déterministe et couvert par un test de référence.
- **ANN-ALLOC-4 Correspondance avec la grille.** Le niveau i d'un livre à n niveaux utilise la ligne `round(1 + (i−1) × 9 / (n−1))` de la grille de la section 9. Un livre à un seul niveau utilise la ligne `GRILLE_LIVRE_UNIQUE` (3 par défaut).

---

## 8. Modèles de domaine (DOM)

Tous ces modèles sont en Dart pur, immuables, sérialisables en JSON et partagés entre le client et le serveur.

**Corpus (lecture seule)**
- `Book` : id, nomCourt, nomLong, formeNominale, formeGenitive, testament, categoryId, rang, nbNiveaux.
- `Category` : id, libellé, rang.
- `Chapter` : bookId, numéro.
- `Verse` : id, bookId, chapitre, numéro, texte, texteNormalisé.
- `VerseAnnotation` : verseId, eligible, motifExclusion, motsMasquables[], notoriété, difficulté, niveauAlloué, sensibleHorsContexte.
- `Entity`, `Mention`, `Event`, `Pericope`, `SpeakerAnnotation` : palier B.
- `CorpusManifest` : version, checksum, versionAllocation.

**Jeu**
- `PatternId` : `TROU_CHOIX`, `TROU_LIBRE`, `CHAPITRE`, `EPISODE`, `ORDRE`, `QUI`, `VF`.
- `Question` : empreinte, patternId, niveauGrille, mode de réponse (choix, saisie, ordre, vrai/faux), énoncé, contexte affiché (identifiants de versets), versets supports, réponse attendue, choix ou éléments à ordonner, justification (référence), graine, versions du générateur et du corpus.
- `Series` : id (UUID), bookId, niveau, type (découverte ou révision), index, graine, questions[], état (en cours, terminée validée, terminée non validée, abandonnée).
- `ValidationResult` : statut (juste ou faux, D24), trous justes[], mots manquants[], éléments superflus[], réponse attendue.

**Journal (source de vérité de l'utilisateur)**
- `AnswerEvent` : eventId (UUID), profileId, deviceId, occurredAt, corpusVersion, generatorVersion, seriesId, type de série, bookId, niveau, empreinte, patternId, versets supports[], statut.
- `SeriesEvent` : eventId, profileId, deviceId, occurredAt, seriesId, type (`STARTED`, `COMPLETED`, `ABANDONED`), et pour `STARTED`, la graine, le livre, le niveau, le type et l'index.
- `MilestoneEvent` : palier de couverture affiché (livre, seuil).
- `EncouragementShownEvent` : identifiant du message, type d'événement.
- `BookResetEvent` : livre remis à zéro (PROG-12).

**Projections (recalculables à partir du journal)**
- `SeenVerse` : profileId, bookId, verseId, premièreFois, niveauPremièreFois (à titre informatif).
- `BookProgress` : bookId, versets éligibles vus, total éligibles, pourcentage, niveaux ouverts, niveaux épuisés, séries validées par niveau, état (non commencé, en cours, couvert).
- `RevisionItem` : verseId, boîte (1 à 5), échéance, dernier patron, dernière empreinte.

- **DOM-01** Chaque projection est une fonction pure `f(journal, corpus) → état`, testée par des tests de propriété : rejouer le même journal donne le même état, quel que soit l'ordre d'arrivée des événements.

---

## 9. Générateur de questions (GEN)

### Règles générales

- **GEN-01 Déterminisme.** À entrées identiques (versions du corpus et du générateur, patron, graine, ensemble des candidats, paramètres), la question et son empreinte sont identiques.
- **GEN-02 Graine.** La graine d'une série vaut `hash(profileId, bookId, niveau, typeSérie, indexSérie)`, et celle de chaque question est dérivée de la graine de série et de son rang.
- **GEN-03 Empreinte.** L'empreinte est un SHA-256 tronqué à 128 bits de (generatorVersion, patternId, versets supports triés, paramètres de rendu, réponse attendue).
- **GEN-04 Série de découverte.** Les candidats sont les versets du budget du niveau, moins les versets déjà vus. Le tirage est déterministe et respecte le mélange de patrons de la grille. La longueur cible est `LONGUEUR(ligne)`, ramenée au nombre de candidats. Si les candidats sont moins nombreux que `SERIE_MIN` (ou `SERIE_MIN_COURT` pour un livre à un seul niveau), aucune série n'est possible et le niveau est **épuisé**.
- **GEN-05** Un même verset ne peut pas servir de support à deux questions d'une même série.
- **GEN-06 Distracteurs.** Ils ne consomment rien : ils peuvent venir de versets vus ou de tout le livre. Ils ne sont jamais égaux à la bonne réponse, ni à l'une de ses variantes. Ils ne sont jamais homonymes de la bonne réponse sans précision : on n'oppose pas deux « Jean » sans qualificatif. Leur proximité avec la bonne réponse dépend de la grille.
- **GEN-07 Contexte.** On affiche ±k versets voisins selon la grille. Les versets `sensibleHorsContexte` sont toujours accompagnés d'au moins `CONTEXTE_MIN_SENSIBLE` versets de contexte. Le contexte n'est jamais marqué comme vu.
- **GEN-08 Redistribution.** Si un patron n'est pas disponible (palier B absent pour ce livre, ou candidats insuffisants), son poids est réparti proportionnellement entre les autres patrons de la ligne.
- **GEN-09 Série de révision.** Les candidats sont les `RevisionItem` arrivés à échéance pour le livre. Le patron doit si possible différer du dernier patron servi pour ce verset, et l'empreinte ne doit jamais être celle d'une question déjà servie. La longueur vaut `min(REVISION_LONGUEUR, nombre d'items dus)`, avec au minimum `REVISION_MIN`.
- **GEN-10 Performance.** Générer une question prend moins de 50 ms, et construire une série moins de 300 ms, sur un appareil Android d'entrée de gamme et sur le navigateur de référence. L'appareil Android de référence retenu est le POCO X5 5G, de milieu de gamme : les seuils y sont divisés par deux, soit 25 ms et 150 ms (Q6). Au-delà de 16 ms, le calcul sort du fil d'interface (CLI-04).
- **GEN-11 Tests de référence.** Pour chaque patron et chaque livre pilote, `GEN_GOLDEN_N` questions générées avec des graines fixes sont enregistrées comme résultats de référence. Toute différence fait échouer l'intégration continue, sauf si la version du générateur a été changée volontairement.

### Patrons

| Patron | Palier | Mode de réponse | Versets supports | Règle de génération |
| --- | --- | --- | --- | --- |
| `TROU_CHOIX` | A | Choix parmi `nbChoix` | 1 | Masque 1 à `nbTrous` mots masquables, en commençant par les meilleurs scores. Les distracteurs sont de même catégorie (un nom propre pour un nom propre) et viennent du même livre. |
| `TROU_LIBRE` | A | Saisie | 1 | Même masquage. La correction passe par le validateur (section 10). Jamais un mot vide seul. |
| `CHAPITRE` | A | Choix | 1 | « Dans quel chapitre se trouve ce verset ? » Les distracteurs sont des chapitres plus ou moins proches selon la grille. |
| `EPISODE` | B4 | Choix | 1 | « De quel épisode ce verset est-il tiré ? » Les distracteurs sont d'autres péricopes du livre. |
| `ORDRE` | B2 | Remise en ordre | 1 par événement (le verset clé) | 3 à 5 événements d'une même séquence, dont les versets clés n'ont pas été vus et appartiennent au budget du niveau. On affiche les libellés relus des événements. |
| `QUI` | B1, B3 | Choix | 1 | « Qui a dit… ? », « Qui est désigné ici ? ». Les distracteurs sont des entités de même type, présentes dans le livre, sans homonyme de même nom affiché. |
| `VF` | B1 | Vrai ou faux | 1 | Le verset est **toujours affiché tel quel** (D24). La question porte sur une **affirmation à son sujet**, construite à partir des annotations : qui parle, qui est désigné, dans quel épisode. Dans la moitié des cas (choix fait selon la graine), l'affirmation est vraie. Sinon, elle nomme une autre entité de même type, citée dans le livre et non homonyme (fausse). Le verset seul, avec son contexte, suffit à trancher. Interdit sur les versets `sensibleHorsContexte`. La justification affiche le verset et sa référence. |

### Grille des niveaux (calibrage prévu sur Genèse et Marc)

| Ligne | Mélange de patrons (poids) | Contexte | Choix | Trous | Distracteurs | Validateur | Longueur |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | TROU_CHOIX 50, QUI 30, CHAPITRE 20 | ±2 | 3 | 1 | Éloignés | — | 10 |
| 2 | TROU_CHOIX 60, QUI 20, CHAPITRE 20 | ±2 | 4 | 1 | Éloignés | — | 11 |
| 3 | TROU_CHOIX 30, CHAPITRE 30, EPISODE 40 | ±1 | 4 | 1 | Moyens | — | 12 |
| 4 | ORDRE 40, TROU_LIBRE 30, CHAPITRE 30 | ±1 | 4 | 1 | Moyens | Souple | 13 |
| 5 | VF 40, TROU_LIBRE 30, QUI 30 | ±1 | 4 | 1–2 | Moyens | Souple | 14 |
| 6 | TROU_LIBRE 40, QUI 30, VF 30 | 0 | 4 | 2 | Proches | Normal | 16 |
| 7 | CHAPITRE 30, EPISODE 30, VF 40 | 0 | 5 | 2 | Voisins | Normal | 17 |
| 8 | TROU_LIBRE 50, ORDRE 25, QUI 25 | 0 | 5 | 2–3 | Voisins | Normal | 18 |
| 9 | TROU_LIBRE 40, VF 30, CHAPITRE 30 | 0 | 5 | 3 | Très proches | Strict | 19 |
| 10 | Les 7 patrons à poids égaux | 0 | 5 | 3 | Très proches | Strict | 20 |

Pour un livre sans palier B, la ligne 1 devient par exemple TROU_CHOIX 71 et CHAPITRE 29, en application de GEN-08.

---

## 10. Validateur de réponses (VAL)

Le validateur ne sert qu'aux patrons à saisie libre (`TROU_LIBRE`). Les autres patrons se corrigent par simple comparaison.

- **VAL-01 Normalisation**, dans cet ordre : NFC, passage en minuscules, apostrophes typographiques remplacées par `'`, ligatures (œ → oe, æ → ae), suppression des accents, ponctuation remplacée par des espaces, espaces multiples réduits à un seul, suppression des espaces en début et en fin. La forme d'origine est conservée pour l'affichage du retour.
- **VAL-02 Découpage en mots.** Le découpage se fait sur les espaces et les apostrophes (« l'Éternel » donne `l` et `eternel`). Les mots vides sont ignorés **sauf** les négations (`ne`, `n`, `pas`, `point`, `non`, `ni`, `jamais`, `aucun`, `nul`, `rien`), qui sont toujours significatives.
- **VAL-03 Distance par mot.** On calcule la distance de Damerau-Levenshtein entre chaque mot attendu et le mot saisi qui lui correspond. Seuils selon la sévérité et la longueur du mot attendu :

  | Sévérité | ≤ 4 lettres | 5 à 8 | ≥ 9 |
  | --- | --- | --- | --- |
  | Souple | 0 | 1 | 2 |
  | Normal | 0 | 1 | 1 |
  | Strict | 0 | 0 | 1 |

- **VAL-04 Noms propres.** Leur seuil est au plus de 1. De plus, une saisie est **refusée** si elle est aussi proche ou plus proche d'un **autre** nom du lexique que du nom attendu (Abram ou Abraham, Saül ou Saul, Marie ou Marthe). Les variantes du lexique (ANN-A2) sont acceptées à distance nulle.
- **VAL-05 Trous multiples.** Chaque trou est évalué séparément. La réponse est juste si tous les trous sont justes, fausse sinon (D24). Le retour indique quels trous sont justes. L'ordre des mots dans un trou de plusieurs mots est ignoré en sévérité souple et exigé en sévérité normale ou stricte.
- **VAL-06 Garde-fous.** Une négation ajoutée ou absente par rapport à la réponse attendue entraîne un refus, quel que soit le reste. Un mot en trop qui est un nom propre différent entraîne aussi un refus.
- **VAL-07 Retour à l'utilisateur.** Il comprend le statut, la réponse attendue, les mots manquants, les mots superflus qui changent le sens, et la référence du verset.
- **VAL-08 Corpus de test.** Au moins `VAL_CORPUS_MIN` cas annotés (fautes de frappe, accents, homonymes, négations, paraphrases). Aucune acceptation à tort d'une erreur critique (mauvais personnage, négation inversée) n'est tolérée, et le taux de refus à tort doit rester sous `VAL_FAUX_REFUS_MAX`.

---

## 11. Moteur de progression (PROG)

- **PROG-01** Tout l'état de progression est une projection du journal (DOM-01). Aucune table d'état n'est modifiée directement par l'interface.
- **PROG-02 Marquage.** À chaque `AnswerEvent`, tous les versets supports de la question sont marqués vus dans le livre, quel que soit le statut de la réponse et quel que soit le niveau (D12). Un verset vu ne revient plus **en découverte**.
- **PROG-03 Pourcentage d'étude.** Il vaut `vus_éligibles / total_éligibles`, conservé en valeur exacte et affiché arrondi à l'inférieur (on n'affiche jamais 100 % avant d'y être). Il est recalculé après chaque réponse.
- **PROG-04 Paliers de couverture.** Les seuils 10, 25, 50, 75 et 100 % déclenchent un encouragement au moment où ils sont franchis, **une seule fois** par livre et par profil (`MilestoneEvent`).
- **PROG-05 Ouverture des niveaux.** Le niveau 1 est ouvert dès qu'on choisit un livre. Le niveau N+1 s'ouvre quand `NIVEAU_SERIES_VALIDEES` séries de découverte ont été validées au niveau N, **ou** quand le niveau N est épuisé.
- **PROG-06 Séries.** Il ne peut y avoir qu'une série de découverte en cours par livre et par niveau. Une série est **validée** si toutes ses questions ont reçu une réponse et si son score atteint le seuil de sa ligne de grille (`SEUIL_VALIDATION` : 60 % pour les lignes 1 à 3, 70 % pour 4 à 6, 75 % pour 7 à 10), avec juste = 1 et faux = 0 (D24). Après une série terminée, validée ou non, l'utilisateur peut en lancer une nouvelle du même niveau, avec de nouveaux versets : c'est le « rejeu ».
- **PROG-07 Niveau épuisé.** Quand le pool de découverte ne permet plus de série (GEN-04), le niveau s'affiche comme « terminé ». L'application propose alors la révision ou le niveau suivant.
- **PROG-08 Livre couvert.** À 100 %, le livre est marqué « étudié en entier ». La révision reste disponible. L'application propose un autre livre de la même catégorie, puis de la suivante.
- **PROG-09 Révision (Leitner).** Un verset dont la réponse est fausse entre en boîte 1 (s'il y est déjà, il y retourne). Les intervalles des boîtes 1 à 5 sont donnés par `LEITNER_INTERVALLES` (par défaut 1, 3, 7, 14 et 30 jours). En révision, une bonne réponse fait passer le verset à la boîte suivante, et il sort de la file après une bonne réponse en boîte 5. Une réponse fausse le renvoie en boîte 1. La révision ne modifie ni la couverture ni l'ouverture des niveaux. Une série de révision est proposée dès que `REVISION_MIN` items sont arrivés à échéance dans le livre.
- **PROG-10 Interruption.** Une série en cours est entièrement enregistrée (graine, questions générées, réponses déjà données). Après un arrêt de l'application, on la reprend exactement au même point, sur la même question. Un abandon explicite termine la série sans la valider. Les questions sans réponse ne marquent aucun verset.
- **PROG-11 Mise à jour du corpus.** Les versets vus le restent (par identifiant). Un verset devenu non éligible sort du calcul du pourcentage. Un verset nouvellement éligible entre dans le pool. La nouvelle allocation s'applique aux séries suivantes. Une série en cours se termine sur ses questions déjà générées.
- **PROG-12 Réinitialisation.** L'utilisateur peut remettre à zéro un livre, après une double confirmation. Cela ajoute un événement `BookResetEvent` au journal, et les projections ne tiennent plus compte des événements antérieurs pour ce livre. Le journal lui-même n'est jamais effacé.

### Cas limites à couvrir par des tests

Arrêt brutal pendant une question, abandon de série, livre à un seul niveau épuisé dès la première série, rejeu demandé alors que le pool est insuffisant, révision sur un livre déjà couvert, mise à jour du corpus pendant une série, import d'une sauvegarde par-dessus un profil existant (union des journaux), horloge de l'appareil modifiée (l'échéance Leitner utilise `occurredAt`, et une échéance dans le futur ne bloque rien).

---

## 12. Moteur d'encouragement (ENC)

- **ENC-01 Événements déclencheurs.** Question réussie, question ratée, série validée, série non validée, niveau ouvert, niveau terminé, palier de couverture (10, 25, 50, 75, 100 %), révision terminée, reprise après au moins `ABSENCE_JOURS` jours d'absence.
- **ENC-02 Banque.** Fichiers YAML dans le dépôt. Chaque message a un identifiant, un événement, des conditions facultatives (fourchette de score, catégorie, fourchette de niveau, palier), un texte avec des variables, un statut de relecture (relecteur et date) et un statut actif ou inactif.
- **ENC-03 Variables autorisées** (liste fermée) : `{livre.formeNominale}`, `{livre.formeGenitive}`, `{livre.nomCourt}`, `{score}`, `{total}`, `{niveau}`, `{serie}`, `{pourcentage}`, `{categorie}`, `{revisionsDues}`. Aucune autre interpolation n'est possible. Exemple : « Vous avez étudié {pourcentage} % {livre.formeGenitive}. »
- **ENC-04 Grammaires.** Un message peut être composé de fragments (ouverture, constat, invitation). Le build **énumère toutes les combinaisons** possibles et vérifie que chacune figure dans la liste relue, identifiée par son empreinte. Une combinaison non relue fait échouer le build.
- **ENC-05 Sélection.** Elle est déterministe : on filtre les messages admissibles, on écarte les `ENC_NON_REPETITION` derniers messages affichés pour ce type d'événement, puis on choisit selon un hash de l'événement. Un message générique de repli existe toujours pour chaque type.
- **ENC-06 Guide éditorial.** Ton encourageant, respectueux, vouvoiement, sans familiarité excessive. Sont interdits : les promesses doctrinales, tout jugement sur l'utilisateur, l'humour sur le texte biblique, et toute citation biblique qui ne soit pas un verset exact du corpus avec sa référence.
- **ENC-07 Volume au lancement.** Au moins `ENC_MIN_PAR_EVENEMENT` messages par événement fréquent (réponse à une question, fin de série), et au moins 5 par palier de couverture.

---

## 13. Client Flutter (CLI)

- **CLI-01 Écrans.** Accueil (reprise de la dernière série, révisions dues), catalogue des livres par catégorie (pourcentage d'étude en badge ou en barre), page d'un livre (niveaux et leur état, bouton de révision, pourcentage), question, retour après réponse, bilan de série (score, pourcentage, encouragement), série de révision, paramètres (taille du texte, sauvegarde, réinitialisation, licences, à propos), introduction en 3 écrans au premier lancement.
- **CLI-02 État et navigation.** Riverpod expose un `progressPercentage` par livre, recalculé après chaque réponse. go_router gère les routes, avec des liens profonds internes.
- **CLI-03 Données.** `corpus.sqlite` est un asset en lecture seule, copié à l'installation ou à la mise à jour quand sa version change. `user.sqlite` est gérée par Drift : journal et projections, avec migrations versionnées.
- **CLI-04 Calcul hors du fil d'interface.** Sur Android, la construction des séries et le recalcul complet des projections s'exécutent dans un Isolate. Sur le Web, où les Isolates n'existent pas, les requêtes passent par le worker de Drift et la construction est découpée en étapes (LUM-093).
- **CLI-05 Sauvegarde locale.** L'utilisateur peut exporter son journal (fichier JSON compressé, signé par une somme de contrôle) via la feuille de partage du système, ou par un téléchargement sur le Web, et l'importer. L'import fait l'union des journaux. Cette fonction compense l'absence de compte avant J5, et reste disponible ensuite.
- **CLI-06 Accessibilité.** Taille du texte jusqu'à 200 % sans troncature, libellés pour les lecteurs d'écran (TalkBack sur Android, lecteurs d'écran des navigateurs, VoiceOver sur Safari), contrastes conformes WCAG AA, cibles tactiles d'au moins 48 dp, remise en ordre utilisable sans glisser-déposer (boutons monter et descendre).
- **CLI-07 Poids.** Le binaire installé doit peser moins de `APP_TAILLE_MAX`.
- **CLI-08 Confidentialité.** Sans compte, aucune donnée personnelle ne quitte l'appareil. Seule exception : les rapports de plantage (Sentry), sans donnée personnelle (Q1). Avec un compte (J5), les événements du journal sont synchronisés avec le serveur.
- **CLI-09 Langue.** Français uniquement, mais les chaînes passent par le système de localisation (ARB) dès le départ.

---

## 14. Jalon J5 : comptes, backend et synchronisation (SRV, SYNC)

- **SRV-01 API.** API REST en Shelf, en HTTPS, versionnée sous `/v1` (détail dans LUM-143, LUM-144 et LUM-147) :
  - `POST /v1/auth/google`, `POST /v1/auth/rafraichir` et `POST /v1/auth/deconnexion` : connexion avec Google uniquement (D21, Q8), jeton d'accès de 15 minutes, jeton de rafraîchissement renouvelé à chaque usage ;
  - `POST /v1/evenements` : envoi d'un lot d'événements, idempotent par `eventId` ;
  - `GET /v1/evenements?depuis=<seq>&limite=500` : récupération paginée par numéro de séquence serveur ;
  - `GET /v1/compte/export` et `DELETE /v1/compte` ;
  - `GET /v1/sante` : vérification de disponibilité.
- **SRV-02 Schéma PostgreSQL.** Tables `users`, `devices`, `refresh_tokens`, `events` (`event_id` clé primaire, `user_id`, `server_seq` en bigserial, `type`, `payload` en jsonb, `occurred_at`, `received_at`). Le serveur **ne calcule pas** la progression : il stocke et redistribue les événements.
- **SYNC-01 Rattachement.** À la première connexion, les événements du profil local sont rattachés au compte. Si le compte a déjà des événements venant d'un autre appareil, on fait l'union des deux.
- **SYNC-02 Envoi et réception.** Envoi par lots idempotents, réception à partir du dernier curseur connu, avec reprise automatique au retour du réseau.
- **SYNC-03 Fusion.** La fusion est l'union des événements par `eventId`, puis les projections sont recalculées en rejouant les événements par (`occurredAt`, `eventId`). Il n'y a pas de conflit possible. Chaque appareil garde son propre `profileId` pour calculer les graines (LUM-145) : deux appareils ne génèrent donc pas la même série. Si un même verset est quand même vu sur deux appareils, il est marqué vu une seule fois, et les deux réponses comptent pour la révision.
- **SRV-03 Hébergement.**
  - Instance Ampere A1 dans les limites Always Free actuelles : 2 OCPU et 12 Go de RAM depuis le 15 juin 2026 (auparavant 4 OCPU et 24 Go, réduction appliquée sans annonce d'Oracle).
  - Compte converti en paiement à l'usage pour échapper à la récupération des instances inactives (aujourd'hui : moins de 20 % d'utilisation CPU au 95e percentile, de réseau et de mémoire sur 7 jours), avec une alerte budgétaire dès 1 €.
  - Région située dans l'Union européenne.
  - PostgreSQL et l'API dans des conteneurs, TLS automatique via un reverse proxy, pare-feu, accès SSH par clé uniquement, mises à jour de sécurité automatiques.
- **SRV-04 Sauvegardes.** `pg_dump` quotidien chiffré vers un stockage situé hors de l'instance, conservation sur `BACKUP_RETENTION_JOURS`, et **test de restauration mensuel** documenté dans le runbook.
- **SRV-05 Exigences de Google Play et RGPD.** Suppression du compte depuis l'application **et** depuis une page Web (exigées par Google). Export des données. Politique de confidentialité et formulaire « Sécurité des données » mis à jour. Sans application iPhone native, les règles de l'App Store ne s'appliquent pas.
- **SRV-06 Surveillance.** Vérification de disponibilité externe, alertes sur le disque et sur l'échec d'une sauvegarde.

---

## 15. Paramètres réglables

Les valeurs ci-dessous sont des valeurs de départ, à calibrer en phases 4 à 6 et en bêta. Elles sont centralisées dans un fichier de configuration du paquet domaine.

| Paramètre | Défaut | Utilisé par |
| --- | --- | --- |
| `VERSETS_MIN_PAR_NIVEAU` | 30 | ANN-ALLOC-1 |
| `GRILLE_LIVRE_UNIQUE` | 3 | ANN-ALLOC-4 |
| `ELIG_MIN_MOTS` | 4 | ANN-A1 |
| `ELIG_MAX_NOMS_PROPRES` | 0,5 | ANN-A1 |
| `DIFF_POIDS_NOTORIETE / LONGUEUR / NOMS` | 0,6 / 0,25 / 0,15 | ANN-A5 |
| `ANN_ECHANTILLON` / `ANN_ERREUR_MAX` | 50 / 5 % | ANN-A6 |
| `SERIE_MIN` / `SERIE_MAX` | 10 / 20 | GEN-04 |
| `SERIE_MIN_COURT` | 5 | GEN-04 (livre à un seul niveau) |
| `CONTEXTE_MIN_SENSIBLE` | 2 | GEN-07 |
| `GEN_GOLDEN_N` | 100 | GEN-11 |
| `SEUIL_VALIDATION` (lignes 1–3 / 4–6 / 7–10) | 60 % / 70 % / 75 % | PROG-06 |
| `NIVEAU_SERIES_VALIDEES` | 2 | PROG-05 |
| `LEITNER_INTERVALLES` | 1, 3, 7, 14, 30 jours | PROG-09 |
| `REVISION_MIN` / `REVISION_LONGUEUR` | 5 / 10 | PROG-09, GEN-09 |
| `VAL_CORPUS_MIN` / `VAL_FAUX_REFUS_MAX` | 300 / 5 % | VAL-08 |
| `ENC_NON_REPETITION` | 5 | ENC-05 |
| `ENC_MIN_PAR_EVENEMENT` | 15 | ENC-07 |
| `ABSENCE_JOURS` | 7 | ENC-01 |
| `CORPUS_TAILLE_MAX` / `APP_TAILLE_MAX` | 25 Mo / 50 Mo | CORP-09, CLI-07 |
| `BACKUP_RETENTION_JOURS` | 30 | SRV-04 |

---

## 16. Phases, lots et jalons

### Vue d'ensemble

| Phase | Intitulé | Dépend de | Peut avancer en parallèle de |
| --- | --- | --- | --- |
| P0 | Cadrage et décisions | — | — |
| P1 | Corpus | P0 | P7 |
| P2 | Annotation palier A et allocation | P1 | P3, P7 |
| P3 | Annotation palier B (Marc, puis Genèse, puis la liste Q2) | P1 | P2, P4–P8 (continue jusqu'au lancement) |
| P4 | Domaine et générateur | P2 (palier A), P3 sur Marc pour les patrons B | P5, P6 |
| P5 | Validateur | P2 (lexiques) | P4, P6 |
| P6 | Progression et journal | P4 (modèles) | P5 |
| P7 | Encouragements | P0 | P1 à P6 |
| P8 | Client Flutter (Android et Web) | P4, P5, P6, P7 | P3 |
| P9 | Tests internes et qualité | P8 | P3 |
| P10 | Bêta pré-lancement | P9 | — |
| P11 | Lancement public (J4) | P10 | — |
| P12 | Comptes et synchronisation (J5) | P11 (ou avant si D1 change) | — |
| P13 | Enrichissement du contenu (J6) | P11 | P12 |

### Jalons

- **J1, tranche verticale sur Marc.** Corpus de Marc, annotations A et B pour Marc, les 7 patrons, le validateur, la progression avec révision et des encouragements minimaux, dans une interface rudimentaire installable. C'est le premier jalon à viser : il valide toute la chaîne avant de passer à l'échelle.
- **J2, contenu complet.** Palier A sur les 66 livres, palier B sur Marc et Genèse, grille calibrée.
- **J3, bêta.** Sortie de P9, entrée en P10 : test fermé Google Play et bêta Web.
- **J4, lancement public** sur Google Play et sur le Web.
- **J5, comptes et synchronisation.**
- **J6, enrichissement du contenu** : palier B des autres livres, livre après livre.

### P0 — Cadrage et décisions

| Lot | Contenu | Critères d'acceptation |
| --- | --- | --- |
| P0-L1 | Fiche de licence de la Segond 1910 : identification de l'édition numérique exacte, source, conditions | La fiche est validée. Le fichier source et sa somme de contrôle sont archivés dans `/data/source`. |
| P0-L2 | Registre des décisions D1 à D13 (un fichier par décision) | Chaque décision est relue et acceptée ou modifiée. |
| P0-L3 | Réponses aux questions ouvertes bloquantes : Q1, Q2, Q3 et Q6 | Réponses consignées. |
| P0-L4 | Initialisation du monorepo, de l'intégration continue, de l'analyse statique et du formatage | L'intégration continue est verte sur un squelette `packages/domain` et `apps/mobile`. |
| P0-L5 | Ouverture du compte développeur Google Play personnel (Q5) | Compte actif. |

### P1 — Corpus

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P1-L1 | Import du texte source vers un modèle intermédiaire | CORP-01, CORP-02, CORP-03 | 66 livres importés, identifiants OSIS présents. |
| P1-L2 | Métadonnées des livres et catégories, formes nominale et génitive | CORP-04, CORP-05 | Les 66 livres ont leurs formes relues. |
| P1-L3 | Rapport d'intégrité et table de versification | CORP-06, CORP-07 | Rapport sans anomalie non justifiée. |
| P1-L4 | Construction de `corpus.sqlite` et du manifeste | CORP-08, CORP-09 | Build reproductible (somme de contrôle identique d'une exécution à l'autre), taille sous la limite. |

### P2 — Annotation palier A et allocation

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P2-L1 | Lexiques : mots vides, noms propres et variantes, titres divins | ANN-A2 | Lexique des noms propres relu à la main. |
| P2-L2 | Règles d'éligibilité et liste de dérogations | ANN-A1 | Tous les versets ont un statut. Les généalogies de Genèse 5, 10, 11 et 36 et de 1 Chroniques 1 à 9 sont bien exclues. |
| P2-L3 | Mots masquables | ANN-A3 | Aucun verset éligible sans au moins un mot masquable. |
| P2-L4 | Notoriété (source ouverte et corrections) et difficulté | ANN-A4, ANN-A5 | Licence de la source vérifiée (Q3). Scores présents pour tous les versets éligibles. |
| P2-L5 | Allocation des niveaux et correspondance avec la grille | ANN-ALLOC-1 à 4 | Test de référence de l'allocation. Les nombres de niveaux de Genèse, Marc, Ruth et 2 Jean sont conformes aux exemples. |
| P2-L6 | Relecture par échantillon, livre par livre | ANN-A6 | Taux d'erreur sous le seuil sur les 66 livres. |

### P3 — Annotation palier B

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P3-L1 | Format des fichiers et script de contrôle | ANN-B6 | Le script refuse un fichier invalide (tests à l'appui). |
| P3-L2 | Marc : entités, mentions, locuteurs, événements, péricopes, versets sensibles | ANN-B1 à B5 | Contrôle vert. Relecture par une seconde personne. |
| P3-L3 | Genèse : mêmes annotations | ANN-B1 à B5 | Idem. |
| P3-L4 et suivants | Un lot par livre de la liste Q2 | ANN-B1 à B5 | Idem. |

### P4 — Domaine et générateur

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P4-L1 | Modèles du domaine et sérialisation | DOM | Aller-retour JSON testé pour chaque modèle. |
| P4-L2 | Lecture du corpus depuis le paquet domaine (interface abstraite, sans dépendance à Drift) | PR-4 | Le domaine compile sans Flutter. |
| P4-L3 | Graine, empreinte et tirage déterministe | GEN-01, GEN-02, GEN-03 | Tests de propriété sur le déterminisme. |
| P4-L4 | Patrons `TROU_CHOIX`, `TROU_LIBRE` et `CHAPITRE` | GEN-06, GEN-07, table des patrons | Tests de référence sur Marc. 50 questions par patron relues sans erreur bloquante. |
| P4-L5 | Patrons `EPISODE`, `QUI`, `ORDRE` et `VF` | idem | Idem. Pour `VF` : aucune modification de verbe, de négation ou de nombre (test dédié). |
| P4-L6 | Construction des séries de découverte et de révision, grille et redistribution | GEN-04, GEN-05, GEN-08, GEN-09 | Tests sur un livre à un seul niveau, sur un livre sans palier B et sur un pool épuisé. |
| P4-L7 | Mesures de performance | GEN-10 | Seuils respectés sur les appareils de référence (Q6 : seuils divisés par deux sur le POCO X5 5G). |

### P5 — Validateur

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P5-L1 | Normalisation et découpage | VAL-01, VAL-02 | Tests unitaires. |
| P5-L2 | Distance par mot, seuils, noms propres | VAL-03, VAL-04 | Tests sur Abram/Abraham, Saül/Saul, Marie/Marthe. |
| P5-L3 | Trous multiples, garde-fous, retour à l'utilisateur | VAL-05, VAL-06, VAL-07 | Tests sur les négations. |
| P5-L4 | Corpus de test et mesure | VAL-08 | Objectifs atteints. |

### P6 — Progression et journal

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P6-L1 | Événements et journal en ajout seul | DOM, D2 | — |
| P6-L2 | Projections : versets vus, progression par livre, pourcentage, paliers | PROG-01 à 04, DOM-01 | Le résultat ne dépend pas de l'ordre d'arrivée des événements. |
| P6-L3 | Ouverture des niveaux, validation des séries, épuisement, livre couvert | PROG-05 à 08 | Tests sur chaque transition. |
| P6-L4 | Révision Leitner | PROG-09 | Simulation sur 60 jours conforme. |
| P6-L5 | Interruption, abandon, réinitialisation, mise à jour du corpus | PROG-10 à 12 | Tous les cas limites de la section 11 couverts. |

### P7 — Encouragements

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P7-L1 | Guide éditorial | ENC-06 | Validé. |
| P7-L2 | Format de la banque, variables, moteur de rendu | ENC-02, ENC-03 | Une variable inconnue fait échouer le build. |
| P7-L3 | Grammaires et énumération des combinaisons | ENC-04 | Une combinaison non relue fait échouer le build. |
| P7-L4 | Sélection sans répétition | ENC-05 | Tests. |
| P7-L5 | Rédaction et relecture de la banque | ENC-01, ENC-07 | Volumes atteints, 100 % des messages relus. |

### P8 — Client Flutter (Android et Web)

| Lot | Contenu | Exigences | Critères d'acceptation |
| --- | --- | --- | --- |
| P8-L1 | Squelette : routes, thème, localisation, Riverpod | CLI-02, CLI-09 | — |
| P8-L2 | Couche données : asset du corpus, Drift, migrations | CLI-03 | Mise à jour du corpus sans perte de données utilisateur (test). |
| P8-L3 | **Tranche verticale sur Marc (J1)** | Section 16, J1 | Une série complète, la révision et un encouragement fonctionnent sur un appareil réel. |
| P8-L4 | Écrans : catalogue, livre, question selon les 4 modes de réponse, retour, bilan, révision | CLI-01 | — |
| P8-L5 | Isolate et performances | CLI-04 | Aucune image perdue à l'affichage d'une question. |
| P8-L6 | Export et import de la sauvegarde | CLI-05 | Aller-retour entre deux appareils. |
| P8-L7 | Accessibilité | CLI-06 | Audit TalkBack (Android) et lecteur d'écran du navigateur passé. |
| P8-L8 | Introduction, paramètres, licences, à propos (mention du canon de 66 livres) | CLI-01, D10 | — |

### P9 — Tests internes et qualité

| Lot | Contenu | Critères d'acceptation |
| --- | --- | --- |
| P9-L1 | Relecture théologique et linguistique d'un échantillon de questions générées : 30 par patron pour chaque livre annoté en B, 10 par livre pour le palier A | Taux d'erreur bloquante inférieur à 2 %. Les causes sont corrigées dans les règles ou les annotations, jamais question par question. |
| P9-L2 | Matrice d'appareils et de navigateurs (Android d'entrée de gamme et récent, dont le POCO X5 5G de référence (Q6), tablette Android, Chrome, Firefox, Edge, Safari sur macOS et sur iPhone) | Parcours complet sur chaque cible. |
| P9-L3 | Poids, mémoire, temps de démarrage | Sous les seuils fixés. |
| P9-L4 | Robustesse : arrêt brutal, mode avion, changement d'heure, import de sauvegarde | Aucun bloqueur. |
| P9-L5 | Fiche Google Play, politique de confidentialité et formulaire « Sécurité des données » | Rédigés et cohérents avec CLI-08 et Q1. |
| P9-L6 | Builds signés et kit de recrutement (section 17) | Prêts. |

### P10 — Bêta pré-lancement

Le détail figure à la section 17. Lots : P10-L1 test fermé Google Play, P10-L2 bêta Web, P10-L3 recrutement, P10-L4 suivi des inscriptions, P10-L5 traitement des retours et build correctif.

### P11 — Lancement public (J4)

| Lot | Contenu |
| --- | --- |
| P11-L1 | Demande d'accès à la production Google Play (réponses au questionnaire préparées à partir du journal de bêta) |
| P11-L2 | Mise en ligne du site Web sur votre domaine |
| P11-L3 | Canal de support (adresse courriel ou formulaire) et liste de maintenance (corpus, annotations, banque) |

### P12 — Comptes et synchronisation (J5)

| Lot | Contenu | Exigences |
| --- | --- | --- |
| P12-L1 | Connexion Google : preuve de faisabilité sur Android et sur le Web | SRV-05, Q8 |
| P12-L2 | Provisionnement Oracle, durcissement, conversion en paiement à l'usage, alerte budgétaire | SRV-03 |
| P12-L3 | Schéma PostgreSQL et migrations | SRV-02 |
| P12-L4 | API Shelf, authentification et tests de contrat | SRV-01 |
| P12-L5 | Synchronisation côté client et rattachement du profil | SYNC-01 à 03 |
| P12-L6 | Suppression et export du compte, mise à jour de la politique de confidentialité | SRV-05 |
| P12-L7 | Sauvegardes, restauration, surveillance, runbook | SRV-04, SRV-06 |

### P13 — Enrichissement du contenu (J6)

P13-L1 extension du palier B aux autres livres, un livre par mise à jour, dans l'ordre fixé après la mesure de l'effort sur Marc. Le validateur sémantique (ML) et l'application iPhone native ne sont **pas prévus** (D14, D15).

---

## 17. Bêta-test pré-lancement et recrutement

Cette phase a deux buts : satisfaire les exigences de Google Play, en particulier le test fermé obligatoire, et recueillir de vrais retours, y compris sur le fond biblique. Un quota rempli par des comptes inactifs ne suffit pas, car Google examine aussi l'engagement des testeurs quand on demande l'accès à la production.

Le recrutement est entièrement gratuit et s'appuie sur 12 canaux. En parallèle, une bêta Web publique (mention « Bêta » visible) élargit les retours, notamment des utilisateurs d'iPhone ; elle ne compte pas pour le quota Google.

### Test fermé Google Play (obligatoire pour un compte personnel)

Pour un compte développeur **personnel** créé après le 13 novembre 2023, il faut au moins **12 testeurs inscrits sans interruption pendant les 14 jours** qui précèdent la demande d'accès à la production. Les comptes **organisation** n'y sont pas soumis (voir Q5).

- Viser 15 à 20 testeurs pour garder une marge.
- Mise en place :
  1. Créer la piste de test fermé avec un build validé en P9, puis attendre la validation de la piste par Google avant de diffuser le lien.
  2. Créer un Google Group dédié.
  3. Envoyer le lien d'inscription officiel. Chaque testeur rejoint le groupe, accepte le test et installe l'application depuis Google Play (pas d'APK envoyé à part).
  4. Tenir un tableau de suivi : invitation, inscription effective, installation, retours, départ éventuel. Seule l'inscription via Google Play compte pour le quota.
  5. Relancer les retardataires et remplacer les départs sans attendre.
  6. Recueillir de vrais retours : première série, révision, livre court, évangile, clarté des questions, validateur, encouragements, fidélité au texte. L'application ne mesure pas l'usage (seuls les plantages sont remontés) : l'engagement se suit donc avec les statistiques de la Play Console et un formulaire de retour.

### Bêta Web

- Le site est publié en production avec une mention « Bêta » visible et un lien vers le formulaire de retour (LUM-121).
- Il sert surtout aux utilisateurs d'iPhone et d'ordinateur, qui n'ont pas accès au test Google Play.
- Les retours du Web rejoignent le même journal que les retours Android.

### Les 12 canaux de recrutement

Chaque message dit qu'il s'agit d'un quiz biblique francophone, donne le lien d'inscription Google Play (et, à part, le lien de la bêta Web) et précise les retours attendus. On respecte les règles de chaque communauté, et on tient sa part de l'échange quand le canal fonctionne en « test contre test ».

**Reddit (5)**
1. `r/AndroidClosedTesting` : canal principal pour le quota, en échange test contre test, avec la durée de 14 jours bien indiquée.
2. `r/TestMyApp` : appel général.
3. `r/alphaandbetausers` : être transparent sur l'état pré-lancement.
4. `r/betatests` : respecter le format d'annonce.
5. `r/droidapptesters` : complément pour Android.

À éviter : `r/androiddev` et `r/iOSProgramming`, qui sont des espaces d'entraide technique et non des tableaux d'annonces.

**Applications et Discord (2)**
6. Pack gratuit de Testers Community (16 développeurs sur 16 jours, sans l'offre payante).
7. Serveurs Discord d'entraide au bêta-test, uniquement dans les salons prévus et sans messages privés non sollicités : `SnapMonk - App community`, `T/R QA & Launch Lab`, et `Androidクローズドテスト攻略組` (à réserver au quota, public non francophone).

**Facebook (2)**
8. Groupes anglophones du type « Android Closed Testing » : annonce en anglais pour sécuriser le quota.
9. Groupes chrétiens francophones (paroisses, groupes d'étude biblique) : les plus précieux pour le fond. Toujours demander l'accord des administrateurs avant de publier. Dire clairement que l'application se limite aux 66 livres de la Segond.

**Annuaires et forums (3)**
10. Betabound : annonce gratuite avec le lien Google Play et le lien Web.
11. Forum Frandroid, rubrique des créations d'applications.
12. Indie Hackers : présentation sobre, lien Google Play et lien Web bien distincts.

### Étapes et critères de sortie

1. Démarrer seulement après la sortie de P9 : bloqueurs corrigés, builds signés, mentions de licence et de confidentialité prêtes.
2. Préparer le kit : un texte par canal, les instructions pour Android et pour le Web, une liste de tâches (première série, série ratée puis révision le lendemain, un livre court, un évangile, export puis import de la sauvegarde), le formulaire de retour.
3. Configurer le test fermé Google Play et publier la bêta Web.
4. Publier sur les 12 canaux.
5. Suivre les inscriptions et garder les 14 jours continus sur Android.
6. Traiter les retours et publier un build correctif.
7. Consigner la preuve du quota et une synthèse des retours, puis passer à P11.

**Critères de sortie** : quota Google Play tenu 14 jours de suite ; retours réels collectés et traités, y compris sur le fond ; anomalies bloquantes corrigées ou reportées par écrit ; questionnaire d'accès à la production prêt.

---

## 18. Pile technique

| Couche | Choix | Jalon |
| --- | --- | --- |
| Client | Flutter, Android et Web | J1 |
| État et navigation | Riverpod, go_router | J1 |
| Stockage local | SQLite : `corpus.sqlite` en lecture seule, `user.sqlite` via Drift (natif sur Android, WebAssembly sur le Web, avec OPFS ou IndexedDB) ; SharedPreferences pour les préférences légères | J1 |
| Domaine | Paquet Dart pur (modèles, générateur, validateur, progression, encouragements) | J1 |
| Outils de corpus | CLI Dart (`corpus_tools`) | J1 |
| Hébergement Web | Cloudflare Pages, sur votre nom de domaine | J1 (aperçus), J4 (production) |
| Rapports de plantage | Sentry, offre gratuite, Android et Web | J2 |
| Backend | Dart, Shelf, API REST, derrière Caddy | J5 |
| Base serveur | PostgreSQL sur une instance Oracle Cloud A1 | J5 |

FTS5 est retiré : ni le générateur ni l'interface n'ont besoin de recherche plein texte. Aucun modèle d'IA ni de ML n'est embarqué (D15).

---

## 19. Coûts

Cette section ne compte que les frais de plateformes, pas le temps de développement.

| Poste | Montant | Jalon | Commentaire |
| --- | --- | --- | --- |
| Google Play Console | 25 $ une fois | J3 | Compte personnel (D17). Le test fermé est une exigence de procédure, pas un coût. |
| Nom de domaine | Environ 10 à 15 € par an | J3 | Seul coût récurrent (Q9). |
| Cloudflare Pages | 0 € | J1 | Offre gratuite. |
| Sentry | 0 € | J2 | Offre gratuite Developer (1 utilisateur, 5 000 erreurs par mois). |
| Oracle Cloud Always Free (converti en paiement à l'usage) | 0 € par mois visé | J5 | Carte bancaire exigée. Il faut rester dans les limites A1 (2 OCPU, 12 Go), sinon des frais s'appliquent : une alerte budgétaire est obligatoire. |
| Recrutement des testeurs | 0 € | J3 | Le coût est du temps. |
| Sources de métadonnées | 0 € | J1 | OpenBible.info, licence CC-BY (Q3). |
| Apple Developer Program | — | — | Non prévu : pas d'application iPhone native (D14). |

---

## 20. Risques

| ID | Risque | Effet | Parade |
| --- | --- | --- | --- |
| R1 | Volume d'annotation du palier B sous-estimé | Retard, ou patrons B limités à peu de livres | D6 : le lancement tient avec le palier A seul. Mesurer le temps passé sur Marc avant de fixer la liste Q2. |
| R2 | Questions générées fausses ou ambiguës | Perte de confiance, retours négatifs des testeurs chrétiens | Garde-fous du générateur, relecture par échantillon (P9-L1), correction à la source des règles. |
| R3 | Statut juridique de l'édition numérique de la Segond | Retrait de l'application | P0-L1 avant tout développement. |
| R4 | Oracle change encore ses conditions (comme le 15 juin 2026) | Panne de la synchronisation (J5) | Le serveur ne stocke que des événements, faciles à migrer. Sauvegardes hors instance. Restauration testée. Le jeu lui-même n'en dépend pas. |
| R5 | Quota Google Play non tenu ou demande refusée | Lancement Android retardé | Marge de 15 à 20 testeurs, suivi de l'engagement, ou compte organisation (Q5). |
| R6 | Livres courts peu intéressants (un seul niveau) | Frustration | C'est assumé et expliqué dans l'interface. La révision reste disponible. |
| R7 | Remarques sur le canon (absence des deutérocanoniques) | Avis négatifs | Mention claire dans la fiche et dans l'écran « À propos » (D10). |

---

## 21. Questions ouvertes

| ID | Question | Statut | Bloque |
| --- | --- | --- | --- |
| Q1 | Rapports de plantage (outil, consentement) ou rien du tout ? | ✅ Décidé : oui, avec Sentry, sans donnée personnelle (LUM-107) | CLI-08, P9-L5 |
| Q2 | Liste des livres annotés en palier B au lancement | ✅ Décidé : Marc et Genèse au lancement, plus les livres relus deux fois à ce moment-là ; les autres en J6, dans l'ordre fixé après la mesure de l'effort sur Marc (LUM-037) | P3-L4 et suivants |
| Q3 | Source de notoriété (références croisées ouvertes) et sa licence | ✅ Décidé : OpenBible.info (CC-BY), licence à relire dans LUM-025 | P2-L4 |
| Q4 | Nom de l'application et identité visuelle | ✅ Nom décidé : **Lumière** ; identité visuelle dans LUM-106 | P8-L8, P9-L5 |
| Q5 | Compte développeur Google personnel ou organisation ? | ✅ Décidé : personnel, d'où le test fermé obligatoire (D17) | P10 |
| Q6 | Appareils de référence pour les mesures de performance | ✅ Décidé : le POCO X5 5G de Djo145 (milieu de gamme, donc seuils divisés par deux) et Chrome sur un ordinateur portable ordinaire | GEN-10, P9 |
| Q7 | Valeurs définitives de `SEUIL_VALIDATION` et `NIVEAU_SERIES_VALIDEES` | ✅ Valeurs de départ décidées : 60 / 70 / 75 % et 2 séries ; à revoir après J1 et après la bêta | — |
| Q8 | Méthodes de connexion (J5) | ✅ Décidé : Google uniquement (D21) | P12 |
| Q9 | Nom de domaine | ✅ Décidé : le site sur votre propre domaine dès le lancement, l'API sur `api.<domaine>` à J5. Le nom exact est à choisir dans LUM-108 | P11, P12 |

---

*Ce document ne fixe ni dates de livraison ni estimation de charge. Le planning sera établi à partir des tickets, après la clôture de P0.*
