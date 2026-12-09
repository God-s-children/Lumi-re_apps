# Installer un poste de développement

Procédure du ticket **LUM-007**. Elle doit donner **exactement la même version de Flutter** sur les deux postes et dans l'intégration continue. Cette version est figée dans le fichier `.fvmrc` à la racine du dépôt (créé par LUM-004).

Temps estimé : 1 à 2 heures, surtout pour Android Studio.

## 1. Outils de base

| Outil | Windows | macOS / Linux |
| --- | --- | --- |
| Git | `winget install Git.Git` | déjà présent, ou `brew install git` / `apt install git` |
| Google Chrome | `winget install Google.Chrome` | site de Google |
| VS Code | `winget install Microsoft.VisualStudioCode` | site de Microsoft |
| SQLite en ligne de commande | `winget install SQLite.SQLite` | `brew install sqlite` / `apt install sqlite3` |
| DB Browser for SQLite (facultatif) | `winget install DBBrowserForSQLite.DBBrowserForSQLite` | site du projet |

Dans VS Code, installer les extensions **Dart** et **Flutter** (éditeur Dart-Code).

## 2. Android Studio et le SDK Android

1. Installer Android Studio (`winget install Google.AndroidStudio` sur Windows).
2. Au premier lancement, laisser l'assistant installer le **SDK Android**, les **Platform Tools** et un **émulateur**.
3. Dans *SDK Manager → SDK Tools*, cocher **Android SDK Command-line Tools**.
4. Dans *Device Manager*, créer un émulateur récent (par exemple un Pixel avec la dernière version stable d'Android).
5. Le JDK fourni avec Android Studio suffit : ne pas en installer un autre, sauf si `flutter doctor` le demande.

## 3. Flutter, via FVM

FVM (*Flutter Version Management*) installe la version de Flutter fixée par le projet.

```bash
# Windows (PowerShell) : installer Dart, puis FVM
winget install Dart.Dart-SDK
dart pub global activate fvm
# macOS / Linux
brew tap leoafarias/fvm && brew install fvm
```

Ajouter ensuite le dossier des exécutables globaux de Dart au `PATH` si FVM le demande (sous Windows : `%LOCALAPPDATA%\Pub\Cache\bin`).

Puis, à la racine du dépôt cloné :

```bash
fvm install            # installe la version écrite dans .fvmrc
fvm flutter --version  # doit afficher la même version sur les deux postes
fvm flutter config --enable-web
fvm flutter doctor --android-licenses   # accepter les licences Android
fvm flutter doctor -v
```

Dans VS Code, le dossier `.fvm/` est détecté automatiquement. Sinon, régler `dart.flutterSdkPath` sur `.fvm/flutter_sdk`.

**Règle** : on utilise toujours `fvm flutter …` et `fvm dart …`, jamais un Flutter installé ailleurs sur le poste.

## 4. Récupérer le projet

```bash
git clone https://github.com/God-s-children/Lumi-re_apps.git
cd Lumi-re_apps
fvm install
fvm flutter pub get
```

**Après chaque `git pull` ou changement de branche**, relancer `fvm flutter pub get` à la racine : les tickets ajoutent des dépendances (`unorm_dart`, `yaml`, `crypto`…), et sans cette commande les tests échouent à la compilation.

## 5. Vérifier

- [ ] `fvm flutter doctor -v` ne signale aucune erreur (une alerte sur Visual Studio, Xcode ou Linux toolchain peut être ignorée : ces cibles ne sont pas utilisées).
- [ ] `fvm flutter --version` affiche la même version sur les deux postes.
- [ ] Les tests passent : `fvm dart test` dans `packages/domain` et dans `packages/corpus_tools`, puis `fvm dart test -p chrome test/text/` dans `packages/domain` (il faut Chrome).
- [ ] `fvm flutter analyze` à la racine affiche « No issues found! ». Une simple remarque (`info`) fait échouer l'intégration continue.
- [ ] `fvm flutter run -d chrome` lance l'application dans Chrome (une fois LUM-090 terminé).
- [ ] `fvm flutter run` lance l'application sur l'émulateur Android (une fois LUM-090 terminé).

Joindre la sortie de `fvm flutter doctor -v` de chaque poste au ticket LUM-007 (#9).

## 6. Problèmes connus sous Windows

Rencontrés lors de l'installation du poste d'Elie224 (4 décembre 2026) :

| Symptôme | Cause | Solution |
| --- | --- | --- |
| `flutter` ou `dart` affiche « Unable to update Dart SDK » et « engine.stamp introuvable » | Un ancien Flutter, installé dans un dossier synchronisé par OneDrive, est cassé et reste dans le PATH | Retirer son dossier `…\flutter\bin` du PATH utilisateur **et** du PATH système (PowerShell administrateur). Utiliser `fvm flutter`. |
| `fvm global stable` : « Requires administrator privileges » | FVM crée un lien symbolique | Activer le **mode développeur** de Windows (`start ms-settings:developers`), puis relancer. |
| FVM : « your configured "flutter" path is incorrect » | La commande `flutter` du PATH n'est pas celle de FVM | Ajouter `%USERPROFILE%\fvm\default\bin` au PATH utilisateur et retirer l'ancien Flutter du PATH système. |
| « JAVA_HOME is not set » ; `sdkmanager` échoue | Java n'est pas trouvé | Utiliser le JDK installé avec Android Studio (par exemple `C:\Program Files\Android\openjdk\jdk-21.x` ou `…\Android Studio\jbr`) : définir `JAVA_HOME`, puis `fvm flutter config --jdk-dir="<chemin>"`. |
| Doctor : « Flutter requires Android SDK 36 and the Android BuildTools 28.0.3 » | Paquets Android manquants | `& "$env:LOCALAPPDATA\Android\sdk\cmdline-tools\latest\bin\sdkmanager.bat" "platforms;android-36" "build-tools;28.0.3" "platform-tools"`, puis `fvm flutter doctor --android-licenses`. |
| `fvm` introuvable juste après l'installation | La fenêtre PowerShell garde l'ancien PATH | Ouvrir un nouveau PowerShell, ou recharger : `$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")`. |
| `dart run build_runner build` reste bloqué sans rien afficher (Git Bash) | La commande attend sur l'entrée standard | Ajouter `< /dev/null` à la fin de la commande. |
| `sdkmanager` : « Package … not found » et « deprecated » | Les « command-line tools » récents remplacent `sdkmanager` par `android sdk` | `android.exe --sdk="$env:LOCALAPPDATA\Android\Sdk" sdk install platforms/android-36 build-tools/36.0.0 emulator` (noms avec `/` au lieu de `;`). Les licences n'ont plus besoin d'être acceptées à part. |

Sans Chocolatey, FVM s'installe depuis l'archive `windows-x64` des [versions publiées](https://github.com/btwld/fvm/releases), décompressée dans `%USERPROFILE%\fvm`, dossier à ajouter au PATH.

## 7. Pour le jalon J5 seulement

Installer **Docker Desktop** (Windows, macOS) ou **Docker Engine** (Linux) pour lancer PostgreSQL et l'API en local (LUM-142). Rien d'autre n'est nécessaire avant J5.
