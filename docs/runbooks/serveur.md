# Serveur

L'instance Oracle Cloud n'est pas créée. La région, la carte bancaire et l'alerte budgétaire ne s'inventent pas. Ce document est la procédure à suivre le jour où le compte existe.

## Accès

- SSH par clé uniquement, utilisateur `lumiere`, jamais `root`, jamais par mot de passe.
- Le port 22 n'est ouvert que depuis les adresses des deux développeurs. 80 et 443 (TCP) et 3478 (UDP, pour la voix) sont ouverts pour tous, y compris dans `iptables` de l'image Ubuntu.
- Fuseau UTC. `unattended-upgrades` et `fail2ban` sont installés.
- Docker et l'extension compose. Les fichiers sont dans `/opt/lumiere/`, le fichier `.env` est en droits `600`.

## Recréer l'instance

1. Région UE, choisie une fois pour toutes. Ampere A1 dans les limites gratuites, IP publique réservée.
2. Alerte budgétaire à 1 €, courriel aux deux développeurs.
3. Enregistrement DNS `A` de `api.<domaine>` vers cette IP.
4. Copier `docker-compose.prod.yml` et `Caddyfile`. Renseigner `.env` (`API_DOMAIN`, `POSTGRES_USER`, `DATABASE_URL`, `GOOGLE_WEB_CLIENT_ID`, `JWT_SECRET`, `SECRET_COMPTES`, `ALLOWED_ORIGIN`, `SENTRY_DSN`, `POSTGRES_PASSWORD`). **Ranger `SECRET_COMPTES` dans le coffre des deux développeurs** : sans lui, les comptes recréés après une panne changent d'identifiant. Créer le dossier où l'API note les comptes supprimés : `sudo install -d -o 65534 -g lumiere -m 2770 /opt/lumiere/suppressions`. `API_TAG` y est écrit par le déploiement ; pour un premier démarrage à la main, l'ajouter. `.env` doit finir par un retour à la ligne.
5. L'image de l'API est privée. Avec l'utilisateur `lumiere` : `docker login ghcr.io -u <compte GitHub>`, avec un jeton GitHub qui n'a que le droit `read:packages`. Noter sa date de fin : passé ce jour, plus aucun déploiement ne passe.
6. `docker compose -f docker-compose.prod.yml up -d`, puis `curl -f https://api.<domaine>/v1/sante`.
7. PostgreSQL ne publie aucun port. `nmap -p 5432` doit le montrer fermé.

## La voix hors d'un même Wi-Fi (LUM-172)

Le service `stun` dit à un téléphone son adresse publique. La voix ne passe pas par lui. Il ne relaie rien : entre deux réseaux très fermés (certaines entreprises, certains réseaux mobiles), la voix ne passera pas, et l'écran le dira. L'écrit reste.

1. L'enregistrement DNS de `api.<domaine>` doit être en « DNS seulement » chez Cloudflare : son proxy ne laisse pas passer l'UDP.
2. Depuis un poste, vérifier : `docker run --rm --entrypoint turnutils_stunclient coturn/coturn:4.7.0 <IP du serveur>`. La réponse `UDP reflexive addr` doit donner l'adresse publique du poste.
3. Site : variable GitHub `STUN` = `stun:api.<domaine>:3478` (Settings, Secrets and variables, Actions, Variables). Android : `--dart-define=STUN=stun:api.<domaine>:3478` à la construction.

## Déployer

Pousser un tag `server-v<version>`. Le workflow `API` lance les tests, construit l'image sur une machine ARM64, essaie toute la pile de production, publie l'image, puis lance `deployer.sh` sur le serveur. Il y copie aussi `docker-compose.prod.yml` et `Caddyfile` : ne pas les modifier sur place.

Secrets GitHub à créer une fois :

| Secret | Valeur |
| --- | --- |
| `SERVEUR_SSH_KEY` | clé privée réservée au déploiement ; sa clé publique va dans `authorized_keys` de `lumiere` |
| `SERVEUR_SSH_HOST` | adresse du serveur |
| `SERVEUR_SSH_EMPREINTE` | résultat de `ssh-keyscan -t ed25519 <adresse>`, à comparer avec `/etc/ssh/ssh_host_ed25519_key.pub` sur le serveur |
| `LUMIERE_DOMAINE` | le domaine, sans `api.` |

