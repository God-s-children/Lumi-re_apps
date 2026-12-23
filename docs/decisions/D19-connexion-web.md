# D19 — Connexion Google sur le Web

## Décision

Le chemin retenu pour le Web est la page `/connexion` servie **sans** les en-têtes COOP et COEP, en redirection, pas en fenêtre surgissante. Google renvoie vers `/connexion/retour`. C'est l'option (b) de LUM-140. On ne passe pas COOP en `same-origin-allow-popups` tant que cette page n'a pas été essayée sur le domaine réel.

Le vérificateur d'ID token est dans `apps/server/lib/auth/verificateur_google.dart`. Il contrôle la signature RS256, l'émetteur (`accounts.google.com` ou `https://accounts.google.com`), l'audience (le client Web) et l'expiration. Les tests signent avec une clé locale, dans `apps/server/test/auth/`.

Les clés de Google sont lues à l'adresse qu'il publie (`cles_google.dart`) et gardées le temps qu'il indique. Une clé inconnue fait relire la liste, une fois par minute au plus. Si Google ne répond pas, les clés déjà lues servent encore ; sans aucune clé, l'API répond 503. Bibliothèque : `dart_jsonwebtoken`.

## Point à trancher avant d'écrire la page

Le mode redirection de Google Identity Services envoie le jeton par une requête `POST`. Une page statique de Cloudflare Pages ne peut pas la lire. Deux chemins possibles : que l'API reçoive ce `POST`, ou demander le jeton par l'adresse de retour (`response_type=id_token`), avec un `nonce` vérifié. Le second garde le site statique. Comme il n'ouvre aucune fenêtre, il ne devrait pas dépendre de COOP : à prouver sur un aperçu.

## Ce qui n'est pas fait

Le projet Google Cloud « Lumière », l'écran de consentement et les clients OAuth Android et Web ne sont pas créés. Aucun ID token réel n'a donc été obtenu, ni sur Android ni sur le Web. Le stockage Drift derrière COOP/COEP n'a pas été rejoué avec une vraie fenêtre Google. Cette décision décrit le chemin de code, pas une preuve sur un aperçu Cloudflare.
