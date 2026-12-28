# Kit de recrutement des testeurs (LUM-115)

**Brouillon, à relire à deux.** Rien n'est publié. Les textes partent seulement quand les liens existent et que LUM-120 et LUM-121 sont terminés.

À remplacer partout avant l'envoi :

| Repère | Valeur | Vient de |
| --- | --- | --- |
| `[LIEN-GROUPE]` | adresse du Google Group des testeurs | LUM-120 |
| `[LIEN-ANDROID]` | lien d'inscription officiel de Google Play | LUM-120 |
| `[LIEN-WEB]` | adresse de la bêta Web | LUM-121 |
| `[LIEN-FORMULAIRE]` | formulaire de retour | ce ticket, partie 4 |

**Règles pour nous**
- Relire les règles de chaque communauté le jour de l'envoi : elles changent, et elles n'ont pas été vérifiées en écrivant ce kit.
- Ne jamais demander une note ni un avis positif. On demande des défauts.
- Dans un échange « test contre test », tester vraiment l'application de l'autre pendant 14 jours.
- Dans le Google Group, réserver la liste des membres et leurs adresses aux gestionnaires : les testeurs ne doivent pas se voir entre eux.
- Dire ce qui manque : pas d'application iPhone, textes en français seulement.

---

## 1. Instructions pour les testeurs

### Sur Android

> **Il faut** un téléphone Android et un compte Google. C'est gratuit.
>
> 1. Rejoignez le groupe des testeurs : [LIEN-GROUPE]
> 2. Avec le **même compte Google**, ouvrez [LIEN-ANDROID] et acceptez de devenir testeur.
> 3. Installez Lumière depuis la page Google Play qui s'affiche. Si elle est introuvable, attendez quelques heures : l'inscription n'est pas toujours immédiate.
> 4. **Restez inscrit au moins 14 jours**, sans quitter le test. Google l'exige avant d'autoriser la sortie de l'application. Si vous partez, votre place ne compte plus.
>
> Ouvrez l'application plusieurs fois pendant ces deux semaines, quand vous en avez envie. Quelques minutes suffisent.

### Sur iPhone ou ordinateur

> Ouvrez [LIEN-WEB] dans votre navigateur. Il n'y a rien à installer.
>
> Votre progression est gardée **dans ce navigateur**. Elle disparaît si vous effacez ses données, et une fenêtre privée ne la garde pas.
>
> **Sur iPhone**, revenez au moins une fois par semaine, ou exportez votre progression depuis les paramètres : Safari peut effacer les données d'un site que vous n'ouvrez plus.

### À savoir

> - Pas de publicité. Aucun compte n'est nécessaire.
> - Le texte est celui de la Bible Louis Segond 1910, en 66 livres.
> - Sur Android, les quiz et la lecture marchent sans réseau. Les vidéos ont besoin d'Internet.
> - C'est une version d'essai : vous pouvez trouver des défauts, et c'est ce que nous cherchons.
> - Si l'application plante, un rapport technique nous est envoyé, sans votre nom, votre compte ni vos réponses. Vous pouvez le désactiver dans les paramètres.

Garder la dernière ligne seulement si la version envoyée est construite avec `SENTRY_DSN`. Sinon, aucun rapport ne part.

---

## 2. Ce que les testeurs ont à faire

> Faites-en autant que vous voulez, dans cet ordre. Comptez 5 à 10 minutes par étape.
>
> **Jour 1**
> 1. **Une série sur Marc.** Accueil, « Faire un quiz », Marc, « Nouvelle série ». Les questions sont-elles claires ? Une bonne réponse a-t-elle été refusée ?
> 2. **Une série ratée exprès**, dans le même livre : trompez-vous à toutes les questions. La correction est-elle facile à comprendre ?
>
> **Jour 2**
>
> 3. **La révision.** Au moins 24 heures après la série ratée, rouvrez Marc : les versets manqués sont à revoir. Les retrouvez-vous facilement ?
>
> **Les jours suivants**
>
> 4. **Un livre court** : Jude, qui n'a qu'un chapitre.
> 5. **Un autre évangile** : Matthieu, Luc ou Jean.
> 6. **La lecture.** Ouvrez « Lire la Bible » et lisez un chapitre. La taille du texte vous convient-elle ?
> 7. **La sauvegarde.** Paramètres, « Exporter ma progression », puis « Importer une sauvegarde » avec ce fichier. Votre progression doit rester la même.
>
> **À la fin**, répondez au formulaire : [LIEN-FORMULAIRE]. Un défaut gênant ? Envoyez-le tout de suite, sans attendre la fin.

« Jouer ensemble » demande le serveur. Ne l'ajouter à la liste qu'une fois le serveur en service (LUM-148).

