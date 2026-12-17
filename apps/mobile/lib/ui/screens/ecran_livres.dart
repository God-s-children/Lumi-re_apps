import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/livre.dart';
import '../livre/vue_catalogue.dart';

/// Catalogue des livres (route `/livres`, LUM-095).
class EcranLivres extends ConsumerWidget {
  const EcranLivres({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalogue = ref.watch(catalogueProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.livresTitre),
        actions: [
          TextButton(
            onPressed: () => context.push('/partie'),
            child: const Text('Jouer ensemble'),
          ),
        ],
      ),
      body: switch (catalogue) {
        AsyncData(:final value) => VueCatalogue(
          groupes: value,
          onLivre: (livre) => context.go('/livre/${livre.id}'),
        ),
        AsyncError(:final error, :final stackTrace) =>
          Error.throwWithStackTrace(error, stackTrace),
        _ => Center(child: Text(l10n.livreChargement)),
      },
    );
  }
}
