import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../calcul/executeur.dart';

part 'calcul.g.dart';

/// Nombre de calculs lourds en cours (construction d'une série, projection
/// du journal). Tenu à jour par l'[executeurProvider].
@Riverpod(keepAlive: true)
class CalculsEnCours extends _$CalculsEnCours {
  @override
  int build() => 0;

  void debut() => state++;

  void fin() => state--;
}

/// Vrai pendant un calcul lourd : l'interface montre alors qu'elle
/// travaille (LUM-093).
@riverpod
bool calculEnCours(Ref ref) => ref.watch(calculsEnCoursProvider) > 0;

/// L'exécuteur des calculs lourds (LUM-093, CLI-04) : un autre isolat sur
/// Android, par étapes sur le Web. Chaque calcul est compté dans
/// [calculsEnCoursProvider].
@Riverpod(keepAlive: true)
Executeur executeur(Ref ref) {
  final suivi = ref.read(calculsEnCoursProvider.notifier);
  return ExecuteurSuivi(
    executeurDeLaPlateforme(),
    debut: suivi.debut,
    fin: suivi.fin,
  );
}
