# Maintenance

L'adresse de support sera `contact@<domaine>` quand le domaine de LUM-108 sera acheté. Elle n'existe pas encore : aucun domaine n'a été acheté, et ce document ne prétend pas le contraire. En attendant, les demandes passent par les issues GitHub du dépôt. La page À propos cite la politique de confidentialité. La fiche Google Play citera la même adresse au moment de la publication.

## Nouvelle version du corpus

1. Modifier les sources ou les annotations, puis `data/VERSION`.
2. Depuis `packages/corpus_tools` : `dart run corpus_tools build --check`. Le second passage doit produire le même SHA-256, et le fichier doit rester sous 25 Mio.
3. Depuis la racine : `dart run tool/embarquer_corpus.dart`.
4. Lancer les tests du paquet `domain` et de `corpus_tools`.
5. Noter la version, la taille et le SHA-256 dans `docs/PASSATION.md`.

## Correction d'annotation

1. Corriger le YAML du livre dans `data/annotations/`.
2. `dart run corpus_tools annotations check --livre <CODE>`.
3. Reprendre la procédure de nouvelle version du corpus. Le statut du livre ne passe à terminé que lorsque la seconde relecture, par quelqu'un d'autre que l'auteur, est faite.

## Nouvel encouragement

1. Ajouter le message dans la banque, avec un relecteur différent de l'auteur.
2. `dart run corpus_tools encouragements check`.
3. Reconstruire le corpus : les encouragements y sont embarqués.

## Avis Google Play

Une fois l'application publiée : une fois par mois, ouvrir la Play Console, lire les avis nouveaux, et noter dans la passation ceux qui demandent une correction. Tant que l'application n'est pas publiée, cette case ne peut pas être cochée.
