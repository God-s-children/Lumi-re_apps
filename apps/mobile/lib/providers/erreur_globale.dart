import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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
/// Les rapports automatiques (Sentry, Q1) viendront avec LUM-107.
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
  };
  PlatformDispatcher.instance.onError = (erreur, pile) {
    debugPrint('Erreur non rattrapée : $erreur\n$pile');
    signaler(erreur);
    return true;
  };
}
