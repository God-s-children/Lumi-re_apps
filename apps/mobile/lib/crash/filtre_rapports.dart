import 'package:sentry/sentry.dart';

/// Ce qui part dans un rapport de plantage (LUM-107), et rien d'autre.
///
/// On recopie ce qui est permis dans un rapport neuf, au lieu d'effacer ce
/// qui est interdit : un champ que Sentry ajouterait demain ne partirait pas.
///
/// Permis : le type de l'erreur et l'endroit du code, la version, le
/// système, le navigateur et la taille de l'écran.
///
/// Jamais : le message de l'erreur. Il peut citer une réponse saisie, ou une
/// ligne du journal (une erreur de base de données recopie sa requête et ses
/// valeurs). Ni l'adresse de la page, l'adresse IP, l'identifiant de profil,
/// le nom de l'appareil, la langue ou le fuseau horaire.
SentryEvent filtrerRapport(SentryEvent rapport) {
  final appareil = rapport.contexts.device;
  final systeme = rapport.contexts.operatingSystem;
  // Sentry reconnaît le navigateur à cet en-tête.
  final navigateur = rapport.request?.headers['User-Agent'];
  return SentryEvent(
    eventId: rapport.eventId,
    timestamp: rapport.timestamp,
    platform: rapport.platform,
    level: rapport.level,
    release: rapport.release,
    environment: rapport.environment,
    sdk: rapport.sdk,
    exceptions: [
      for (final e in rapport.exceptions ?? const <SentryException>[])
        SentryException(
          type: e.type,
          value: null,
          module: e.module,
          stackTrace: _pile(e.stackTrace),
          mechanism: switch (e.mechanism) {
            null => null,
            final m => Mechanism(type: m.type, handled: m.handled),
          },
        ),
    ],
    // Les bibliothèques chargées : sans elles, la pile d'une version
    // Android publiée ne se relit pas.
    debugMeta: rapport.debugMeta,
    request: navigateur == null
        ? null
        : SentryRequest(headers: {'User-Agent': navigateur}),
    contexts: Contexts(
      operatingSystem: systeme == null
          ? null
          : SentryOperatingSystem(
              name: systeme.name,
              version: systeme.version,
              build: systeme.build,
              rawDescription: systeme.rawDescription,
            ),
      device: appareil == null
          ? null
          : SentryDevice(
              memorySize: appareil.memorySize,
              processorCount: appareil.processorCount,
              screenWidthPixels: appareil.screenWidthPixels,
              screenHeightPixels: appareil.screenHeightPixels,
              screenDensity: appareil.screenDensity,
            ),
      runtimes: [
        for (final r in rapport.contexts.runtimes)
          SentryRuntime(name: r.name, version: r.version),
      ],
    ),
  );
}

/// La pile d'appels : l'endroit du code, sans la valeur des variables.
SentryStackTrace? _pile(SentryStackTrace? pile) => pile == null
    ? null
    : SentryStackTrace(
        // Ces deux champs servent à relire une pile Android publiée.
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
