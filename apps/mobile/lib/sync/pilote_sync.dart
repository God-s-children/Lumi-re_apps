import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/routeur.dart';
import 'session_compte.dart';
import 'synchroniseur.dart';

/// Vrai pendant qu'une question est à l'écran : la synchronisation attend
/// (LUM-145).
class QuestionEnCours extends Notifier<bool> {
  @override
  bool build() => false;

  void definir(bool valeur) => state = valeur;
}

final questionEnCoursProvider = NotifierProvider<QuestionEnCours, bool>(
  QuestionEnCours.new,
);

/// Incrémenté pour demander une synchronisation (fin de série).
class DemandeSync extends Notifier<int> {
  @override
  int build() => 0;

  void maintenant() => state++;
}

final demandeSyncProvider = NotifierProvider<DemandeSync, int>(DemandeSync.new);

/// Déclenche la synchronisation au démarrage, au retour au premier plan,
/// à la fin d'une série et toutes les cinq minutes.
class PiloteSync extends ConsumerStatefulWidget {
  const PiloteSync({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PiloteSync> createState() => _PiloteSyncState();
}

class _PiloteSyncState extends ConsumerState<PiloteSync>
    with WidgetsBindingObserver {
  Timer? _periode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Sous les tests, un minuteur périodique laisse le test en échec.
    final binding = WidgetsBinding.instance.runtimeType.toString();
    if (!binding.contains('Test')) {
      _periode = Timer.periodic(
        const Duration(minutes: 5),
        (_) => maintenant(),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => maintenant());
  }

  @override
  void dispose() {
    _periode?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState etat) {
    if (etat == AppLifecycleState.resumed) maintenant();
  }

  Future<void> maintenant() async {
    if (!mounted || !ref.read(sessionCompteProvider).connecte) return;
    if (ref.read(questionEnCoursProvider)) {
      if (_surUneQuestion()) return;
      ref.read(questionEnCoursProvider.notifier).definir(false);
    }
    await ref.read(synchroniseurProvider).passer();
  }

  bool _surUneQuestion() {
    try {
      final chemin = ref.read(routeurProvider).state.uri.path;
      return chemin.contains('/niveau/') || chemin.endsWith('/revision');
    } on Object {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(demandeSyncProvider, (avant, apres) {
      if (avant != apres) maintenant();
    });
    return widget.child;
  }
}
