import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/titre_barre.dart';

/// Page publique expliquant la suppression d'un compte (LUM-147).
class EcranSupprimerCompte extends StatelessWidget {
  const EcranSupprimerCompte({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: TitreBarre(l10n.supprimerCompteTitre)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.supprimerCompteTexte),
          const SizedBox(height: 16),
          Text(l10n.aProposConfidentialiteTexte),
        ],
      ),
    );
  }
}
