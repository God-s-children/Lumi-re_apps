import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/onglet.dart' as navigateur;
import 'erreur_globale.dart';

/// Ce que le navigateur sait faire des onglets ; remplacé dans les tests.
class PortOnglet {
  const PortOnglet();

  bool get plusieursPossibles => navigateur.plusieursOngletsPossibles;
  void demander(void Function(bool actif) change) =>
      navigateur.demanderOnglet(change);
  void prendre(void Function(bool actif) change) =>
      navigateur.prendreOnglet(change);
  void recharger() => navigateur.rechargerApplication();
}

final portOngletProvider = Provider<PortOnglet>((ref) => const PortOnglet());

/// Vrai si cet onglet est celui où l'on joue (LUM-113), faux si Lumière est
/// ouverte dans un autre, `null` tant que le navigateur n'a pas répondu.
///
/// Chaque onglet garde l'état du journal en mémoire (PERF-01) : à deux, ils
/// s'ignoreraient, ouvriraient deux séries du même niveau et montreraient
/// une progression périmée. Rien ne serait perdu, mais tout se mélangerait.
class OngletActif extends Notifier<bool?> {
  @override
  bool? build() {
    final port = ref.watch(portOngletProvider);
    if (!port.plusieursPossibles) return true;
    port.demander(_change);
    return null;
  }

  /// « Continuer ici » : l'autre onglet affichera le message à son tour.
  void prendre() => ref.read(portOngletProvider).prendre(_change);

  void _change(bool actif) {
    if (!ref.mounted) return;
    // La base se rouvre : une erreur survenue pendant sa fermeture n'a plus
    // de sens.
    if (actif && state == false) {
      ref.read(erreurGlobaleProvider.notifier).effacer();
    }
    state = actif;
  }
}

final ongletActifProvider = NotifierProvider<OngletActif, bool?>(
  OngletActif.new,
);