---

## 3. Un texte par canal

### Reddit

**1. r/AndroidClosedTesting** (échange, en anglais)

> **[Test for test] Lumière, a French Bible quiz – 14 days**
>
> Hi! We are two developers and need testers for our closed test. Lumière is a free Bible quiz with no ads and no account needed.
>
> The app is in French only, but you can try it without speaking French: open a book, start a series, answer. Most questions are taps; some ask you to type a word.
>
> 1. Join the group: [LIEN-GROUPE]
> 2. Opt in and install: [LIEN-ANDROID]
> 3. Please stay opted in for 14 days and open it from time to time.
>
> Leave your link in the comments. We will install your app, keep it for 14 days and send you real feedback.

**2. r/TestMyApp** (en anglais)

> **Lumière: a French Bible quiz, looking for feedback (Android and web)**
>
> Lumière goes through the 66 books of the Bible, book by book, with short quizzes. Verses you miss come back the next day. Free, no ads, no account needed. French only.
>
> Android: [LIEN-GROUPE], then [LIEN-ANDROID]
> Web: [LIEN-WEB]
>
> We would like to know: was anything confusing in your first five minutes? Did anything look broken on your device?

**3. r/alphaandbetausers** (en anglais)

> **Pre-launch beta: Lumière, a Bible quiz in French**
>
> We have not launched yet, and some things are still rough. The app is a free quiz on the 66 books of the Bible, using the public-domain Louis Segond 1910 text. It is in French only, so French speakers will get the most out of it.
>
> We are looking for unclear questions, correct answers marked wrong, and display problems.
>
> Android: [LIEN-GROUPE], then [LIEN-ANDROID]
> Web: [LIEN-WEB]
> Feedback form (in French, but answers in English are fine): [LIEN-FORMULAIRE]

**4. r/betatests** (en anglais, à mettre au format demandé par la communauté)

> **Lumière | Android and web | French Bible quiz | Closed beta**
>
> **What it is:** short quizzes on the Bible, book by book, with review of missed verses.
> **Language:** French only.
> **Price:** free, no ads, no account needed.
> **How long:** 14 days on Android, as long as you like on the web.
> **Join:** [LIEN-GROUPE], then [LIEN-ANDROID]. Web: [LIEN-WEB]
> **Feedback:** [LIEN-FORMULAIRE]

**5. r/droidapptesters** (en anglais)

> **Android testers wanted: Lumière, a Bible quiz in French (14 days)**
>
> Free, no ads, no account needed. French only; most questions are answered with a tap.
>
> Join the group ([LIEN-GROUPE]), opt in and install ([LIEN-ANDROID]), and stay for 14 days. Please tell us your phone model if something looks wrong. Happy to test your app in return.

### Applications et Discord

