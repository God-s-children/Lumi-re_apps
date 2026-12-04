# Licence du texte biblique : Louis Segond 1910 (fraLSG)

Fiche établie pour le ticket **LUM-001**. Elle prouve que le texte utilisé par Lumière est libre de droits.

| Élément | Valeur |
| --- | --- |
| Édition | Louis Segond 1910 (*The Holy Bible in French, Louis Segond version of 1910*) |
| Identifiant eBible.org | `fraLSG` (abréviation F10) |
| Langue | Français (`fra`) |
| Traducteur | Louis Segond ; première édition complète publiée en 1910 |
| Statut juridique | **Domaine public.** Mention de l'éditeur numérique : « This Bible is in the Public Domain. It is not copyrighted. » En français : « Cette Bible est dans le domaine public. » |
| Conditions d'utilisation | Aucune : la page ne demande ni attribution, ni restriction sur les modifications. |
| Page de présentation | https://ebible.org/details.php?id=fraLSG |
| Page de copyright | https://ebible.org/fraLSG/copyright.htm |
| Archive utilisée | https://eBible.org/Scriptures/fraLSG_usfm.zip (format USFM) |
| Date des fichiers indiquée par eBible.org | 30 octobre 2026 (« Last updated 2026-10-30 ») |
| Date de consultation | 4 décembre 2026 |
| Somme de contrôle SHA-256 de l'archive | `64c4fe2a84d92f958deb0d1add4247d126a21c8a51e5b3058338f661a42d4900` (`fraLSG_usfm.zip`, 3 474 538 octets, téléchargée le 4 décembre 2026 par LUM-010) |
| Copie figée dans le dépôt | `data/source/fraLSG/usfm/` : 70 fichiers (66 livres `.usfm` et 4 annexes d'eBible.org : `copr.htm`, `keys.asc`, `signature.txt.asc`, `latin.css`). Sommes SHA-256 de chaque fichier dans `data/source/fraLSG/SHA256SUMS` |

## Ce qu'il faut afficher dans l'application (pour LUM-102)

Aucune mention n'est exigée. Par transparence, l'écran « À propos » affiche :

> Bible Louis Segond 1910, domaine public. Texte numérique : eBible.org. Canon protestant de 66 livres.

## Points de vigilance

- eBible.org met parfois ses fichiers à jour (corrections de coquilles). Lumière **fige** une copie dans le dépôt (LUM-010) : une mise à jour chez eBible.org ne change rien sans action volontaire, et toute nouvelle version passe par une nouvelle somme de contrôle.
- Le domaine public couvre le texte de 1910. Les titres de section, notes et introductions de l'archive ne sont pas utilisés (LUM-011 les ignore).

## Preuves

Le relevé des deux pages, daté, est dans `docs/preuves/fraLSG.md`, avec leurs captures d'écran du 4 décembre 2026 : `docs/preuves/fraLSG-details.png` et `docs/preuves/fraLSG-copyright.png`.

## Vérifier ou remplacer la copie figée (LUM-010)

- **Vérifier** : `dart test packages/corpus_tools` (test `source_integrity_test.dart`), ou, depuis `data/source/fraLSG/` : `sha256sum -c SHA256SUMS`.
- **Remplacer** (uniquement par un ticket dédié) : télécharger l'archive ci-dessus dans `data/source/fraLSG/fraLSG_usfm.zip` (ignorée par Git), la décompresser dans `usfm/` à la place de l'ancien contenu, régénérer `SHA256SUMS` avec `find usfm -type f | LC_ALL=C sort | xargs sha256sum > SHA256SUMS`, puis mettre à jour ce tableau (date d'eBible.org, empreinte de l'archive).
- Les fichiers de `usfm/` sont gardés octet pour octet (`-text` dans `.gitattributes`) : ne pas les ouvrir et les réenregistrer avec un éditeur.
