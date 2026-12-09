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
