import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../livre/catalogue.dart';

/// Le catalogue des livres (LUM-095, CLI-01) : les catégories, et pour
/// chaque livre son nom, sa barre de pourcentage, le badge « Couvert »
/// et le nombre de versets à revoir.
class VueCatalogue extends StatelessWidget {
  const VueCatalogue({required this.groupes, required this.onLivre, super.key});

  final List<GroupeCatalogue> groupes;

  /// Ouvre l'écran d'un livre.
  final ValueChanged<Book> onLivre;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final groupe in groupes) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              groupe.categorie.name,
              style: theme.textTheme.titleMedium,
            ),
          ),
          for (final ligne in groupe.livres)
            _LigneLivre(ligne: ligne, onLivre: () => onLivre(ligne.livre)),
        ],
      ],
    );
  }
}

class _LigneLivre extends StatelessWidget {
  const _LigneLivre({required this.ligne, required this.onLivre});

  final LigneCatalogue ligne;
  final VoidCallback onLivre;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pourcentage = l10n.cataloguePourcentage(ligne.pourcentage);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: [
          ligne.livre.shortName,
          pourcentage,
          if (ligne.couvert) l10n.catalogueCouvert,
          if (ligne.versetsDus > 0) l10n.livreRevisionDue(ligne.versetsDus),
        ].join(', '),
        child: InkWell(
          onTap: onLivre,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ligne.livre.shortName,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(pourcentage),
                      if (ligne.couvert)
                        Text(
                          l10n.catalogueCouvert,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: ligne.pourcentage / 100,
                    ),
                  ),
                  if (ligne.versetsDus > 0) ...[
                    const SizedBox(height: 8),
                    Text(l10n.livreRevisionDue(ligne.versetsDus)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
