import 'package:material_ui/material_ui.dart';

import '../../data/data_layer.dart';
import '../../l10n/gen/app_localizations.dart';

/// Écran de chargement du premier démarrage sur le Web (LUM-092) : le corpus
/// se télécharge une seule fois, avec une barre de progression.
class EcranChargement extends StatelessWidget {
  const EcranChargement({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.chargementCorpus,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ValueListenableBuilder<double?>(
                  valueListenable: corpusDownloadProgress,
                  // Sans pourcentage connu : barre indéterminée.
                  builder: (context, progression, _) => LinearProgressIndicator(
                    value: progression,
                    semanticsLabel: l10n.chargementCorpus,
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.chargementCorpusDetail, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