**Décidé le 28 décembre 2026** : le port 22 reste fermé, sauf pour les adresses des deux développeurs (LUM-141). GitHub se connecte depuis des adresses qui changent : la dernière étape du workflow, « déployer », sera donc refusée et s'affichera en échec. L'image, elle, est bien publiée. Copier `docker-compose.prod.yml`, `Caddyfile` et `exploitation/deployer.sh` dans `/opt/lumiere/` (la première fois, puis quand ils changent), puis lancer à la main `/opt/lumiere/deployer.sh server-v<version>`. À revoir si les mises en service deviennent fréquentes.

## Retour arrière

`/v1/sante` donne la version en service. Sur le serveur : `/opt/lumiere/deployer.sh server-v<précédent>`. C'est aussi ce que fait le script tout seul quand une nouvelle version ne répond pas. Les migrations de la base ne sont pas défaites : une version ne doit donc jamais retirer une colonne que la précédente lit encore.

## Sauvegarde

`apps/server/exploitation/sauvegarder.sh` fait tout : `pg_dump`, chiffrement avec `age`, copie hors de l'instance avec `rclone`, contrôle de la copie, puis suppression de ce qui a plus de 30 jours. Le serveur n'a que la clé publique : il ne peut pas relire ses sauvegardes.

### Mise en place (une seule fois)

1. **Sur un poste, pas sur le serveur** : `age-keygen -o lumiere-sauvegarde.txt`. Ranger ce fichier dans le coffre de mots de passe des **deux** développeurs. Sans lui, aucune sauvegarde ne se relit. Noter la clé publique (`age1…`).
2. Stockage : un espace **privé** hors de l'instance, qui **garde les versions effacées** ou bloque l'effacement pendant 30 jours. Le script efface les copies trop vieilles : quelqu'un qui pirate le serveur pourrait donc aussi les effacer toutes. Le compte utilisé par `rclone` ne doit pas pouvoir retirer cette protection. Vérifier ce qui est gratuit le jour même.
3. Sur le serveur : `sudo apt install age rclone`, puis `rclone config` pour cet espace, avec l'utilisateur `lumiere`. Il doit pouvoir lancer `docker`.
4. `sudo install -d -o lumiere -m 700 /var/backups/lumiere`, et copier `sauvegarder.sh` et `resupprimer.sh` dans `/opt/lumiere/`.
5. Créer un contrôle gratuit chez un service qui prévient **quand un signal manque** (healthchecks.io, par exemple) : un signal par jour, courriel aux deux développeurs.
6. Écrire `/opt/lumiere/sauvegarde.env`, en droits `600` :

   ```
   CLE_PUBLIQUE=age1…
   DISTANT=<nom rclone>:<espace>
   SIGNAL=https://hc-ping.com/<identifiant>
   ```

7. `crontab -e`, avec l'utilisateur `lumiere` (heure UTC) :

   ```
   17 3 * * * bash -c 'set -a; . /opt/lumiere/sauvegarde.env; exec /opt/lumiere/sauvegarder.sh' >> /var/backups/lumiere/journal.txt 2>&1
   ```

   Et la liste des comptes supprimés, copiée plus souvent (LUM-167) :

   ```
   */5 * * * * bash -c 'set -a; . /opt/lumiere/sauvegarde.env; exec rclone copy /opt/lumiere/suppressions "$DISTANT/suppressions"'
   ```

8. La lancer une fois à la main, vérifier que les deux fichiers sont arrivés, puis arrêter la tâche un jour pour voir le courriel d'alerte arriver.

Le même signal prévient si la sauvegarde échoue ou si le disque dépasse 80 %.

### Restauration, chaque mois et avant J5

Sur un poste avec Docker et `age` (Linux, macOS ou WSL), télécharger le `.dump.age` de la veille et son `.compte`, puis :

```
apps/server/exploitation/verifier_restauration.sh lumiere-<date>.dump.age lumiere-sauvegarde.txt
```

Le script restaure dans un PostgreSQL jetable, sans réseau, et compare le nombre de comptes et d'événements. Écrire le résultat dans [restaurations.md](restaurations.md), puis effacer l'archive du poste.

### Après une panne

