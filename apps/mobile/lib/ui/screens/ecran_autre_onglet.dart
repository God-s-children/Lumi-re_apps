import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/onglet.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/titre_barre.dart';

/// Sur le Web, quand Lumière est déjà ouverte dans un autre onglet
/// (LUM-113). Fermer l'autre onglet suffit aussi : celui-ci reprend seul.
class EcranAutreOnglet extends ConsumerWidget {
  const EcranAutreOnglet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: barreTitre(context, l10n.nomApplication),
      body: LargeurLisible(
        largeurMax: 480,
        builder: (context, marges) => ListView(
          padding: const EdgeInsets.all(24) + marges,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.autreOngletTitre,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.autreOngletTexte),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: ref.read(ongletActifProvider.notifier).prendre,
              child: Text(l10n.autreOngletContinuer),
            ),
          ],
        ),
      ),
    );
  }
}
