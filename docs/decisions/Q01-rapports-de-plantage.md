# Q1 · Rapports de plantage

- **Statut** : Décidé (4 décembre 2026)
- **Tickets concernés** : LUM-107, LUM-102, LUM-114
- **Source** : feuille de route, section 21 ; ticket LUM-003

## Décision
Oui, avec **Sentry** (offre gratuite Developer), sur Android et sur le Web, sans donnée personnelle (`sendDefaultPii = false`, aucun texte saisi, aucun identifiant de profil). Un interrupteur dans les paramètres permet de les désactiver ; il est activé par défaut. Le bouton « Signaler un problème » est conservé en plus.

## Options écartées
Rien du tout : on ne verrait pas les plantages que les utilisateurs ne signalent pas. Firebase Crashlytics : ne couvre pas le Web.
