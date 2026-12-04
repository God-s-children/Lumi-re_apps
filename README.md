# Lumière

**Lumière** est une application gratuite, en français, qui fait parcourir **toute la Bible** (les 66 livres, de la Genèse à l'Apocalypse) sous forme de quiz, livre par livre et niveau par niveau. Elle fonctionne sur **Android** et dans un **navigateur Web**, y compris sur iPhone.

- **Fiable** : aucune question n'est inventée par une IA. Chacune est fabriquée par des règles, à partir du texte exact de la Bible Louis Segond 1910 (domaine public).
- **Pour étudier** : l'utilisateur voit quelle part de chaque livre il a étudiée, et les versets ratés reviennent en révision (1, 3, 7, 14 puis 30 jours plus tard).
- **Gratuite et sobre** : pas de publicité, pas d'abonnement, pas de compte obligatoire.

> 🚧 Le projet est en cours de développement. Le plan complet est dans les tickets du dépôt et dans le projet [Lumiere](https://github.com/orgs/God-s-children/projects/1).

---

## Par où commencer

1. Lire le ticket **[LUM-000](../../issues/1)** : le but, l'organisation et la façon de réaliser un ticket.
2. Lire les sections 0 à 7 de **[docs/Lumiere-Tickets.md](docs/Lumiere-Tickets.md)** : architecture, données, règles du jeu, déploiement, tests.
3. Lire la dernière entrée de **[docs/PASSATION.md](docs/PASSATION.md)** : ce qui vient d'être fait et ce qui t'attend.
4. Ouvrir sa vue du projet filtrée sur « Assignee = moi », puis prendre le premier ticket « Ready ».

| Document | Contenu |
| --- | --- |
| [docs/Lumiere-Tickets.md](docs/Lumiere-Tickets.md) | L'architecture technique, la structure de la Bible, les règles par niveau, le déploiement et les 110 tickets détaillés. **Il fait foi.** |
| [docs/Feuille-de-route-v2.md](docs/Feuille-de-route-v2.md) | Les exigences (`CORP-…`, `GEN-…`, `VAL-…`, `PROG-…`…), les décisions D1 à D22 et les paramètres. |
| [docs/PASSATION.md](docs/PASSATION.md) | **Où en est le projet et qui reprend quoi.** À lire en premier à chaque reprise, à mettre à jour à la fin de chaque session. |
| [docs/decisions/](docs/decisions/) | Une fiche par décision prise (LUM-002) et par question tranchée (LUM-003). |
| `docs/runbooks/` | Les procédures : installation d'un poste, publication, maintenance, serveur. |

---

## Jalons

| Jalon | Résultat |
| --- | --- |
| **J1 – Tranche verticale Marc** | On joue à l'Évangile selon Marc de bout en bout, sur Android et dans un navigateur, avec les 7 types de questions et la révision. |
| **J2 – Contenu complet** | Les 66 livres sont jouables, tous les écrans existent, le contenu est relu. |
| **J3 – Bêta** | Test fermé Google Play (12 testeurs pendant 14 jours) et bêta Web. |
| **J4 – Lancement public** | Lumière est sur Google Play et sur le Web. |
| **J5 – Comptes et synchronisation** | Connexion Google facultative, progression partagée entre appareils. |
| **J6 – Enrichissement** | Chaque mise à jour ajoute les questions enrichies d'un nouveau livre. |

---

## Architecture

```
Lumi-re_apps/
├─ data/                 texte source (Segond 1910, USFM), lexiques, annotations, règles, encouragements
├─ packages/
│  ├─ domain/            Dart pur : modèles, générateur, validateur, progression, encouragements
│  └─ corpus_tools/      CLI Dart : construit corpus.sqlite à partir des données
├─ apps/
│  ├─ mobile/            application Flutter (Android et Web)
│  └─ server/            API Dart (Shelf) et PostgreSQL, à partir de J5
└─ docs/                 tickets, feuille de route, décisions, procédures
```

| Partie | Technologie |
| --- | --- |
| Application | Flutter (Android et Web), Riverpod, go_router, Drift (SQLite natif sur Android, WebAssembly sur le Web) |
| Cœur du jeu | Paquet Dart pur `domain`, testé sans interface, identique sur Android et sur le Web |
| Données | `corpus.sqlite` en lecture seule (texte et annotations), `user.sqlite` pour le journal de progression |
| Hébergement Web | Cloudflare Pages, sur notre nom de domaine |
| Rapports de plantage | Sentry, sans donnée personnelle |
| Serveur (J5) | Dart (Shelf), PostgreSQL, Caddy, Docker, sur Oracle Cloud |

Le cœur du jeu repose sur **cinq algorithmes écrits par l'équipe**, sans IA ni apprentissage automatique : le générateur de questions, le validateur de réponses, le moteur de progression, le moteur d'encouragement et le pré-annotateur. Le détail est en section 2.4 de [docs/Lumiere-Tickets.md](docs/Lumiere-Tickets.md).

---

## Installer son poste

Le détail est dans [docs/runbooks/installation_poste.md](docs/runbooks/installation_poste.md) (ticket LUM-007). En résumé :

- Git, [FVM](https://fvm.app/) (la version de Flutter est figée dans `.fvmrc`), Android Studio avec un émulateur, Google Chrome ;
- puis, à la racine du dépôt :

```bash
fvm install
fvm flutter pub get
fvm dart test packages/domain           # tests du cœur du jeu
fvm flutter run -d chrome               # lancer la version Web (depuis apps/mobile)
```

---

## Travailler sur un ticket

1. Prendre un ticket « Ready » (ses dépendances sont terminées), en commençant par les P0.
2. Créer une branche `lum-<numéro>-<mot-clé>`, par exemple `lum-043-trou-choix`.
3. Écrire d'abord les tests listés dans le ticket, puis le code.
4. Ouvrir une pull request avec `Closes #<numéro>`. L'intégration continue doit être verte, et l'autre développeur relit.

Un ticket est **terminé** quand tous ses critères d'acceptation sont cochés, que ses tests passent en local et dans l'intégration continue, et que les tests des tickets précédents passent toujours.

Les secrets (clé de signature Android, jetons Cloudflare, DSN Sentry, clés du serveur) ne sont **jamais** dans le dépôt : ils sont dans les secrets GitHub et dans un coffre de mots de passe partagé.

---

## Équipe

| Rôle | Personne | Domaine |
| --- | --- | --- |
| Dev A | [@Elie224](https://github.com/Elie224) | Corpus, annotation, générateur, puis serveur |
| Dev B | [@Djo145](https://github.com/Djo145) | Application Android et Web, progression, encouragements, validateur, déploiement, puis synchronisation |

---

## Licences

- Texte biblique : **Louis Segond 1910**, domaine public, depuis [eBible.org](https://ebible.org/details.php?id=fraLSG).
- Références croisées : [OpenBible.info](https://www.openbible.info/labs/cross-references/), licence CC-BY.
- La licence du code reste à choisir.
