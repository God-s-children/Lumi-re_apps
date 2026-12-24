# D19 — Connexion Google sur le Web

## Décision

Le chemin retenu pour le Web est la page `/connexion` servie **sans** les en-têtes COOP et COEP, en redirection, pas en fenêtre surgissante. Google renvoie vers `/connexion/retour`. C'est l'option (b) de LUM-140. On ne passe pas COOP en `same-origin-allow-popups` tant que cette page n'a pas été essayée sur le domaine réel.

Le vérificateur d'ID token est dans `apps/server/lib/auth/verificateur_google.dart`. Il contrôle la signature RS256, l'émetteur (`accounts.google.com` ou `https://accounts.google.com`), l'audience (le client Web) et l'expiration. Les tests signent avec une clé locale, dans `apps/server/test/auth/`.

Les clés de Google sont lues à l'adresse qu'il publie (`cles_google.dart`) et gardées le temps qu'il indique. Une clé inconnue fait relire la liste, une fois par minute au plus. Si Google ne répond pas, les clés déjà lues servent encore ; pour une clé qu'on n'a pas, l'API répond 503, car elle est peut-être nouvelle. Chaque lecture ratée est signalée. Bibliothèque : `dart_jsonwebtoken`.

## Le retour de Google

Le mode redirection de Google Identity Services envoie le jeton par une requête `POST`. Une page statique de Cloudflare Pages ne peut pas la lire. On demande donc le jeton par l'adresse de retour (`response_type=id_token`), ce qui garde le site statique (accord d'Elie224 le 24 décembre 2026, dans la PR #259). Trois conditions :

- un `state` et un `nonce` neufs à chaque connexion, vérifiés au retour ;
- le jeton retiré de l'adresse dès qu'il est lu ;
- un essai réussi sur un aperçu Cloudflare. D19 n'est pas validée avant : comme ce chemin n'ouvre aucune fenêtre, il ne devrait pas dépendre de COOP, mais c'est à prouver.

## Ce qui n'est pas fait

Le projet Google Cloud « Lumière », l'écran de consentement et les clients OAuth Android et Web ne sont pas créés. Aucun ID token réel n'a donc été obtenu, ni sur Android ni sur le Web. Le stockage Drift derrière COOP/COEP n'a pas été rejoué avec une vraie fenêtre Google. Cette décision décrit le chemin de code, pas une preuve sur un aperçu Cloudflare.
