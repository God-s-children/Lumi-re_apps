# Q6 · Appareils de référence pour les mesures de performance

- **Statut** : Décidé (5 décembre 2026, Djo145)
- **Tickets concernés** : LUM-053, LUM-093, LUM-112
- **Source** : feuille de route, section 21 ; ticket LUM-003

## Décision
**Android** : le **Xiaomi POCO X5 5G** de Djo145 (Snapdragon 695, 6 ou 8 Go de RAM selon la version), le seul téléphone Android disponible dans l'équipe. C'est un téléphone de milieu de gamme, plus rapide que le téléphone d'entrée de gamme visé (2 à 3 Go de RAM, Android 10 ou plus récent). Pour ne pas obtenir des mesures trop optimistes, **les seuils y sont divisés par deux** : 25 ms par question et 150 ms par série au lieu de 50 et 300 (GEN-10), démarrage en moins de 1,5 seconde au lieu de 3 (LUM-112). Si un téléphone d'entrée de gamme devient disponible, il remplace le POCO X5 5G et les seuils d'origine s'appliquent.

**Web** : Chrome à jour sur un ordinateur portable ordinaire (4 à 8 Go de RAM), avec les seuils d'origine.

## Options écartées
- Mesurer sur le POCO X5 5G avec les seuils d'origine : les mesures seraient trop optimistes pour une partie du public visé.
- Un émulateur Android limité à 2 Go de RAM : sa vitesse dépend du processeur de l'ordinateur, pas de celui d'un vrai téléphone.
