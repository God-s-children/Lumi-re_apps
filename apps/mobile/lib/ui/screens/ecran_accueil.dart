import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/acces_revision.dart';
import '../widgets/bandeau_stockage.dart';
import '../widgets/ecran_provisoire.dart';

/// Écran d'accueil (route `/`).
class EcranAccueil extends StatelessWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EcranProvisoire(
      titre: l10n.nomApplication,
      texte: l10n.accueilBienvenue,
      enTete: const [BandeauStockage(), AccesRevision()],
      liens: [
        LienProvisoire(l10n.accueilCommencer, () => context.go('/livres')),
        LienProvisoire(l10n.introTitre, () => context.go('/intro')),
        LienProvisoire(l10n.parametresTitre, () => context.go('/parametres')),
        LienProvisoire(l10n.aProposTitre, () => context.go('/a-propos')),
      ],
    );
  }
}
