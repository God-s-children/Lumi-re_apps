import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/couche_donnees.dart';

/// Version affichée. Elle suit `version` de `pubspec.yaml`.
const String versionApplication = '1.0.0';

/// Page « À propos », licences et mentions (LUM-102).
class EcranAPropos extends ConsumerWidget {
  const EcranAPropos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final donnees = ref.watch(coucheDonneesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aProposTitre)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.aProposSegond),
          const SizedBox(height: 12),
          Text(l10n.aProposOpenBible),
          const SizedBox(height: 12),
          Text(l10n.aProposVersion(versionApplication)),
          const SizedBox(height: 12),
          donnees.when(
            data: (d) => FutureBuilder(
              future: d.corpus.manifest(),
              builder: (context, instantane) {
                final version = instantane.data?.corpusVersion;
                if (version == null) return const SizedBox.shrink();
                return Text(l10n.aProposCorpus(version));
              },
            ),
            error: (e, s) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.aProposConfidentialite,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(l10n.aProposConfidentialiteTexte),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l10n.nomApplication,
              applicationVersion: versionApplication,
            ),
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
            ),
            child: Text(l10n.aProposLicences),
          ),
        ],
      ),
    );
  }
}
