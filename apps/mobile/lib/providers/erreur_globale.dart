import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../crash/rapports_plantage.dart';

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
/// Chacune part aussi en rapport de plantage, si la personne le permet
/// (LUM-107).
void installerGestionErreurs(ProviderContainer conteneur, {bool web = kIsWeb}) {
  // Différé : une erreur levée pendant la construction d'un widget ne doit
  // pas modifier un fournisseur pendant cette même construction.
  void signaler(Object erreur, StackTrace? pile) => scheduleMicrotask(() {
    conteneur.read(erreurGlobaleProvider.notifier).signaler(erreur);
    unawaited(conteneur.read(rapportsPlantageProvider).envoyer(erreur, pile));
  });

  final precedent = FlutterError.onError;
  FlutterError.onError = (details) {
    precedent?.call(details);
    // Une erreur que Flutter marque « silencieuse » (une image qui ne se
    // charge pas, par exemple) n'est pas fatale : elle reste dans le journal
    // de débogage, mais ne remplace pas la page.
    if (details.silent) return;
    signaler(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (erreur, pile) {
    debugPrint('Erreur non rattrapée : $erreur\n$pile');
    signaler(erreur, pile);
    return true;
  };

  // Sur le Web, un bouton touché avec un lecteur d'écran passe par ici, et
  // le moteur l'appelle sans garde s'il est déjà dans notre zone : l'erreur
  // d'un tel bouton partait dans la console, sans page ni rapport (LUM-107).
  final repartiteur = PlatformDispatcher.instance;
  final action = repartiteur.onSemanticsActionEvent;
  if (web && action != null) {
    repartiteur.onSemanticsActionEvent = Zone.current.bindUnaryCallbackGuarded(
      action,
    );
  }
}

/// Lance l'application. Sur le Web, dans une zone qui rattrape les erreurs
/// des tâches asynchrones (LUM-113) : le moteur Web garde
/// `PlatformDispatcher.onError` sans jamais l'appeler. Sans cette zone, une
/// réponse qui ne s'enregistre pas ne le disait à personne.
///
/// [corps] doit tout contenir, de `ensureInitialized` à `runApp` : Flutter
/// demande la même zone pour les deux.
void lancerAvecGarde(Future<void> Function() corps, {bool web = kIsWeb}) {
  if (!web) {
    unawaited(corps());
    return;
  }
  runZonedGuarded(() => unawaited(corps()), (erreur, pile) {
    final relais = PlatformDispatcher.instance.onError;
    // Une erreur avant `installerGestionErreurs` : rien à afficher encore.
    if (relais == null || !relais(erreur, pile)) {
      debugPrint('Erreur au démarrage : $erreur\n$pile');
    }
  });
}
