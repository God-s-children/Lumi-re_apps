import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../crash/filtre_sentry.dart';
import '../preferences/preferences.dart';

part 'erreur_globale.g.dart';

/// Dernière erreur non rattrapée, ou `null` si tout va bien (LUM-090).
///
/// Tant qu'elle n'est pas `null`, l'application affiche l'écran
/// « Un problème est survenu » à la place de la page courante.
@Riverpod(keepAlive: true)
class ErreurGlobale extends _$ErreurGlobale {
  @override
  Object? build() => null;

  void signaler(Object erreur) => state = erreur;

  void effacer() => state = null;
}

/// Branche les erreurs de Flutter et celles des tâches asynchrones sur
/// [erreurGlobaleProvider]. À appeler une fois, dans `main()`.
///
/// Les rapports (LUM-107) passent par `filtrerAvantEnvoi`. Rien n'est
/// envoyé sans `--dart-define=SENTRY_DSN`, ni si le réglage est coupé.
void installerGestionErreurs(ProviderContainer conteneur) {
  // Différé : une erreur levée pendant la construction d'un widget ne doit
  // pas modifier un fournisseur pendant cette même construction.
  void signaler(Object erreur) => scheduleMicrotask(
    () => conteneur.read(erreurGlobaleProvider.notifier).signaler(erreur),
  );

  final precedent = FlutterError.onError;
  FlutterError.onError = (details) {
    precedent?.call(details);
    // Une erreur que Flutter marque « silencieuse » (une image qui ne se
    // charge pas, par exemple) n'est pas fatale : elle reste dans le journal
    // de débogage, mais ne remplace pas la page.
    if (details.silent) return;
    signaler(details.exception);
    _rapport(conteneur, details.exception);
  };
  PlatformDispatcher.instance.onError = (erreur, pile) {
    debugPrint('Erreur non rattrapée : $erreur\n$pile');
    signaler(erreur);
    _rapport(conteneur, erreur);
    return true;
  };
}

void _rapport(ProviderContainer conteneur, Object erreur) {
  final prefs = conteneur.read(preferencesProvider);
  EnvoyeurRapports(
    actif: prefs?.rapports ?? true,
    dsn: const String.fromEnvironment('SENTRY_DSN'),
  ).envoyer({'message': erreur.runtimeType.toString()});
}
