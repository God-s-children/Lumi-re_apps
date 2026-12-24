import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/outils_test.dart';

/// Outils de test, dans les paramètres (LUM-094) : avancer l'horloge pour
/// faire arriver une révision, imposer une ligne de grille pour voir les 7
/// patrons. Affichés seulement si [outilsDeTestActifs].
class OutilsDeTest extends ConsumerWidget {
  const OutilsDeTest({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!outilsDeTestActifs) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final jours = ref.watch(decalageHorlogeProvider).inDays;
    final ligne = ref.watch(ligneDeGrilleForceeProvider);
    final horloge = ref.read(decalageHorlogeProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 32),
        Text(
          l10n.outilsTestTitre,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(l10n.outilsTestAvertissement),
        const SizedBox(height: 16),
        Text(l10n.outilsTestHorloge(jours)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => horloge.avancer(const Duration(days: 1)),
              child: Text(l10n.outilsTestAvancerUnJour),
            ),
            OutlinedButton(
              onPressed: jours == 0 ? null : horloge.remettre,
              child: Text(l10n.outilsTestRemettreHorloge),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          ligne == null
              ? l10n.outilsTestLigneCorpus
              : l10n.outilsTestLigneForcee(ligne),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(l10n.outilsTestLigneAucune),
              selected: ligne == null,
              onSelected: (_) =>
                  ref.read(ligneDeGrilleForceeProvider.notifier).choisir(null),
            ),
            for (var n = 1; n <= 10; n++)
              ChoiceChip(
                label: Text('$n'),
                tooltip: l10n.outilsTestLigneForcee(n),
                selected: ligne == n,
                onSelected: (_) =>
                    ref.read(ligneDeGrilleForceeProvider.notifier).choisir(n),
              ),
          ],
        ),
        const SizedBox(height: 16),
        // Pour vérifier que le rapport arrive (LUM-107).
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            onPressed: () => throw StateError('Erreur provoquée pour essai'),
            child: Text(l10n.outilsTestProvoquerErreur),
          ),
        ),
      ],
    );
  }
}
