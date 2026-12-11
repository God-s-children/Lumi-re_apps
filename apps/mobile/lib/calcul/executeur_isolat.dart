import 'dart:isolate';

import 'executeur.dart';

Executeur creerExecuteur() => const _ExecuteurIsolat();

class _ExecuteurIsolat implements Executeur {
  const _ExecuteurIsolat();

  @override
  Future<R> executer<Q, R>(Calcul<Q, R> calcul, Q argument) =>
      _lancer(calcul, argument);

  @override
  bool get partageLeFil => false;
}

/// Fonction à part : la fermeture envoyée à l'isolat ne capture ainsi que
/// [calcul] et [argument], rien de l'appelant.
Future<R> _lancer<Q, R>(Calcul<Q, R> calcul, Q argument) =>
    Isolate.run(() => calcul(argument), debugName: 'calcul Lumière');