1. Recréer l'instance (plus haut), sans démarrer l'API : `docker compose -f docker-compose.prod.yml up -d postgres`. Toujours restaurer dans une **base neuve** : c'est ce qui fait changer l'identifiant que les appareils surveillent (LUM-165). Sur un serveur gardé, arrêter l'API, puis `DROP DATABASE lumiere` et `CREATE DATABASE lumiere`.
2. Déchiffrer **depuis un poste**, sans copier la clé sur le serveur :
   `age -d -i lumiere-sauvegarde.txt lumiere-<date>.dump.age | ssh lumiere@<serveur> 'docker exec -i $(docker ps -q --filter label=com.docker.compose.service=postgres) sh -c "pg_restore -U \$POSTGRES_USER -d lumiere --no-owner --exit-on-error"'`
3. Démarrer le reste, vérifier `/v1/sante`. Ce qui a été joué depuis la sauvegarde n'est plus sur le serveur, mais reste sur les appareils (LUM-165). Un appareil dont le jeton n'a pas changé depuis la sauvegarde renvoie tout seul à son prochain passage. Les autres, donc la plupart de ceux utilisés depuis, passent à « Non connecté » : **prévenir les joueurs qu'ils doivent se reconnecter** pour que leurs réponses repartent. Rien n'est perdu sur l'appareil en attendant. Un compte créé depuis la sauvegarde n'y est plus : à la reconnexion, il est recréé avec le même identifiant, si `SECRET_COMPTES` n'a pas changé.

**Entre les étapes 2 et 3**, avant de démarrer l'API, supprimer de nouveau les comptes supprimés depuis la sauvegarde. Sur le serveur, depuis un dossier vide, avec `DISTANT` comme dans `sauvegarde.env` :

```
rclone copy "$DISTANT/suppressions" .
CONTENEUR=$(docker ps -q --filter label=com.docker.compose.service=postgres) /opt/lumiere/resupprimer.sh .
```

Le script affiche `DELETE` et le nombre de comptes retirés. Un compte recréé après sa suppression reste. Cas rare : si une suppression a été notée mais a échoué dans la base, le compte existe encore et sera retiré ici ; la personne l'avait demandé. La liste est copiée toutes les 5 minutes : si l'instance entière est perdue, une suppression des 5 dernières minutes peut manquer.

## Surveillance

Un service gratuit appelle `https://api.<domaine>/v1/sante` toutes les 5 minutes et envoie un courriel aux deux développeurs. Cette adresse répond 503 si la base ne répond pas. Le tester une fois en arrêtant l'API.

## Recette de J5

Le scénario complet est joué à chaque pull request dans la vraie application, contre la vraie API, avec deux appareils simulés et un compte de test (`apps/mobile/test/sync/recette_j5_test.dart`). Restent à faire à la main, une fois le serveur et la connexion Google en place, avec un compte Google qui ne sert qu'aux essais :

- [ ] Android, mode avion : jouer une série de Marc. Remettre le réseau, se connecter : l'écran Compte annonce les réponses ajoutées, puis « Synchronisé ».
- [ ] Web, dans Chrome, même compte : Marc montre le même nombre de versets vus.
- [ ] Web : jouer une série. Rouvrir l'application sur Android : le nombre de versets a suivi.
- [ ] Android : se déconnecter en gardant la progression, puis se reconnecter. Rien ne change.
- [ ] Android : supprimer le compte. Le Web, rechargé, demande de se reconnecter et garde sa progression.
- [ ] Une fenêtre de navigation privée, même compte Google : Marc est à 0 verset. Supprimer aussi ce compte.

Écrire la date et le résultat dans le ticket LUM-149.

## Changer un secret

| Secret | Comment | Effet |
| --- | --- | --- |
| `JWT_SECRET` | nouvelle valeur dans `.env`, puis `up -d` | les jetons d'accès (15 minutes) sont refusés, les applications les rafraîchissent seules |
| `SECRET_COMPTES` | **ne jamais le changer** | les comptes existants gardent leur identifiant, mais un compte à recréer après une panne en aurait un autre |
| `POSTGRES_PASSWORD` | `ALTER USER … PASSWORD`, puis `.env` (aussi dans `DATABASE_URL`), puis `up -d` | courte coupure |
| Clé `age` | nouvelle paire, nouvelle `CLE_PUBLIQUE` | garder l'ancienne clé privée 30 jours, pour les sauvegardes déjà faites |
| Clé SSH de déploiement | nouvelle clé dans `authorized_keys` et dans les secrets GitHub, retirer l'ancienne | aucun |
