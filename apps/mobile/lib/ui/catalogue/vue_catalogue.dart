import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../livre/catalogue.dart';

/// Le catalogue des livres (LUM-095, CLI-01) : les 8 catégories, et pour
/// chaque livre son nom, une barre de progression avec son pourcentage, le
/// badge « Couvert » à 100 % et le nombre de versets à revoir.
///
/// Les états se lisent sans les couleurs : un mot et une icône.
class VueCatalogue extends StatelessWidget {
  const VueCatalogue({
    required this.sections,
    required this.onLivre,
    super.key,
  });

  final List<SectionCatalogue> sections;

  /// Ouvre l'écran d'un livre (son code OSIS).
  final ValueChanged<String> onLivre;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final section in sections)
          if (section.livres.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Semantics(
                header: true,
                child: Text(
                  section.categorie,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            for (final livre in section.livres)
              _LigneLivre(livre: livre, onTap: () => onLivre(livre.id)),
          ],
      ],
    );
  }
}

class _LigneLivre extends StatelessWidget {
  const _LigneLivre({required this.livre, required this.onTap});

  final LivreCatalogue livre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      title: Row(
        children: [
          Expanded(
            child: Semantics(
              label: l10n.catalogueLivreSemantique(
                livre.nom,
                livre.pourcentage,
              ),
              excludeSemantics: true,
              child: Text(livre.nom),
            ),
          ),
          if (livre.couvert)
            Chip(
              avatar: const Icon(Icons.verified, size: 18),
              label: Text(l10n.catalogueCouvert),
              visualDensity: VisualDensity.compact,
            ),
          if (livre.versetsDus > 0) ...[
            const SizedBox(width: 8),
            Chip(
              avatar: const Icon(Icons.history, size: 18),
              label: Text(l10n.catalogueARevoir(livre.versetsDus)),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: LinearProgressIndicator(value: livre.pourcentage / 100),
              ),
            ),
            const SizedBox(width: 12),
            ExcludeSemantics(
              child: Text(
                l10n.cataloguePourcentage(livre.pourcentage),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
