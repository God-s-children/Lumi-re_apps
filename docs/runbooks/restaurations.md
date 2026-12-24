# Restaurations vérifiées (LUM-149)

Une ligne par essai, avec `apps/server/exploitation/verifier_restauration.sh`. Une fois par mois, et avant J5.

| Date | Sauvegarde | Attendu (comptes, événements) | Restauré | Résultat | Par |
| --- | --- | --- | --- | --- | --- |

Aucune restauration de la vraie base pour l'instant : le serveur n'existe pas. La CI sauvegarde et restaure sa base de test à chaque pull request (`exploitation/essai.sh`), ce qui vérifie les scripts, pas les sauvegardes du serveur.
