# Lumière : application Flutter (Android et Web)

Squelette posé par LUM-090. Les écrans sont provisoires : chacun sera construit dans son propre ticket.

## Organisation du code

| Dossier | Contenu |
| --- | --- |
| `lib/app/` | L'application (`LumiereApp`) et les thèmes clair et sombre |
| `lib/providers/` | Fournisseurs Riverpod : routeur, erreur globale |
| `lib/ui/screens/` | Un fichier par écran |
| `lib/ui/widgets/` | Widgets partagés |
| `lib/data/` | Couche données avec Drift (LUM-091, LUM-092) |
| `lib/l10n/` | Textes de l'interface (`app_fr.arb`) et code généré (`gen/`) |

## Routes

`/`, `/livres`, `/livre/:id`, `/livre/:id/niveau/:n/serie`, `/livre/:id/revision`, `/parametres`, `/a-propos`, `/intro`. Toute autre adresse affiche « Page introuvable ».

## Code généré (à committer)

- **Textes** : après une modification de `lib/l10n/app_fr.arb`, lancer `fvm flutter gen-l10n`.
- **Fournisseurs Riverpod** (`@riverpod`, fichiers `*.g.dart`) : `fvm dart run build_runner build`. Sous Git Bash, ajouter `< /dev/null`, sinon la commande peut rester bloquée sans rien afficher.

## Commandes

```sh
fvm flutter run -d chrome        # Web
fvm flutter run                  # Android (émulateur ou téléphone)
fvm flutter test                 # tests
fvm flutter test --platform chrome
```

## Données (LUM-091, LUM-092)

Deux bases séparées : le **corpus**, en lecture seule, et la base de **l'utilisateur** (journal, séries). Une mise à jour du corpus ne touche jamais aux données de l'utilisateur. `openDataLayer()` (`lib/data/open_data_layer.dart`) choisit l'implémentation de la plateforme.

- **Android** : le corpus est copié des assets dans le dossier de l'application (`corpus-<version>.sqlite`), seulement quand sa version change ; `user.sqlite` est sur Drift, en arrière-plan.
- **Web** : SQLite compilé en WebAssembly, avec Drift. Le corpus devient une base `corpus-<version>` du navigateur, téléchargée **une seule fois** (écran de chargement avec barre de progression) ; les anciennes versions sont supprimées. La base de l'utilisateur s'appelle `lumiere-utilisateur`.

### Fichiers du Web (`web/`)

| Fichier | Origine | Mise à jour |
| --- | --- | --- |
| `sqlite3.wasm` | Publication `sqlite3-3.9.3` de [sqlite3.dart](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.9.3), **même version que le paquet `sqlite3`** ; SHA-256 `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9` | `gh release download sqlite3-<version> -R simolus3/sqlite3.dart -p sqlite3.wasm -D web --clobber` après une mise à jour du paquet `sqlite3` |
| `drift_worker.js` | Compilé à partir de `tool/drift_worker.dart` | `dart compile js -O4 tool/drift_worker.dart -o web/drift_worker.js` après une mise à jour de `drift` |

### Stockage dans le navigateur

Drift choisit le meilleur stockage disponible :
- **OPFS** (`opfsLocks` ou `opfsShared`) si la page est servie avec les en-têtes `Cross-Origin-Opener-Policy: same-origin` et `Cross-Origin-Embedder-Policy: require-corp` (à configurer sur Cloudflare Pages, LUM-103) ;
- sinon **IndexedDB** (`sharedIndexedDb`).

L'application demande un **stockage persistant** (`navigator.storage.persist()`). S'il est refusé, un bandeau, affiché une seule fois, conseille d'exporter une sauvegarde (LUM-100).

**Diagnostic** : en mode debug sur le Web, ou dans une version compilée avec `--dart-define=LUMIERE_DIAGNOSTIC=true`, l'écran des paramètres affiche le stockage choisi, le stockage persistant, la version du corpus avec un verset lu dans la base, et la taille du journal. Avec `?diagnostic=ajouter` dans l'adresse, un événement de test est ajouté au journal à l'ouverture.

### Vérifications (9 décembre 2026, Chrome 158)

Version compilée avec le diagnostic, servie localement, Chrome sans fenêtre piloté par son protocole de débogage, même profil d'un lancement à l'autre :

| Configuration | Stockage choisi | Corpus | Journal après deux lancements du navigateur |
| --- | --- | --- | --- |
| Avec COOP et COEP | `opfsLocks` | Marc 4:39, texte exact | 1 → 2 événements |
| Sans ces en-têtes | `sharedIndexedDb` | Marc 4:39, texte exact | 1 → 2 événements |

- Stockage persistant : refusé par Chrome sans fenêtre, et le bandeau s'affiche bien sur l'accueil.
- **Hors ligne** : après une première visite, l'application **ne démarre pas** sans réseau. Flutter n'installe plus de service worker qui mette les fichiers en cache, et le navigateur ne peut pas ouvrir la page. Les données, elles, restent dans le navigateur. Pour un démarrage hors ligne, il faudra un service worker dédié (à décider avec le déploiement, LUM-103).
- **Firefox et Safari** (macOS et iPhone) : à tester à la main (critère du ticket).
- Test d'intégration : `integration_test/web_persistance_test.dart`, à lancer avec `flutter drive -d chrome` et chromedriver.
