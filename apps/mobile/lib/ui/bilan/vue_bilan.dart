import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/largeur_lisible.dart';

/// Le bilan d'une série terminée (LUM-098, section 4.6 a) : le score,
/// « validée » ou « non validée » avec le seuil, le pourcentage du livre
/// avant et après, les paliers et niveaux franchis, puis 2 encouragements
/// au plus.
///
/// Le bilan d'une **révision** est différent (LUM-099) : pas de validation
/// ni de seuil, mais le nombre de versets qui avancent d'une boîte, qui
/// sont acquis ou qui repartent en boîte 1.
///
/// Comme pour le retour d'une question, le résultat se lit sans les
/// couleurs : une icône de forme différente et un mot.
class VueBilan extends StatelessWidget {
  const VueBilan({
    required this.report,
    required this.bookName,
    required this.onBack,
    this.messages = const [],
    super.key,
  });

  final SeriesReport report;

  /// Nom court du livre (« Marc »).
  final String bookName;

  /// Les encouragements choisis pour ce bilan (2 au plus).
  final List<Encouragement> messages;

  /// Retour à l'écran du livre.
  final VoidCallback onBack;

  /// Nombre de bonnes réponses qu'il fallait, arrondi au-dessus.
  int get _requises => (report.thresholdPercent * report.total + 99) ~/ 100;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = report;
    final revision = r.kind == SeriesKind.review;
    final statut = revision
        ? l10n.bilanRevisionTerminee
        : r.passed
        ? l10n.bilanValidee
        : l10n.bilanNonValidee;
    return LargeurLisible(
      builder: (context, marges) => ListView(
        padding:
            const EdgeInsets.all(24) +
            marges +
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          Text(
            l10n.bilanTitre,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.bilanScore(r.score, r.total),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Semantics(
            container: true,
            header: true,
            liveRegion: true,
            label: statut,
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    revision || r.passed ? Icons.verified : Icons.replay,
                    color: revision || r.passed
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Text(statut, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
          ),
          if (!revision) ...[
            const SizedBox(height: 4),
            Text(
              l10n.bilanSeuil(_requises, r.total, r.thresholdPercent),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          if (revision) ...[
            // Le bilan d'une révision parle des boîtes, pas de validation ni
            // de couverture du livre, qu'elle ne change pas (LUM-099).
            Text(l10n.bilanRevisionAvancent(r.advancedVerses)),
            if (r.masteredVerses > 0)
              Text(l10n.bilanRevisionAcquis(r.masteredVerses)),
            if (r.backToFirstBoxVerses > 0)
              Text(l10n.bilanRevisionRetour(r.backToFirstBoxVerses)),
          ] else ...[
            // Dans un grand livre, « 0 % avant, 0 % maintenant » cacherait
            // le chemin fait : on compte alors les versets.
            Text(
              r.percentBefore == r.percentAfter && r.newVerses > 0
                  ? l10n.bilanLivreVersets(
                      bookName,
                      r.newVerses,
                      r.seenVerses,
                      r.eligibleVerses,
                    )
                  : l10n.bilanLivre(bookName, r.percentBefore, r.percentAfter),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: r.percentAfter / 100,
              semanticsLabel: bookName,
              semanticsValue: '${r.percentAfter} %',
            ),
            const SizedBox(height: 16),
            if (r.backToFirstBoxVerses > 0)
              Text(l10n.bilanARevoir(r.backToFirstBoxVerses)),
          ],
          if (r.newMilestones.isNotEmpty)
            Text(l10n.bilanPalier(r.newMilestones.last)),
          for (final n in r.unlockedLevels) Text(l10n.bilanNiveauOuvert(n)),
          for (final n in r.completedLevels) Text(l10n.bilanNiveauTermine(n)),
          if (messages.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final m in messages)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(m.text, style: theme.textTheme.bodyLarge),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: onBack,
            autofocus: true,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
            ),
            child: Text(l10n.serieRetourLivre),
          ),
        ],
      ),
    );
  }
}
