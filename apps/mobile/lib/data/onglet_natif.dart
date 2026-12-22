/// Hors du Web, l'application est seule sur sa base.
bool get plusieursOngletsPossibles => false;

/// Voir `onglet_web.dart` ; ici, toujours accordé.
void demanderOnglet(void Function(bool actif) change) => change(true);

/// Voir `onglet_web.dart`.
void prendreOnglet(void Function(bool actif) change) => change(true);

/// Voir `onglet_web.dart`.
void rechargerApplication() {}
