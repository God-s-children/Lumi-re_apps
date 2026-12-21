# Serveur

L'instance Oracle Cloud n'est pas créée. La région, la carte bancaire et l'alerte budgétaire ne s'inventent pas. Ce document est la procédure à suivre le jour où le compte existe.

## Accès

- SSH par clé uniquement, utilisateur `lumiere`, jamais `root`, jamais par mot de passe.
- Le port 22 n'est ouvert que depuis les adresses des deux développeurs. 80 et 443 sont ouverts pour tous, y compris dans `iptables` de l'image Ubuntu.
- Fuseau UTC. `unattended-upgrades` et `fail2ban` sont installés.
- Docker et l'extension compose. Les fichiers sont dans `/opt/lumiere/`, le fichier `.env` est en droits `600`.

## Recréer l'instance

1. Région UE, choisie une fois pour toutes. Ampere A1 dans les limites gratuites, IP publique réservée.
2. Alerte budgétaire à 1 €, courriel aux deux développeurs.
3. Enregistrement DNS `A` de `api.<domaine>` vers cette IP.
4. Copier `docker-compose.prod.yml` et `Caddyfile`. Renseigner `.env` (`DATABASE_URL`, `GOOGLE_WEB_CLIENT_ID`, `JWT_SECRET`, `ALLOWED_ORIGIN`, `SENTRY_DSN`, `POSTGRES_PASSWORD`).
5. `docker compose -f docker-compose.prod.yml up -d`, puis `curl -f https://api.<domaine>/v1/sante`.
6. PostgreSQL ne publie aucun port. `nmap -p 5432` doit le montrer fermé.

## Retour arrière

Redéployer l'étiquette d'image précédente : `API_TAG=server-v<précédent> docker compose -f docker-compose.prod.yml up -d`, puis revérifier `/v1/sante`.

## Sauvegarde

Chaque jour : `pg_dump` compressé, chiffré avec `age`, clé privée hors du serveur, copie hors de l'instance, conservation 30 jours. Une fois par mois, restaurer la veille dans un PostgreSQL local et comparer le nombre d'utilisateurs et d'événements. Cette restauration n'a pas encore été faite, parce que le serveur n'existe pas.
