import 'package:sentry/sentry.dart';

/// Réglages de Sentry pour l'API : tout rapport passe par [filtrerRapport].
void reglerSentry(SentryOptions options, String adresse) {
  options
    ..dsn = adresse
    ..sendDefaultPii = false
    ..maxBreadcrumbs = 0
    ..enablePrintBreadcrumbs = false
    ..beforeSend = (rapport, _) => filtrerRapport(rapport);
}

/// Ce qui part dans un rapport d'erreur de l'API (LUM-143), et rien d'autre.
///
/// Comme dans l'application (LUM-107), on recopie ce qui est permis dans un
/// rapport neuf : un champ que Sentry ajouterait demain ne partirait pas.
///
/// Jamais le message d'une erreur : celui de PostgreSQL peut citer une
/// valeur, comme une adresse électronique. Ni le nom de la machine, ni la
/// requête.
SentryEvent filtrerRapport(SentryEvent rapport) => SentryEvent(
  eventId: rapport.eventId,
  timestamp: rapport.timestamp,
  platform: rapport.platform,
  level: rapport.level,
  release: rapport.release,
  environment: rapport.environment,
  sdk: rapport.sdk,
  // Les bibliothèques chargées : sans elles, la pile d'un programme compilé
  // ne se relit pas.
  debugMeta: rapport.debugMeta,
  exceptions: [
    for (final e in rapport.exceptions ?? const <SentryException>[])
      SentryException(
        type: e.type,
        value: null,
        module: e.module,
        stackTrace: _pile(e.stackTrace),
      ),
  ],
);

/// L'endroit du code, sans la valeur des variables ni la ligne citée.
SentryStackTrace? _pile(SentryStackTrace? pile) => pile == null
    ? null
    : SentryStackTrace(
        // Ces deux champs servent à relire la pile d'un programme compilé.
        // ignore: invalid_use_of_internal_member
        baseAddr: pile.baseAddr,
        // ignore: invalid_use_of_internal_member
        buildId: pile.buildId,
        frames: [
          for (final f in pile.frames)
            SentryStackFrame(
              absPath: f.absPath,
              fileName: f.fileName,
              function: f.function,
              module: f.module,
              package: f.package,
              lineNo: f.lineNo,
              colNo: f.colNo,
              inApp: f.inApp,
              native: f.native,
              platform: f.platform,
              imageAddr: f.imageAddr,
              symbolAddr: f.symbolAddr,
              instructionAddr: f.instructionAddr,
            ),
        ],
      );
