/// Configuration lue dans l'environnement. Aucun secret n'est écrit dans
/// le code (LUM-143).
class ConfigServeur {
  const ConfigServeur({
    required this.databaseUrl,
    required this.googleWebClientId,
    required this.jwtSecret,
    required this.origineAutorisee,
    required this.dsnSentry,
    required this.version,
    required this.secretComptes,
    this.dossierSuppressions = '',
  });

  factory ConfigServeur.depuisEnvironnement(Map<String, String> env) {
    String exigee(String cle) {
      final valeur = env[cle];
      if (valeur == null || valeur.isEmpty) {
        throw StateError('Variable d\'environnement absente : $cle');
      }
      return valeur;
    }

    return ConfigServeur(
      databaseUrl: exigee('DATABASE_URL'),
      googleWebClientId: exigee('GOOGLE_WEB_CLIENT_ID'),
      jwtSecret: exigee('JWT_SECRET'),
      origineAutorisee: exigee('ALLOWED_ORIGIN'),
      dsnSentry: env['SENTRY_DSN'] ?? '',
      version: env['LUMIERE_VERSION'] ?? '0.1.0',
      secretComptes: exigee('SECRET_COMPTES'),
      dossierSuppressions: env['DOSSIER_SUPPRESSIONS'] ?? '',
    );
  }

  final String databaseUrl;
  final String googleWebClientId;
  final String jwtSecret;
  final String origineAutorisee;
  final String dsnSentry;
  final String version;

  /// Sert à calculer l'identifiant des comptes : ne change jamais.
  final String secretComptes;

  /// Où noter les comptes supprimés. Vide : ils ne sont pas notés.
  final String dossierSuppressions;
}
