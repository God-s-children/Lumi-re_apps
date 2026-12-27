# Performances

Mesures liées à GEN-10 / LUM-053 et LUM-112. Les seuils de référence restent ceux de la feuille de route tant que Q6 n’est pas figée autrement : **50 ms / question**, **300 ms / série**.

## Générateur (LUM-053)

| Environnement | Pire série | Pire moy. / question | Date | Notes |
| --- | --- | --- | --- | --- |
| VM CI (`dart test -t perf`) | 21,6 ms | 2,16 ms | 2026-12-09 | Fixture `discoveryCorpus`, 20 séries après warm-up |
| Chrome (`dart test -p chrome -t perf`) | 16,7 ms | 1,67 ms | 2026-12-09 | Même batterie |
| flutter-tester (integration_test) | 10,0 ms | 1,00 ms | 2026-12-09 | `perf_generateur_test.dart` |
| Android (POCO X5 5G / appareil) | à mesurer | à mesurer | — | À refaire sur le téléphone de Djo145 (Q6) |

Ces mesures utilisent un livre d'essai de 30 à 40 versets : elles ne montrent pas une lenteur qui grandit avec le livre. D'où la mesure suivante.

### Vrais livres (27 décembre 2026)

`grands_livres_perf_test.dart` : corpus embarqué, livre déjà en mémoire et générateur neuf à chaque série, comme dans l'application. Pour chaque niveau, meilleur de trois passages ; on garde le pire niveau. Ordinateur de développement, VM Dart.

| Livre | Pire série avant | Pire série après | Pire moy. / question après |
| --- | --- | --- | --- |
| Marc (annoté) | **498 ms** | 57 ms | 4,8 ms |
| Genèse | 240 ms | 107 ms | 8,7 ms |
| Psaumes | 249 ms | 127 ms | 11,1 ms |
| Jérémie | **334 ms** | 109 ms | 10,3 ms |
| Ésaïe | 288 ms | 95 ms | 9,5 ms |
| Ézéchiel | **302 ms** | 98 ms | 9,1 ms |

En gras : au-dessus de 300 ms. Un téléphone est plus lent qu'un ordinateur : la mesure sur le POCO X5 5G reste nécessaire.

**La limite suit la vitesse de l'ordinateur.** Le même jour, le même ordinateur est devenu environ quatre fois plus lent (processeur resté à basse fréquence) : le nouveau générateur prenait jusqu'à 650 ms par série, l'ancien presque 2 s sur Marc. Le test mesure donc aussi un calcul témoin (`test/support/vitesse_machine.dart`), sans rapport avec le code du générateur, et relève les limites d'autant. Dans la CI (`CI=true`), elles restent à 300 ms par série et 50 ms par question ; #327 y prend 173 ms au pire. Sur l'ordinateur ralenti, le test accepte le nouveau générateur et refuse l'ancien sur Marc et Jérémie.

Ce qui a changé, sans changer aucune question (1 494 séries de découverte et de révision des 66 livres, identiques avant et après) :

1. Les épisodes d'un verset sont cherchés une fois par question, plus une fois par mot du livre.
2. « La fin du verset » ne normalise que le premier mot des fins comparées.
3. Le nom de chaque personne est comparé une fois par question, plus à chacune de ses apparitions.
4. Le générateur garde les trois derniers livres lus. Le serveur, qui garde le même générateur, ne relit donc plus la base à chaque partie. L'application crée un générateur par série : elle n'en profite pas.

Commandes :

```bash
cd packages/domain && dart test -t perf
cd packages/domain && dart test -p chrome -t perf
cd apps/mobile && flutter test integration_test/perf_generateur_test.dart
```

## Optimisations envisagées si un seuil casse

1. Dans l'application, garder le générateur d'une série à l'autre, au moins sur le Web où tout reste dans le même fil : la suite du même livre passerait à environ 10 ms sur ordinateur.
2. Index SQLite sur `verse_id` / annotations de niveau (LUM-016).
3. Sortir le calcul du fil UI au-delà de 16 ms (CLI-04).

