# Fiche Google Play (LUM-114)

**Brouillon, à relire à deux.** Rien n'est saisi dans la Play Console. Les règles de Google ont été lues le 26 décembre 2026 ; les relire le jour de la saisie.

## 0. Décidé le 28 décembre 2026

1. **La première version contient-elle le jeu à plusieurs et les comptes ?**
   **Non.** Le serveur n'est pas en service, et la partie 6 montre ce que Google demande de plus. Les textes ci-dessous ont donc deux versions : **A, sans compte** (bêta et lancement) et **B, avec compte et jeu à plusieurs** (quand le serveur existe).
   Pour la version A, il faut encore cacher « Jouer ensemble » quand l'application est construite sans adresse de serveur (le bouton est toujours affiché aujourd'hui), et vérifier l'écran Compte. L'autorisation du micro serait aussi à retirer du manifeste.
2. **Âge visé** : **16-17 ans et 18 ans et plus**. Si une tranche d'enfants est cochée, les règles « Familles » de Google s'appliquent.
3. **Application ou jeu** : **application**, catégorie « Livres et références ».

## 1. Textes de la fiche

**Titre** (30 caractères au plus) :

```text titre
Lumière – Quiz biblique
```

Q4 préfère « Lumière » seul s'il est libre. Le titre long dit mieux ce qu'est l'application : à choisir à deux.

**Description courte** (80 caractères au plus) :

```text courte
Quiz biblique en français : apprenez la Bible Louis Segond, livre par livre.
```

**Description longue, version A** (4 000 caractères au plus) :

```text longue-A
Lumière est un quiz biblique pour découvrir et retenir la Bible en français, livre par livre, à votre rythme.

Chaque question vient du texte de la Bible Louis Segond 1910. Après votre réponse, le verset s'affiche : vous apprenez aussi quand vous vous trompez.

LES 66 LIVRES
De la Genèse à l'Apocalypse, chaque livre se joue par niveaux, du plus facile au plus difficile. Lumière suit le canon protestant de 66 livres.

DES QUESTIONS VARIÉES
Compléter un verset, retrouver un chapitre : tous les livres ont leurs questions. Pour les livres déjà étudiés en détail, vous trouverez aussi qui parle, quel épisode est raconté ou dans quel ordre les événements se suivent.

CE QUI ÉCHAPPE REVIENT
Un verset manqué revient le lendemain. Chaque bonne réponse l'éloigne un peu plus. Votre étude biblique avance sans que vous ayez à tout reprendre.

LA BIBLE À LIRE
Le texte entier est dans l'application. Ouvrez un chapitre quand vous le souhaitez, même sans connexion.

VOTRE PROGRESSION VOUS APPARTIENT
Aucun compte à créer. Votre progression reste sur votre appareil, et vous pouvez l'exporter dans un fichier.

SIMPLE ET GRATUIT
Pas de publicité, pas d'achat. Le quiz et la lecture fonctionnent sans connexion. Seules les vidéos de présentation, créées par BibleProject et lues sur YouTube, demandent Internet.

Texte biblique : Louis Segond 1910, domaine public.
```

**À ajouter pour la version B**, avant « Votre progression vous appartient » :

```text ajout-B
JOUER ENSEMBLE
Avec un compte Google, répondez aux mêmes questions à 2, 3 ou 4 joueurs. Invitez vos proches avec un code. Après chaque correction, vous pouvez vous écrire ou vous parler.
```

Et remplacer « Aucun compte à créer. Votre progression reste sur votre appareil, et vous pouvez l'exporter dans un fichier. » par :

```text remplacement-B
Le compte est facultatif. Sans lui, votre progression reste sur votre appareil, et vous pouvez l'exporter dans un fichier. Avec lui, vous la retrouvez sur vos autres appareils.
```

**Coordonnées** : `contact@<domaine>` et `https://<domaine>` (LUM-108, pas encore achetés).

## 2. Images

| Image | Demandé par Google | État |
| --- | --- | --- |
| Icône | PNG 512 × 512, 1 Mo au plus | `apps/mobile/web/icons/Icon-512.png` a le bon format : à regarder dans la Play Console |
| Image de présentation | 1024 × 500, JPEG ou PNG sans transparence | **À créer** |
| Captures de téléphone | 2 au moins, 8 au plus. Pour être mis en avant : 4 au moins, en 1080 × 1920 | **À faire** |

Captures proposées, prises dans la vraie application, avec le corpus publié :
1. La liste des livres.
2. Une question à trou.
3. La correction, avec le verset.
4. Les niveaux d'un livre.
5. Le bilan d'une série.
6. La lecture d'un chapitre.

## 3. Politique de confidentialité

Adresse prévue : `https://<domaine>/confidentialite`. **Cette page n'existe pas encore** : le texte est seulement dans « À propos ». Il faut une page à elle, lisible sans installer l'application.

Points à corriger dans le texte actuel :
- « Hébergement **prévu** » : écrire ce qui est vrai le jour de la sortie.
- L'adresse de contact manque.
- Version B : dire que le **prénom** Google est enregistré, et que les parties (participants, réponses, scores) le sont aussi. Aucun nettoyage des anciennes parties n'a été trouvé dans le code du serveur : décider combien de temps on les garde. L'export du compte ne contient ni le prénom ni ces parties.

## 4. Formulaire « Sécurité des données »

Il est exigé dès le test fermé, pas pour le test interne.

### Version A

| Question | Réponse |
| --- | --- |
| L'application collecte ou partage des données ? | **Oui** (rapports de plantage) |
| Chiffrées pendant l'envoi ? | Oui |
| L'utilisateur peut demander la suppression ? | À décider : les rapports ne portent aucun identifiant de compte, donc on ne peut pas retrouver ceux d'une personne |

