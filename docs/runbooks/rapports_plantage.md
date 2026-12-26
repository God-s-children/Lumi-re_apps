# Rapports de plantage (LUM-107)

L'application envoie à Sentry les erreurs que personne n'a rattrapées. Sans adresse d'envoi (`SENTRY_DSN`), elle n'envoie rien et ne montre pas l'interrupteur.

## Mise en place (une seule fois)

1. Créer un compte sur sentry.io, offre gratuite « Developer », avec une adresse que les deux développeurs lisent. Choisir la région de données **Union européenne** : ce choix ne se change plus ensuite.
2. Créer un projet « lumiere-flutter ».
3. Dans les réglages de sécurité et de confidentialité du projet, activer **Prevent Storing of IP Addresses**. L'application n'envoie pas l'adresse IP, mais Sentry la voit à la connexion, comme tout serveur : ce réglage l'empêche de la garder.
4. Vérifier que la politique de confidentialité publiée (LUM-114) dit ce qui part, où, et comment l'éteindre : l'envoi est activé par défaut. **Ne pas passer à l'étape suivante avant.**
5. Copier l'adresse du projet (« DSN ») dans les secrets du dépôt GitHub, sous le nom `SENTRY_DSN`. Elle ne s'écrit jamais dans le code.
6. Créer une règle d'alerte : un courriel pour toute nouvelle erreur des environnements `beta` et `prod`.

## Environnements

| Version | `SENTRY_ENVIRONMENT` |
| --- | --- |
| Poste de développement, aperçu d'une pull request | `dev` |
| `main` | `beta` |
| Tag `v*` | `prod` |

## Essayer

```
flutter run --dart-define=SENTRY_DSN=<adresse du projet>
```

Paramètres, tout en bas : « Provoquer une erreur ». Le rapport doit arriver dans Sentry, avec le type `StateError` et sa trace. Vérifier qu'il ne contient ni message, ni adresse IP, ni adresse de page. Éteindre « Envoyer les rapports de plantage », recommencer : rien n'arrive.

Au-delà de dix rapports par ouverture, l'application n'envoie plus rien : la relancer.

## Ce que contient un rapport

`apps/mobile/lib/crash/filtre_rapports.dart` est la liste complète. Tout champ absent de ce fichier ne part pas. Pour en ajouter un, l'ajouter là, compléter `test/crash/sentry_filter_test.dart` et relire la politique de confidentialité.

Le serveur a son propre filtre, `apps/server/lib/rapports.dart`, contrôlé par `test/rapports_test.dart`.

## Relire une pile du site

Le site publié n'a pas de noms de fonctions : la pile donne des positions dans `main.dart.wasm`. Deux façons de la relire :

- reconstruire le même commit avec `flutter build web --release --wasm --source-maps`, puis chercher la position dans `main.dart.wasm.map` ; envoyer ce fichier à Sentry depuis le déploiement reste à faire (LUM-107, point 5), une fois le compte créé ;
- pour un essai, ajouter `--no-strip-wasm` : les noms sont alors dans la pile. Ce n'est pas l'option publiée, car elle ajoute 0,5 Mo au premier téléchargement (mesuré le 22 décembre 2026).
