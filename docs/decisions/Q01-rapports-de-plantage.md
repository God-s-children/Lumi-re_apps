# Q1 · Rapports de plantage

- **Statut** : Décidé (4 décembre 2026)
- **Tickets concernés** : LUM-107, LUM-102, LUM-114
- **Source** : feuille de route, section 21 ; ticket LUM-003

## Décision
Oui, avec **Sentry** (offre gratuite Developer), sur Android et sur le Web, sans donnée personnelle (`sendDefaultPii = false`, aucun texte saisi, aucun identifiant de profil). Un interrupteur dans les paramètres permet de les désactiver ; il est activé par défaut. Le bouton « Signaler un problème » est conservé en plus.

## Précision de mise en œuvre (LUM-107, 22 décembre 2026)
Le ticket nommait le paquet `sentry_flutter`. L'application utilise `sentry`, le paquet Dart que le serveur utilise déjà :
- sur le Web, `sentry_flutter` charge un script depuis un serveur de Sentry ; notre site ne charge que ses propres fichiers (LUM-103) ;
- sur Android, il ajoute un second outil, natif, dont les rapports ne passent pas par notre filtre et qui alourdit l'installation.

Ce qu'on perd : les plantages du système lui-même (hors du code Dart), les blocages « l'application ne répond pas » et le modèle du téléphone. La Play Console donne les trois. Un rapport qui ne part pas faute de réseau est perdu.

Le **message** des erreurs n'est jamais envoyé, seulement leur type et leur trace : une erreur de base de données recopie les valeurs de sa requête, donc les réponses.

## Options écartées
Rien du tout : on ne verrait pas les plantages que les utilisateurs ne signalent pas. Firebase Crashlytics : ne couvre pas le Web.
