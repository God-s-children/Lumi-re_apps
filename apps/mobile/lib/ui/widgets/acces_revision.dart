import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/livre.dart';

/// Sur l'accueil : un bouton par livre dont la révision peut commencer
/// (« Marc : 7 versets à revoir », LUM-099). Rien tant qu'aucun livre n'a
/// 5 versets à revoir (PROG-09).
///
/// Tant que les données se chargent, ou si elles ne s'ouvrent pas, l'accueil
/// reste utilisable : l'erreur s'affichera sur l'écran qui en a besoin.
class AccesRevision extends ConsumerWidget {
  const AccesRevision({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final revisions = switch (ref.watch(revisionsProposeesProvider)) {
      AsyncData(:final value) => value,
      _ => const <RevisionProposee>[],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in revisions)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FilledButton.icon(
              onPressed: () => context.go('/livre/${r.livre.id}/revision'),
              icon: const Icon(Icons.history),
              label: Text(
                l10n.accueilRevision(r.livre.shortName, r.versetsDus),
              ),
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
              ),
            ),
          ),
      ],
    );
  }
}
