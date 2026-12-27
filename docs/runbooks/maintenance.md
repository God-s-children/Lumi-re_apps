# Maintenance (LUM-132)

Ce qu'il faut faire pour corriger ou enrichir Lumière après sa sortie. Le serveur a son propre document : [serveur.md](serveur.md).

**Trois règles valables partout**
- On corrige **la cause** (règle, annotation, lexique), jamais une question isolée.
- Une branche, une pull request, une relecture par l'autre développeur (D23). La CI est verte avant la fusion.
- Tout changement dans `data/` qui doit arriver chez les joueurs demande une **nouvelle version du corpus** (partie 1).

## 1. Publier une nouvelle version du corpus

Toutes les commandes partent de `packages/corpus_tools`.

1. Faire les changements dans `data/`, puis les contrôler :

   ```
   dart run corpus_tools annotations check
   dart run corpus_tools encouragements check
   ```

2. **Monter le numéro dans `data/VERSION`.** L'application n'installe un corpus que si son numéro a changé : avec le même numéro, un téléphone garde l'ancien.

   | Changement | Exemple |
   | --- | --- |
   | Correction d'une annotation, d'un nom, d'un encouragement | 0.2.1 → 0.2.2 |
   | Nouveau livre annoté, versets qui changent de niveau, nouvelle forme de la base | 0.2.1 → 0.3.0 |

3. Si des versets changent de niveau (règle, paramètre ou lexique), monter aussi `versionAllocation` dans `lib/annotation/allocation.dart`, et écrire dans son commentaire combien de versets bougent. `dart run corpus_tools allocation` écrit un résumé par livre dans `build/rapport_allocation.md` : le comparer avant et après. Un résumé identique ne prouve pas que rien n'a bougé : pour compter, comparer la colonne `level` de `verse_annotations` entre l'ancien et le nouveau `corpus.sqlite`.

4. Construire et embarquer :

   ```
   dart run corpus_tools build --check
   dart run tool/embarquer_corpus.dart
   ```

   `--check` construit deux fois et échoue si les deux résultats diffèrent ou si la base est trop grosse. La seconde commande remplace `corpus.sqlite.gz` et `manifest.json` dans `apps/mobile/assets/corpus/`.

5. Vérifier que `apps/mobile/assets/corpus/manifest.json` porte le nouveau numéro, puis lancer `flutter test` dans `apps/mobile`.

6. Tirer un nouvel échantillon pour chaque livre touché, et le lire. Les 66 fichiers existent déjà dans `docs/relectures/questions/`, et la commande refuse de les remplacer sans `--forcer`. **Avant `--forcer`, ouvrir le fichier** : si la colonne `classement` est remplie, vérifier que ce travail est déjà dans `main`, car il est effacé du fichier.

   ```
   dart run corpus_tools questions-sample --livre Mark --graine 2 --forcer
   dart run corpus_tools questions-report
   ```

7. Ouvrir la pull request. Y écrire : l'ancien et le nouveau numéro, ce qui change, et le nombre de versets qui changent de niveau.

8. Après la fusion, publier (partie 4). L'application **et** le serveur contiennent chacun leur copie du corpus : le serveur se redéploie aussi, avec un tag `server-v*`.

**Vérifier après la sortie** : Paramètres, À propos, « Version du texte et des annotations » montre le nouveau numéro, et la progression est toujours là.

## 2. Corriger une annotation

Exemple : une question dit que Pierre parle, alors que c'est Jean.

1. Retrouver le verset, puis le fichier dans `data/annotations/<Livre>/`. Le format est décrit dans [format.md](../annotation/format.md).

   | Ce qui est faux | Fichier |
   | --- | --- |
   | La personne ou le lieu cité | `mentions.yaml`, `entites.yaml` |
   | Qui parle | `locuteurs.yaml` |
   | L'ordre ou le texte d'un événement | `evenements.yaml` |
   | L'épisode | `pericopes.yaml` |
   | Un verset trompeur hors de son contexte | `sensibles.yaml` |
   | Un nom propre, dans tous les livres | `data/lexiques/noms_propres.yaml` |

2. Corriger et mettre `statut: corrige` là où l'entrée a un statut. **Ne jamais changer un `id` d'entité.**
3. Chercher la même erreur ailleurs dans le livre : elle est rarement seule.
4. Faire relire par une seconde personne, avec la Segond 1910 ouverte.
5. Suivre la partie 1.

