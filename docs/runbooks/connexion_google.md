# Créer le projet Google Cloud (LUM-140)

Environ vingt minutes, une seule fois. Rien n'est à payer : la connexion Google est gratuite et ne demande pas de carte bancaire. Si une page en demande une, ne pas continuer.

Les noms des menus peuvent changer un peu.

## 1. Le projet

1. Ouvrir https://console.cloud.google.com avec un compte Google que les deux développeurs pourront garder.
2. En haut, « Sélectionner un projet », puis « Nouveau projet ». Nom : `Lumière`.
3. Menu « IAM », « Accorder l'accès » : ajouter l'autre développeur comme propriétaire. Sinon, le projet dépend d'une seule personne.

## 2. L'écran de consentement

Menu « Google Auth Platform » (ou « Écran de consentement OAuth »).

1. Nom de l'application : `Lumière`. Adresse d'assistance : la tienne pour l'instant. Elle est montrée aux personnes qui se connectent.
2. Audience : **Externe**.
3. Laisser le mode **Test**. Il suffit pour développer, sans domaine ni politique de confidentialité.
4. « Utilisateurs de test » : ajouter les adresses Google des deux développeurs. Elles seules pourront se connecter.
5. Accès aux données : seulement `openid`, `email` et `profile`.

## 3. Le client Web

« Clients », « Créer un client », type **Application Web**, nom `Lumière Web`.

- Origines JavaScript autorisées : `http://localhost:7357`.
- URI de redirection autorisés : `http://localhost:7357/connexion/retour`.

L'adresse du site s'ajoutera plus tard, de la même façon.

Copier l'**identifiant client** (il finit par `.apps.googleusercontent.com`). C'est lui dont l'application et le serveur ont besoin, y compris pour Android. Il n'est pas secret. Le « code secret du client » ne sert pas : ne l'envoyer à personne et ne pas l'écrire dans le dépôt.

## 4. Le client Android

« Créer un client », type **Android**, nom `Lumière Android (développement)`.

- Nom du package : `org.godschildren.lumiere`. LUM-106 peut encore le changer : il faudrait alors refaire ce client.
- Empreinte SHA-1 : dans `apps/mobile/android`, lancer `./gradlew signingReport` et copier la ligne `SHA1` de la variante `debug`. Chaque poste a la sienne : créer un client par développeur.

Les clés d'envoi et de Play App Signing auront chacune leur client, une fois créées (LUM-105).

## 5. Ensuite

Donner l'identifiant du client **Web** à la personne qui écrit la suite. Le serveur le lit dans `GOOGLE_WEB_CLIENT_ID`.

Avant l'ouverture au public (LUM-147) : domaine vérifié, politique de confidentialité, puis passage du mode Test à « En production ».
