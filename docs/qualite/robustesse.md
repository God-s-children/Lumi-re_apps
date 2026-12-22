# Robustesse (LUM-113)

Les cas rares qui font perdre une progression : ce qui les couvre, et ce qu'il faut encore vérifier à la main.

## Tests automatiques

| Cas | Test |
| --- | --- |
| Arrêt brutal pendant une question | `packages/domain/test/progression/cas_limites_test.dart` (reprise au même point), `apps/mobile/integration_test/robustesse_test.dart` (fichiers SQLite d'un vrai Android, base jamais fermée) |
| Changement d'heure | `cas_limites_test.dart` (« horloge de l'appareil modifiée »), `robustesse_test.dart` |
| Changement de fuseau | `packages/domain/test/model/json_roundtrip_test.dart` (toute date est enregistrée en UTC) |
| Import d'une sauvegarde | `cas_limites_test.dart`, `apps/mobile/test/ui/sauvegarde_test.dart` |
| Mise à jour du corpus | `cas_limites_test.dart`, `apps/mobile/integration_test/mise_a_jour_corpus_test.dart` |
| Deux onglets Web | `apps/mobile/test/app/onglet_test.dart` (navigateur simulé) |
| Stockage du navigateur vidé | `onglet_test.dart` (message et rechargement) |
| Erreur asynchrone sur le Web | `apps/mobile/test/app/erreurs_test.dart` |

## Comportement attendu sur le Web

- **Deux onglets.** Un seul onglet est actif (Web Locks, verrou `lumiere-onglet-actif`). L'autre affiche « Lumière est ouverte dans un autre onglet » et « Continuer ici ». Il reprend tout seul quand l'onglet actif se ferme. Drift partage bien la base, mais chaque onglet garde le journal en mémoire (PERF-01) : à deux, ils ouvraient deux séries du même niveau. Un navigateur sans Web Locks garde l'ancien comportement.
- **Stockage vidé pendant l'usage.** La réponse suivante ne peut pas s'enregistrer : l'écran le dit et propose de recharger. L'application repart alors de zéro ; seule une sauvegarde exportée ramène la progression.
- **Réseau coupé.** Une fois la page chargée, les séries et la Bible continuent. **Recharger la page sans réseau ne marche pas** : le site n'a pas de service worker.

## Vérification manuelle

À refaire avant une version publiée. Dernier passage : 22 décembre 2026.

| Vérification | Résultat |
| --- | --- |
| Web, Chrome : deux onglets, « Continuer ici » en pleine série, puis fermeture du second | Réussi : le premier reprend à la question 2, répondue dans le second |
| Web, Chrome : réseau coupé, répondre et ouvrir un chapitre de la Bible | Réussi |
| Web, Chrome : recharger la page sans réseau | Page d'erreur du navigateur (voir plus haut) |
| Web, Chrome : effacer les données du site, puis répondre | Réussi : message, puis « Recharger la page » relance l'application |
| Android, émulateur : mode avion dès l'installation | Réussi |
| Android, émulateur : processus tué (`kill -9`) sur une question, puis juste après « Valider » | Réussi : même question, puis question suivante |
| Android, émulateur : fuseau d'Auckland et date en 2028, répondre, puis remettre à l'heure | Réussi : la série continue |
| Web : Firefox et Safari (iPhone) | À faire |
| Android : les trois vérifications ci-dessus sur un vrai téléphone | À faire |

Les vérifications Android se font avec une version optimisée (`flutter build apk --profile`). La version de débogage a affiché une fois « lumiere isn't responding » pendant l'installation des versets, sur un émulateur à court de mémoire ; la version optimisée, non.

## Anomalies trouvées

1. **Deux onglets ouvraient deux séries du même niveau.** Corrigé : un seul onglet actif.
2. **Sur le Web, une erreur asynchrone n'affichait rien.** Le moteur Web de Flutter n'appelle pas `PlatformDispatcher.onError` ([flutter#100277](https://github.com/flutter/flutter/issues/100277)) : une réponse non enregistrée laissait la question à l'écran, sans message. Corrigé par `lancerAvecGarde`.
3. **Stockage effacé : l'écran d'erreur ne proposait que de revenir à l'accueil**, ce qui ne rendait pas la base. Corrigé.