## Démarrage et poids (LUM-112)

Mesures du 22 décembre 2026, avec le corpus 0.1.1.

### Web

Chrome, 4G simulée (9 Mbit/s, 165 ms), processeur ralenti quatre fois, fenêtre privée, première visite. Site servi en local, compressé comme chez Cloudflare. Un seul passage par version : à lire à une ou deux secondes près.

| Moment | Avant | Après |
| --- | --- | --- |
| Premier signe à l'écran | 7,0 s | 0,8 s |
| Introduction utilisable | 24,9 s | 8,1 s |
| Accueil, corpus prêt | 26,5 s | 20,8 s |
| Première question (Marc, niveau 1), introduction passée aussitôt | 46,7 s | 29,0 s |
| Accueil, deuxième visite | 4,5 s | 5,0 s |

Le premier chargement télécharge environ 9,2 Mo, corpus compris. Pendant une série, Chrome compte environ 55 Mo de mémoire pour la page (`measureUserAgentSpecificMemory`) ; la carte graphique n'y est pas.

Sans ralentissement, sur un ordinateur rapide :

| Écran | Avant | Après |
| --- | --- | --- |
| Première question, Marc | 3,9 s | 2,0 s |
| Première question, Genèse | 5,4 s | 3,7 s |
| Première question, Psaumes | 5,3 s | 3,8 s |
| Liste des livres | 3,1 s | 0,8 s |

**Objectif Web**, dans les mêmes conditions de 4G : un signe à l'écran en moins de 2 s, l'introduction en moins de 10 s, la première question en moins de 30 s. L'objectif est une proposition, à revoir à deux.

Ce qui a changé :

1. `web/index.html` affiche une page d'attente avant même Flutter.
2. L'introduction s'affiche pendant que le corpus se télécharge.
3. Le navigateur calcule lui-même la somme SHA-256 du corpus : la page ne se fige plus pendant 6 s.
4. `levelAnnotations` lit les versets du livre au lieu de ceux de toute la Bible. Sur les 398 niveaux du corpus 0.2.0, les réponses sont identiques, en 1,2 s au lieu de 15,8 s.

### Android

| Mesure | Résultat | Seuil du ticket |
| --- | --- | --- |
| APK optimisé, arm64 | 28,6 Mo | |
| Application installée | environ 55 Mo | 50 Mo : **dépassé** |
| Démarrage à froid, émulateur | 1,3 à 1,7 s (neuf essais, dont trois données effacées) | |
| Premier lancement après l'installation, émulateur | 4,6 s (un essai, ordinateur occupé) | |
| Mémoire pendant une série (Genèse), émulateur | 121 Mo (PSS, sans la carte graphique) | |
| Démarrage sur le POCO X5 5G | **à mesurer** | 1,5 s (3 s divisées par deux, Q6) |

**LUM-171** : la base passe de 26,2 à 18,1 Mo (6,2 à 5,8 Mo compressée), soit environ 8 Mo de moins une fois installée, dès que le prochain corpus sera embarqué. La voix (LUM-154) ajoute environ 12 Mo à l'APK arm64 : le seuil de 50 Mo reste donc à décider.

Les 55 Mo sont l'APK plus les 26 Mo de texte biblique que l'application décompresse au premier lancement. Pour repasser sous 50 Mo, première piste : sortir les symboles de débogage (`--split-debug-info`), avec la signature de LUM-105. Sinon, revoir le seuil.

L'émulateur (Pixel, Android 36, x86_64) tourne sur un ordinateur rapide : il montre l'ordre de grandeur, pas le résultat du téléphone.

Pour refaire la mesure sur le téléphone, branché en USB :

```bash
cd apps/mobile
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am force-stop org.godschildren.lumiere
adb shell am start -W -n org.godschildren.lumiere/.MainActivity   # TotalTime
adb shell dumpsys meminfo org.godschildren.lumiere                # TOTAL PSS, pendant une série
```
