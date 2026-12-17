/// Prépare un rapport de plantage avant envoi (LUM-107).
///
/// Le DSN Sentry n'est jamais écrit ici. L'initialisation n'a lieu que si
/// `--dart-define=SENTRY_DSN=…` est fourni au lancement. Sans cette valeur,
/// [EnvoyeurRapports] ne contacte personne.
Map<String, Object?>? filtrerAvantEnvoi(Map<String, Object?> rapport) {
  final copie = _sansChampsInterdits(rapport);
  final utilisateur = copie['user'];
  if (utilisateur is Map) {
    utilisateur.remove('id');
    utilisateur.remove('email');
    utilisateur.remove('ip_address');
    utilisateur.remove('username');
  }
  copie.remove('request');
  final extra = copie['extra'];
  if (extra is Map) {
    extra.remove('profileId');
    extra.remove('saisie');
    extra.remove('journal');
  }
  return copie;
}

Map<String, Object?> _sansChampsInterdits(Map<String, Object?> source) => {
  for (final entree in source.entries)
    entree.key: entree.value is Map<String, Object?>
        ? Map<String, Object?>.from(entree.value as Map<String, Object?>)
        : entree.value,
};

/// N'envoie rien quand les rapports sont désactivés, ou quand aucun DSN
/// n'est configuré.
class EnvoyeurRapports {
  EnvoyeurRapports({required this.actif, required this.dsn});

  bool actif;
  final String dsn;
  final envois = <Map<String, Object?>>[];

  void envoyer(Map<String, Object?> rapport) {
    if (!actif || dsn.isEmpty) return;
    final filtre = filtrerAvantEnvoi(rapport);
    if (filtre != null) envois.add(filtre);
  }
}
