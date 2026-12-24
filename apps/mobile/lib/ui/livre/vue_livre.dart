import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../livre/etat_livre.dart';
import '../widgets/largeur_lisible.dart';

/// Le contenu de l'écran livre (LUM-096, CLI-01) : la progression, la
/// révision s'il y a assez de versets dus, puis les niveaux avec leur état
/// (verrouillé, ouvert, en cours, terminé), le score de la dernière série
/// et le bouton « Continuer » ou « Nouvelle série ».
///
/// L'état d'un niveau se lit sans les couleurs : une icône et un mot.
class VueLivre extends StatelessWidget {
  const VueLivre({
    required this.etat,
    required this.onSerie,
    required this.onRevision,
    super.key,
  });

  final EtatLivre etat;

  /// Ouvre la série de découverte d'un niveau (nouvelle ou à continuer).
  final ValueChanged<int> onSerie;

  /// Ouvre la série de révision.
  final VoidCallback onRevision;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final verrouilles = [
      for (final n in etat.niveaux)
        if (n.etat == LevelState.locked) n.niveau,
    ];
    return LargeurLisible(
      builder: (context, marges) => ListView(
        padding: const EdgeInsets.all(16) + marges,
        children: [
          Text(
            l10n.livreProgression(
              etat.versetsVus,
              etat.versetsEligibles,
              etat.pourcentage,
            ),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: LinearProgressIndicator(value: etat.pourcentage / 100),
          ),
          const SizedBox(height: 16),
          // La révision n'est proposée qu'à partir de 5 versets dus (PROG-09).
          if (etat.revisionProposee) ...[
            OutlinedButton.icon(
              onPressed: onRevision,
              icon: const Icon(Icons.history),
              label: Text(l10n.livreRevisionDue(etat.versetsDus)),
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
              ),
            ),
            const SizedBox(height: 16),
          ],
          for (final n in etat.niveaux)
            if (n.etat != LevelState.locked)
              _CarteNiveau(
                niveau: n,
                // Le niveau suivant existe et reste à ouvrir : on montre où
                // en sont les séries validées.
                suivantVerrouille: verrouilles.contains(n.niveau + 1),
                onSerie: () => onSerie(n.niveau),
              ),
          if (verrouilles.isNotEmpty) _NiveauxVerrouilles(verrouilles),
        ],
      ),
    );
  }
}

/// Les niveaux encore fermés, l'un sous l'autre sans cadre : ils disent le
/// chemin qui reste. Comment ouvrir se lit une fois, sous le premier, le
/// seul qui puisse s'ouvrir bientôt.
class _NiveauxVerrouilles extends StatelessWidget {
  const _NiveauxVerrouilles(this.niveaux);

  final List<int> niveaux;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final attenue = theme.colorScheme.onSurfaceVariant;
    final style = theme.textTheme.bodyLarge?.copyWith(color: attenue);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final n in niveaux) ...[
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, size: 20, color: attenue),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l10n.livreNiveau(n), style: style)),
                    Text(
                      l10n.livreEtatVerrouille,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: attenue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (n == niveaux.first)
              Padding(
                padding: const EdgeInsets.only(left: 32, bottom: 8),
                // Un nœud à part : sinon le lecteur d'écran le lirait avant
                // le nom du niveau.
                child: Semantics(
                  container: true,
                  child: Text(
                    l10n.livreCommentOuvrir(passedSeriesToUnlockNextLevel),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _CarteNiveau extends StatelessWidget {
  const _CarteNiveau({
    required this.niveau,
    required this.suivantVerrouille,
    required this.onSerie,
  });

  final EtatNiveau niveau;
  final bool suivantVerrouille;
  final VoidCallback onSerie;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final n = niveau;
    final (icone, mot) = switch (n.etat) {
      // Les niveaux verrouillés ont leur propre liste (_NiveauxVerrouilles).
      LevelState.locked => throw StateError('niveau verrouillé'),
      LevelState.open => (Icons.lock_open, l10n.livreEtatOuvert),
      LevelState.inProgress => (Icons.timelapse, l10n.livreEtatEnCours),
      LevelState.completed => (Icons.check_circle, l10n.livreEtatTermine),
    };
    final action = n.enCours != null
        ? l10n.livreContinuer
        : n.peutCommencer
        ? l10n.livreNouvelleSerie
        : null;
    return Card(
      // Chaque texte à part : fusionnés par la carte, ils se liraient avant
      // le nom du niveau.
      semanticContainer: false,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MergeSemantics(
              child: Row(
                children: [
                  Icon(icone),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.livreNiveau(n.niveau),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(mot, style: theme.textTheme.labelLarge),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (n.etat == LevelState.completed) Text(l10n.livreNiveauTermine),
            if (n.enCours case final s?)
              Text(
                s.total == null
                    ? l10n.livreSerieEnCoursSansTotal
                    : l10n.livreSerieEnCours(
                        (s.repondues + 1).clamp(1, s.total!),
                        s.total!,
                      ),
              ),
            if (n.derniere case final d?)
              Text(switch (d.etat) {
                SeriesState.passed => l10n.livreDerniereValidee(
                  d.score,
                  d.total,
                ),
                SeriesState.abandoned => l10n.livreDerniereAbandonnee,
                _ => l10n.livreDerniereNonValidee(d.score, d.total),
              }),
            if (suivantVerrouille)
              Text(
                l10n.livreSeriesValidees(
                  n.seriesValidees,
                  passedSeriesToUnlockNextLevel,
                ),
              ),
            if (action != null) ...[
              const SizedBox(height: 12),
              // Plusieurs niveaux ont le même bouton : le lecteur d'écran
              // annonce aussi le niveau.
              Semantics(
                container: true,
                button: true,
                label: l10n.livreActionNiveau(n.niveau, action),
                onTap: onSerie,
                excludeSemantics: true,
                child: FilledButton(
                  onPressed: onSerie,
                  style: const ButtonStyle(
                    minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
                  ),
                  child: Text(action),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