**6. Testers Community** (en anglais, dans la fiche de l'application)

> Lumière is a free Bible quiz in French. Suggested test: open "Marc", tap "Nouvelle série" and answer the 10 questions, getting at least 5 wrong on purpose. At least 24 hours later, open "Marc" again and do the review. No account or payment is needed.

**7. Serveurs Discord d'entraide** (en anglais, seulement dans les salons prévus, jamais en message privé)

> Hi! Looking for Android testers for Lumière, a free Bible quiz in French (no ads, no account needed). 14 days, test for test.
> Group: [LIEN-GROUPE]
> Install: [LIEN-ANDROID]
> Send me your link and I will test yours for 14 days too.

### Facebook

**8. Groupes « Android Closed Testing »** (en anglais) : reprendre le texte 7.

**9. Groupes chrétiens francophones**

D'abord, aux administrateurs :

> Bonjour,
>
> Nous sommes deux développeurs et nous préparons Lumière, un quiz gratuit pour découvrir et mémoriser la Bible, livre par livre. Il n'y a ni publicité ni compte obligatoire.
>
> Nous cherchons des lecteurs de la Bible pour l'essayer avant sa sortie et nous dire si les questions sont justes et fidèles au texte.
>
> Nous permettez-vous de publier un message dans votre groupe ? Nous pouvons vous l'envoyer avant. Si ce n'est pas le bon endroit, nous comprenons très bien.

Puis, seulement avec leur accord :

> Bonjour à tous,
>
> Avec l'accord des administrateurs, nous vous présentons **Lumière**, un quiz gratuit sur la Bible que nous préparons à deux.
>
> On avance livre par livre, de la Genèse à l'Apocalypse. Un verset manqué revient le lendemain, pour mieux le retenir. On peut aussi lire la Bible dans l'application.
>
> Le texte est celui de la **Louis Segond 1910**, en **66 livres** : les livres deutérocanoniques n'y sont pas.
>
> Votre avis de lecteurs compte beaucoup pour nous. Une question vous paraît-elle fausse, ambiguë ou maladroite ? Dites-le-nous avec la référence du verset.
>
> Sur Android : [LIEN-GROUPE], puis [LIEN-ANDROID]
> Sur iPhone ou ordinateur : [LIEN-WEB]
> Pour nous répondre : [LIEN-FORMULAIRE]
>
> Merci !

### Annuaires et forums

**10. Betabound** (en anglais)

> Lumière is a free Bible quiz in French for Android and the web. It covers the 66 books with short quizzes and brings missed verses back for review. No ads, no account needed. We are looking for French-speaking testers to report unclear questions, wrong corrections and display problems over 14 days.
>
> Android: [LIEN-GROUPE], then [LIEN-ANDROID]
> Web: [LIEN-WEB]

**11. Forum Frandroid**

> **[Bêta] Lumière, un quiz biblique gratuit et sans publicité**
>
> Bonjour,
>
> Nous sommes deux à développer Lumière, un quiz sur les 66 livres de la Bible, avec révision des versets manqués et lecture du texte (Louis Segond 1910). L'application est faite avec Flutter. Les quiz fonctionnent hors ligne et sans compte.
>
> Nous cherchons des testeurs Android pour 14 jours. Vos retours sur la fluidité, l'affichage et la taille du texte nous aideront : indiquez votre modèle de téléphone et votre version d'Android.
>
> Inscription : [LIEN-GROUPE], puis [LIEN-ANDROID]
> Version Web : [LIEN-WEB]
> Retours : ici ou sur [LIEN-FORMULAIRE]

**12. Indie Hackers** (en anglais)

> **We are two developers building a French Bible quiz, and we need testers**
>
> Lumière turns the 66 books of the Bible into short quizzes. Questions are generated from the text by plain algorithms, with no AI model in the app, and quizzes work offline on Android. It is free, with no ads.
>
> Google requires 12 testers for 14 days before a personal account can publish, so this is where we are now. If you read French, we would love your feedback.
>
> Android: [LIEN-GROUPE], then [LIEN-ANDROID]
> Web: [LIEN-WEB]

---

## 4. Formulaire de retour

À créer dans Google Forms ou Tally (gratuits). Ne pas collecter l'adresse électronique : désactiver cette option. Dans Google Forms, laisser aussi « Limiter à une réponse » désactivé : sinon, il faut un compte Google pour répondre.

En tête :

> Merci d'avoir essayé Lumière ! Trois minutes suffisent, et aucune question n'est obligatoire. N'écrivez pas votre nom ni votre adresse.

| N° | Question | Réponse |
| --- | --- | --- |
| 1 | Où avez-vous essayé Lumière ? | Android / iPhone / Ordinateur |
| 2 | Quel appareil ou quel navigateur ? | texte court |
| 3 | Qu'avez-vous essayé ? | cases : série, révision, livre court, évangile, lecture, sauvegarde |
| 4 | Les questions étaient-elles claires ? | de 1 (pas du tout) à 5 (tout à fait) |
| 5 | Une question vous a-t-elle paru fausse, ambiguë ou maladroite ? Indiquez le verset et ce qui ne va pas. | texte long |
| 6 | Une bonne réponse a-t-elle été refusée, ou une mauvaise acceptée ? Indiquez le verset et votre réponse. | texte long |
| 7 | Les messages d'encouragement vous ont-ils plu ? | Oui / Non / Pas remarqués, puis « Pourquoi ? » |
| 8 | L'application s'est-elle fermée, bloquée ou mal affichée ? Que faisiez-vous ? | texte long |
| 9 | Qu'est-ce qui vous a manqué ou gêné ? | texte long |
| 10 | Allez-vous continuer à l'utiliser ? | Oui / Peut-être / Non, puis « Pourquoi ? » |

Les questions 5 et 6 servent à LUM-124 : un ticket par défaut confirmé.

---

## 5. Avant d'envoyer

- [ ] Elie224 et Djo145 ont relu les textes.
- [ ] Les quatre repères sont remplacés, et chaque lien est ouvert depuis un compte extérieur au binôme.
- [ ] L'un de nous a suivi le kit de bout en bout comme un testeur, formulaire compris.
- [ ] Les promesses sont encore vraies : gratuit, sans publicité, sans compte obligatoire, quiz hors ligne sur Android.
- [ ] La politique de confidentialité est en ligne (LUM-114).
- [ ] « Signaler un problème » a un destinataire : le courriel s'ouvre sans adresse tant que `adresseSignalement` est vide (LUM-108).
