import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../sync/session_compte.dart';

/// « Plus tard » : le bandeau reste fermé jusqu'au prochain démarrage.
final _plusTardProvider = NotifierProvider<_PlusTard, bool>(_PlusTard.new);

class _PlusTard extends Notifier<bool> {
  /// Une nouvelle session, ou une nouvelle coupure, rouvre le bandeau.
  @override
  bool build() {
    ref.watch(sessionCompteProvider.select((s) => s.aReconnecter));
    return false;
  }

  void fermer() => state = true;
}

/// Sur l'accueil, quand le serveur a fermé la session (LUM-166) : sans lui,
/// le joueur croit sa progression encore sauvegardée.
class BandeauReconnexion extends ConsumerWidget {
  const BandeauReconnexion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aReconnecter = ref.watch(
      sessionCompteProvider.select((s) => s.aReconnecter),
    );
    if (!aReconnecter || ref.watch(_plusTardProvider)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return MaterialBanner(
      margin: const EdgeInsets.only(bottom: 16),
      content: Text(l10n.bandeauReconnexion),
      actions: [
        TextButton(
          onPressed: () => ref.read(_plusTardProvider.notifier).fermer(),
          child: Text(l10n.bandeauReconnexionPlusTard),
        ),
        TextButton(
          onPressed: () => context.go('/parametres/compte'),
          child: Text(l10n.bandeauReconnexionAction),
        ),
      ],
    );
  }
}
