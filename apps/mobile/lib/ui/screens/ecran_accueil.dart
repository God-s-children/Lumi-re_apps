import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/outils_test.dart';
import '../widgets/acces_revision.dart';
import '../widgets/bandeau_stockage.dart';
import '../widgets/ecran_provisoire.dart';

/// Écran d'accueil (route `/`).
///
/// Il ne mène qu'aux écrans qui existent : l'introduction, les paramètres
/// et « À propos » arriveront avec LUM-102. Seule exception, les paramètres
/// quand [outilsDeTestActifs] : ils portent alors les outils de test
/// (LUM-094), en debug et dans les aperçus, jamais dans l'application
/// publiée. Les routes `/intro`, `/parametres` et `/a-propos` restent
/// définies.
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
        if (outilsDeTestActifs)
          LienProvisoire(l10n.parametresTitre, () => context.go('/parametres')),
      ],
    );
  }
}
