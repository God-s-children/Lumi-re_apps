import 'dart:async';

import 'executeur_isolat.dart'
    if (dart.library.js_interop) 'executeur_web.dart'
    as plateforme;

/// Un calcul : une fonction **de premier niveau ou statique** et son
/// argument, comme pour `compute`. Sur Android, les deux sont envoyés à un
/// autre isolat : l'argument et le résultat ne doivent contenir que des
/// données (pas de base ouverte, pas de `Ref`, pas de widget).
typedef Calcul<Q, R> = FutureOr<R> Function(Q argument);

/// Fait les calculs lourds sans geler l'écran (LUM-093, CLI-04).
abstract interface class Executeur {
  /// Lance [calcul] sur [argument] et rend son résultat.
  Future<R> executer<Q, R>(Calcul<Q, R> calcul, Q argument);

  /// Vrai si le calcul tourne dans le fil d'interface (Web) : un calcul
  /// long doit alors rendre la main de lui-même, par étapes.
  bool get partageLeFil;
}

/// L'exécuteur de la plateforme :
/// - Android : `Isolate.run`, le calcul tourne dans un autre isolat ;
/// - Web : pas d'isolat. Le calcul attend le prochain tour de la boucle
///   d'événements, pour que l'écran de chargement s'affiche d'abord, puis
///   tourne dans le fil d'interface.
Executeur executeurDeLaPlateforme() => plateforme.creerExecuteur();

/// Calcule sur place, tout de suite. Pour les tests, et pour les appels
/// qui n'ont pas besoin de quitter le fil d'interface.
class ExecuteurDirect implements Executeur {
  const ExecuteurDirect();

  @override
  Future<R> executer<Q, R>(Calcul<Q, R> calcul, Q argument) async =>
      calcul(argument);

  @override
  bool get partageLeFil => false;
}

/// Un [Executeur] qui prévient au début et à la fin de chaque calcul : il
/// alimente l'état de chargement (`calculEnCoursProvider`).
class ExecuteurSuivi implements Executeur {
  const ExecuteurSuivi(this._base, {required this.debut, required this.fin});

  final Executeur _base;
  final void Function() debut;
  final void Function() fin;

  @override
  Future<R> executer<Q, R>(Calcul<Q, R> calcul, Q argument) async {
    debut();
    try {
      return await _base.executer(calcul, argument);
    } finally {
      fin();
    }
  }

  @override
  bool get partageLeFil => _base.partageLeFil;
}

/// Rend la main à la boucle d'événements : l'interface peut dessiner une
/// image et traiter un geste avant la suite du calcul.
Future<void> rendreLaMain() => Future<void>.delayed(Duration.zero);
