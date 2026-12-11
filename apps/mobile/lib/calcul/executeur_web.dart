import 'executeur.dart';

Executeur creerExecuteur() => const _ExecuteurWeb();

class _ExecuteurWeb implements Executeur {
  const _ExecuteurWeb();

  @override
  Future<R> executer<Q, R>(Calcul<Q, R> calcul, Q argument) async {
    await rendreLaMain();
    return calcul(argument);
  }

  @override
  bool get partageLeFil => true;
}
