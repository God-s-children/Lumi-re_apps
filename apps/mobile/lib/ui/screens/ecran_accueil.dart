import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../providers/livre.dart';
import '../accueil/scene_lumiere.dart';
import '../widgets/acces_revision.dart';
import '../widgets/bandeau_stockage.dart';
import '../widgets/largeur_lisible.dart';

/// Écran d'accueil (route `/`) : la scène de lumière, le nom de
/// l'application et le verset qui le lui donne (Psaumes 119:105), puis
/// l'action du moment.
///
/// - Des versets à revoir : la révision est l'action principale, et
///   « Choisir un livre » passe au second plan.
/// - Les paramètres (le thème jour ou nuit) sont en haut à droite.
/// - L'introduction et « À propos » arriveront avec LUM-102 ; leurs routes
///   existent déjà.
class EcranAccueil extends ConsumerWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = Palette.of(context);
    final revisions = ref.watch(revisionsProposeesProvider).value ?? const [];
    final hauteurEcran = MediaQuery.sizeOf(context).height;
    // La scène prend un peu plus de la moitié de l'écran, sans écraser le
    // reste sur un petit téléphone ni s'étirer sur un grand écran.
    final hauteurScene = (hauteurEcran * 0.56).clamp(300.0, 560.0);

    final choisir = revisions.isEmpty
        ? FilledButton(
            onPressed: () => context.go('/livres'),
            child: Text(l10n.accueilCommencer),
          )
        : OutlinedButton(
            onPressed: () => context.go('/livres'),
            child: Text(l10n.accueilCommencer),
          );

    return Scaffold(
      body: LargeurLisible(
        builder: (context, marges) {
          final bords = const EdgeInsets.symmetric(horizontal: 24) + marges;
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: hauteurScene,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const SceneLumiere(),
                    Positioned(
                      left: bords.left,
                      right: bords.right,
                      bottom: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.nomApplication,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontSize: 48,
                                height: 1.05,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.accueilVerset,
                            style: StylesLecture.of(context).verset
                                .copyWith(fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.accueilVersetReference,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.encreDouce,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Les paramètres : le thème jour ou nuit.
                    SafeArea(
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: 4,
                            right: 8 + marges.right,
                          ),
                          child: IconButton(
                            tooltip: l10n.parametresTitre,
                            icon: const Icon(Icons.tune),
                            color: palette.encre,
                            onPressed: () => context.go('/parametres'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: bords + const EdgeInsets.only(top: 28, bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AccesRevision(),
                    choisir,
                    const SizedBox(height: 24),
                    const BandeauStockage(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