**Un livre entier pose problème ?** Mettre `dans_le_corpus: false` dans son `livre.yaml`, puis publier une nouvelle version. Le livre reste jouable, sans les questions tirées de ses annotations.

## 3. Ajouter ou corriger un encouragement

1. Écrire le message dans `data/encouragements/banque.yaml`, en suivant le [guide éditorial](../guide_editorial.md). L'entrée a un `id` neuf et `active: false`.
2. Une **autre personne** le relit, puis remplit `reviewed_by` et `reviewed_on` (AAAA-MM-JJ), et met `active: true`.
3. Lancer `dart run corpus_tools encouragements check --stats` : il contrôle le fichier et compte les messages par événement.
4. Suivre la partie 1. Seuls les messages actifs entrent dans le corpus.

Pour retirer un message, mettre `active: false`. Ne pas réutiliser son `id`.

## 4. Publier une version de l'application

1. Monter `version` dans `apps/mobile/pubspec.yaml` (par exemple `1.0.1+2`) et `versionApplication` dans `apps/mobile/lib/ui/screens/ecran_a_propos.dart`. Un test vérifie que les deux concordent. Le nombre après le `+` doit augmenter à chaque envoi sur Google Play.
2. Fusionner, attendre la CI verte sur `main`, puis poser un tag `v*` sur `main`.
   - **Web** : le tag met le site en production tout seul ([DEPLOIEMENT-WEB.md](../DEPLOIEMENT-WEB.md)).
   - **Android** : la construction signée n'existe pas encore (LUM-105). Quand elle existera, le fichier sera envoyé à la main dans la Play Console.
3. Si le serveur change aussi, l'ordre est écrit dans la pull request. Par défaut : d'abord l'application qui sait lire la nouveauté, puis le serveur qui l'envoie.
4. Ouvrir l'application publiée, jouer une série, vérifier les deux versions dans « À propos ».

**Retour en arrière.** Google Play n'accepte pas un numéro plus petit : on publie l'ancien code avec un numéro plus grand. Pour le corpus, même règle : on remet les anciennes données avec un **nouveau** numéro. Pour le serveur : [serveur.md](serveur.md), « Retour arrière ».

## 5. Répondre aux messages

Adresse : `contact@<domaine>`. **Elle n'existe pas encore** : elle vient avec le nom de domaine (LUM-108). Le jour venu :

- [ ] Envoyer un message de test et vérifier qu'il arrive aux deux développeurs.
- [ ] La mettre dans `adresseSignalement` (`apps/mobile/lib/ui/screens/ecran_erreur.dart`), vide aujourd'hui : « Signaler un problème » ouvre un courriel sans destinataire.
- [ ] La mettre dans la page `/supprimer-compte`, dans la politique de confidentialité et dans la fiche Google Play.

| Message reçu | Que faire |
| --- | --- |
| Une question est fausse | Demander le verset, vérifier dans la Segond 1910, puis partie 2 |
| Un plantage | Demander l'appareil et la version, puis [rapports_plantage.md](rapports_plantage.md) |
| Progression perdue | Demander si une sauvegarde a été exportée ou un compte connecté. Sans l'un ni l'autre, elle ne se retrouve pas : le dire clairement |
| Suppression d'un compte | Vérifier que la demande vient de l'adresse du compte. Orienter d'abord vers Paramètres, Compte, Supprimer mon compte |
| Un joueur se comporte mal | Expliquer comment le bloquer, noter les faits, en parler à deux |

Ne jamais demander un mot de passe, et ne pas recopier de données personnelles dans un ticket GitHub.

## 6. Chaque mois

- [ ] Lire les avis Google Play, répondre à ceux qui signalent un défaut, ouvrir un ticket par défaut confirmé.
- [ ] Regarder les plantages dans Sentry et dans la Play Console.
- [ ] Lire les messages de la Play Console : règles nouvelles, dates limites, niveau d'API exigé.
- [ ] Vérifier que le domaine se renouvelle et que l'adresse de contact reçoit bien.
- [ ] Si le serveur est en service : tester une restauration ([restaurations.md](restaurations.md)).

| Mois | Fait par | Remarques |
| --- | --- | --- |
| | | |

## Essai à blanc

À faire une fois par l'autre développeur, sur une branche jetable : corriger un encouragement, monter `data/VERSION`, construire, embarquer, lancer les tests, puis supprimer la branche sans la fusionner. Noter ici ce qui n'était pas clair.

| Date | Fait par | Résultat |
| --- | --- | --- |
| | | |
