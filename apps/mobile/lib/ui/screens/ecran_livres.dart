import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/livre.dart';
import '../catalogue/vue_catalogue.dart';
import '../widgets/titre_barre.dart';

/// Catalogue des livres (route `/livres`, LUM-095) : les 66 livres par
/// catégorie, avec leur progression. Les pourcentages suivent le journal :
/// chaque réponse enregistrée invalide le catalogue (voir `EcranSerie`).
class EcranLivres extends ConsumerWidget {
  const EcranLivres({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalogue = ref.watch(catalogueProvider);
    return Scaffold(
      appBar: barreTitre(context, l10n.livresTitre),
      body: switch (catalogue) {
        AsyncData(:final value) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => context.go('/jouer'),
                  child: Text(l10n.jouerEnsemble),
                ),
              ),
            ),
            Expanded(
              child: VueCatalogue(
                sections: value,
                onLivre: (id) => context.go('/livre/$id'),
              ),
            ),
          ],
        ),
        // L'erreur remonte à l'écran d'erreur global (LUM-090).
        AsyncError(:final error, :final stackTrace) =>
          Error.throwWithStackTrace(error, stackTrace),
        _ => Center(child: Text(l10n.catalogueChargement)),
      },
    );
  }
}
