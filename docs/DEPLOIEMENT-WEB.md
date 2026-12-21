# Déploiement Web (LUM-103)

Le site est construit par GitHub Actions (`.github/workflows/deploiement-web.yml`) et publié sur **Cloudflare Pages** (décision D16, section 5.2 de `Lumiere-Tickets.md`).

| Événement | Où le site est publié |
| --- | --- |
| Pull request | `https://pr-<numéro>.<projet>.pages.dev` (adresse mise en commentaire de la PR) |
| Fusion dans `main` | `https://main.<projet>.pages.dev` |
| Tag `v*` | Production : `https://<projet>.pages.dev`, puis le nom de domaine (LUM-108) |

Tant que les deux secrets ci-dessous n'existent pas, le workflow ne fait rien et ne met aucune pull request en échec.

## Mise en place, une seule fois

À faire par un propriétaire de l'organisation GitHub. Aucun accès de Cloudflare au dépôt n'est nécessaire : c'est GitHub Actions qui envoie les fichiers.

1. **Compte Cloudflare** : en créer un (gratuit) et noter l'**identifiant de compte** (page d'accueil du tableau de bord, colonne de droite).
2. **Projet Pages** : *Workers & Pages* → *Create* → *Pages* → *Upload assets* (« Direct Upload »), nom `lumiere`.
   - Si `lumiere.pages.dev` est déjà pris, Cloudflare ajoute un suffixe au sous-domaine ; le nom du projet reste `lumiere`.
   - **Branche de production : `production`** (*Settings* → *Builds & deployments* → *Production branch*). Seul un tag `v*` publie sur cette branche ; `main` et les pull requests restent des aperçus.
3. **Jeton d'API** : *My Profile* → *API Tokens* → *Create Token* → *Custom token*, avec la seule permission **Account → Cloudflare Pages → Edit**, limitée à ce compte.
4. **Secrets GitHub** (dépôt → *Settings* → *Secrets and variables* → *Actions*) :
   - `CLOUDFLARE_API_TOKEN` : le jeton ;
   - `CLOUDFLARE_ACCOUNT_ID` : l'identifiant de compte.
   - Si le projet ne s'appelle pas `lumiere` : variable (onglet *Variables*) `CLOUDFLARE_PAGES_PROJECT`.
5. Relancer le workflow « Déploiement Web » sur une pull request : son dernier commentaire donne l'adresse de l'aperçu.

## Ce que contient le site

- `flutter build web --release --wasm --no-web-resources-cdn` : WebAssembly, avec repli automatique sur JavaScript. Le moteur de rendu est servi par le site lui-même : aucune requête ne part vers un CDN.
- `apps/mobile/web/_headers` : `Cross-Origin-Opener-Policy: same-origin` et `Cross-Origin-Embedder-Policy: require-corp`. La page est alors isolée, et Drift range ses bases dans **OPFS** au lieu d'IndexedDB.
- `apps/mobile/web/_redirects` : une adresse profonde (`/livre/Mark`) rend `index.html`. Cloudflare Pages le fait déjà de lui-même pour un site sans page `404.html`, et peut signaler cette règle comme redondante dans son journal de déploiement : c'est sans effet.
- Sur les aperçus seulement, l'écran **Paramètres** affiche le stockage choisi par Drift (`LUMIERE_DIAGNOSTIC`).

## Ce que le workflow vérifie après chaque publication

- les en-têtes COOP et COEP sur `/` ;
- `/livre/Mark` répond 200, en HTML, avec COEP ;
- `main.dart.wasm` est servi en `application/wasm` ;
- aucun fichier de plus de 25 Mio (limite de Cloudflare Pages). Le corpus est servi **compressé en gzip** (`assets/corpus/corpus.sqlite.gz`, environ 6 Mio pour 25 Mio de base) et décompressé par le navigateur (`DecompressionStream`) ; `corpus_tools build` échoue si ce fichier compressé dépasse 25 Mio. Si le serveur envoie le fichier avec `Content-Encoding: gzip`, le navigateur le décompresse lui-même : l'application le reconnaît (il commence alors par l'en-tête SQLite) et ne le décompresse pas une seconde fois.

## Vérifier en local

```
cd apps/mobile
flutter build web --release --wasm --no-web-resources-cdn
```

puis servir `build/web` avec les deux en-têtes (`npx wrangler pages dev build/web` les lit dans `_headers`). Dans la console du navigateur, `crossOriginIsolated` doit valoir `true`.

## Tests manuels à consigner dans le ticket

- Chrome sur Android : ouvrir l'aperçu, jouer une série, recharger `/livre/Mark`, vérifier « OPFS » dans Paramètres.
- Safari sur iPhone : mêmes gestes.
