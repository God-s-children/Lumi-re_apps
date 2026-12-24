import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../livre/catalogue.dart';
import '../widgets/largeur_lisible.dart';

/// Le catalogue des livres (LUM-095, CLI-01) : les 8 catégories, et pour
/// chaque livre son nom, le badge « Couvert » à 100 % et le nombre de
/// versets à revoir. La barre de progression et son pourcentage n'arrivent
/// qu'avec la première réponse : 66 barres vides ne diraient rien.
///
/// Les états se lisent sans les couleurs : un mot et une icône.
///
/// Sur un grand écran (LUM-104), les livres se rangent en 2 ou 3 colonnes
/// ([colonnesCatalogue]) plutôt que de s'étirer sur toute la largeur.
class VueCatalogue extends StatelessWidget {
  const VueCatalogue({
    required this.sections,
    required this.onLivre,
    this.enTete,
    super.key,
  });

  final List<SectionCatalogue> sections;

  /// Ouvre l'écran d'un livre (son code OSIS).
  final ValueChanged<String> onLivre;

  /// Placé avant la première catégorie, et défile avec les livres.
  final Widget? enTete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, contraintes) {
        final largeur = contraintes.maxWidth;
        final colonnes = colonnesCatalogue(largeur);
        final largeurMax = colonnes == 1
            ? largeurContenuMax
            : largeurCatalogueMax;
        final marge = math.max(0.0, (largeur - largeurMax) / 2);
        return ListView(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: marge),
          children: [
            if (enTete case final enTete?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: enTete,
              ),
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
                for (var i = 0; i < section.livres.length; i += colonnes)
                  _rangee(section.livres, i, colonnes),
              ],
          ],
        );
      },
    );
  }

  /// Une rangée de [colonnes] livres à partir de [debut] ; la dernière
  /// est complétée par des cases vides pour garder les colonnes alignées.
  Widget _rangee(List<LivreCatalogue> livres, int debut, int colonnes) {
    Widget ligne(LivreCatalogue livre) =>
        _LigneLivre(livre: livre, onTap: () => onLivre(livre.id));
    if (colonnes == 1) return ligne(livres[debut]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var k = debut; k < debut + colonnes; k++)
          Expanded(
            child: k < livres.length ? ligne(livres[k]) : const SizedBox(),
          ),
      ],
    );
  }
}

/// Largeur maximale du catalogue en colonnes : plus large que le texte
/// courant ([largeurContenuMax]), car chaque livre tient sur une ligne
/// courte.
const double largeurCatalogueMax = 1200;

/// Nombre de colonnes du catalogue selon la largeur de la fenêtre, avec
/// les paliers de Material 3 : une colonne sur un téléphone ou une
/// tablette en portrait (moins de 840 px), deux de 840 à 1 200 px, trois
/// au-delà.
int colonnesCatalogue(double largeur) => largeur >= 1200
    ? 3
    : largeur >= 840
    ? 2
    : 1;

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
      // Le nom à gauche, les étiquettes à droite ; dessous quand la place
      // manque (texte agrandi, nom long).
      title: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Semantics(
            label: l10n.catalogueLivreSemantique(livre.nom, livre.pourcentage),
            excludeSemantics: true,
            child: Text(livre.nom),
          ),
          if (livre.couvert)
            Chip(
              avatar: const Icon(Icons.verified, size: 18),
              label: Text(l10n.catalogueCouvert),
              visualDensity: VisualDensity.compact,
            ),
          if (livre.versetsDus > 0)
            Chip(
              avatar: const Icon(Icons.history, size: 18),
              label: Text(l10n.catalogueARevoir(livre.versetsDus)),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
      subtitle: !livre.commence
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: livre.pourcentage / 100,
                      ),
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