| Type de donnée | Collectée | Partagée | Facultative | But |
| --- | --- | --- | --- | --- |
| Journaux de plantage | Oui | Non (Sentry travaille pour nous) | Oui, un réglage l'arrête | Analyse |
| Diagnostics (version du système, mémoire, écran) | Oui | Non | Oui | Analyse |

Si la version publiée est construite **sans** `SENTRY_DSN`, rien n'est envoyé : la réponse devient « Non ».

Proposition pour YouTube : ne rien déclarer. Sur Android, la vidéo s'ouvre dans le navigateur intégré, seulement quand on la lance.

### Version B, en plus

| Type de donnée | Collectée | Partagée | Facultative | But |
| --- | --- | --- | --- | --- |
| Nom (prénom Google, montré aux joueurs de la partie) | Oui | Non | Oui | Fonctionnement de l'application, gestion du compte |
| Adresse électronique | Oui | Non | Oui | Gestion du compte |
| Identifiants utilisateur (Google et Lumière) | Oui | Non | Oui | Fonctionnement, gestion du compte |
| Identifiants d'appareil (créés par Lumière, table `devices`) | Oui | Non | Oui | Fonctionnement |
| Autres actions (réponses, progression, camarades, blocages) | Oui | Non | Oui | Fonctionnement |
| Autres messages dans l'application | Oui, **traitement éphémère** : ils passent par le serveur sans être gardés | Non | Oui | Fonctionnement |

- « Facultative » : tout cela n'existe que si la personne se connecte.
- **Voix** : elle va directement d'un appareil à l'autre, chiffrée, sans passer par notre serveur. Google n'exige pas de déclarer une donnée que seuls l'expéditeur et le destinataire peuvent lire. Proposition : ne pas la déclarer, à confirmer à deux.
- **Suppression** : répondre « Oui ». Adresse demandée : `https://<domaine>/supprimer-compte`. La page existe dans l'application, mais dit encore qu'aucun domaine n'est acheté.

**À régler avant la version B** : le serveur envoie à Sentry l'erreur entière (`apps/server/bin/server.dart`), alors que le commentaire juste au-dessus prévient qu'un message d'erreur PostgreSQL peut contenir une adresse électronique. L'application, elle, n'envoie que le type et la trace.

## 5. Classification du contenu et autres déclarations

Répondre d'après le contenu réel. Les intitulés exacts sont à lire dans la Play Console.

| Sujet | Réponse proposée |
| --- | --- |
| Images violentes ou sexuelles | Non |
| Texte qui évoque violence ou sexualité | **Oui, sans image** : le texte entier de la Bible est dans l'application |
| Jeux d'argent, drogue, achats | Non |
| Les utilisateurs peuvent communiquer entre eux | A : non. B : **oui** (écrit et voix) |
| Partage de la position | Non |
| Publicités | Non |
| Accès réservé (identifiants à donner à Google) | A : non. B : oui, préparer un compte de test |
| Application d'actualités, de santé, financière ou publique | Non |

Niveau d'API : Google exige 36 pour une nouvelle application. Flutter 3.50.1 vise 36 par défaut, et le projet garde ce réglage.

## 6. Ce qui bloque la version B

Dès que des joueurs peuvent s'écrire ou se parler, Google demande :

| Exigence | Aujourd'hui |
| --- | --- |
| Bloquer un joueur | Fait (LUM-155) |
| **Signaler un joueur ou un message dans l'application** | **Rien trouvé.** « Signaler un problème » ouvre un courriel, sans destinataire pour l'instant |
| **Accepter des règles d'utilisation avant d'écrire** | **Rien trouvé** |
| Dire dans ces règles ce qui est interdit | À écrire |
| Traiter les signalements | À organiser : qui, en combien de temps, avec quelle sanction |

La discussion est déjà fermée dans les parties ouvertes à tous. Cela réduit le risque, mais le signalement reste à prévoir. Ces points demandent un ticket à part.

## 7. Avant d'envoyer

- [x] Les trois décisions de la partie 0 sont prises à deux.
- [ ] « Jouer ensemble » est caché dans la version sans serveur, et l'autorisation du micro retirée.
- [ ] Le compte développeur est vérifié (LUM-005).
- [ ] Le domaine, l'adresse de contact et la page de confidentialité répondent (LUM-108).
- [ ] Les textes disent seulement ce que fait la version envoyée.
- [ ] Le fichier Android est signé avec la clé d'envoi (LUM-105). Aujourd'hui, la version publiée serait signée avec la clé de débogage.
- [ ] Le nom sous l'icône est « Lumière » : le manifeste dit encore `lumiere`.
- [ ] Les images sont prêtes.
- [ ] La Play Console n'affiche plus d'avertissement bloquant.

## Sources

- [Textes de la fiche et création de l'application](https://support.google.com/googleplay/android-developer/answer/9859152?hl=fr)
- [Images](https://support.google.com/googleplay/android-developer/answer/9866151?hl=fr)
- [Sécurité des données](https://support.google.com/googleplay/android-developer/answer/10787469?hl=fr)
- [Contenus créés par les utilisateurs](https://support.google.com/googleplay/android-developer/answer/9876937?hl=fr)
- [Suppression de compte](https://support.google.com/googleplay/android-developer/answer/13327111?hl=fr)
- [Niveau d'API](https://support.google.com/googleplay/android-developer/answer/11926878?hl=fr)
- [Test fermé des comptes personnels](https://support.google.com/googleplay/android-developer/answer/14151465?hl=fr)
