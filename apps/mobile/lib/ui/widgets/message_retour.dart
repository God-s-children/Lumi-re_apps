import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../providers/retour_absence.dart';

/// Sur l'accueil, un mot de bienvenue après une semaine sans jouer (ENC-01).
/// Rien le reste du temps, ni si les données ne s'ouvrent pas.
class MessageRetour extends ConsumerWidget {
  const MessageRetour({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(retourAbsenceProvider).value;
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.of(context).fond.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            message.text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: Palette.of(context).encre),
          ),
        ),
      ),
    );
  }
}
