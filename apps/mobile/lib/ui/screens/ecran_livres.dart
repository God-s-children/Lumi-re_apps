import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/livres_provisoires.dart';
import '../../l10n/gen/app_localizations.dart';
import '../widgets/ecran_provisoire.dart';

/// Catalogue des livres (route `/livres`, LUM-095).
class EcranLivres extends StatelessWidget {
  const EcranLivres({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EcranProvisoire(
      titre: l10n.livresTitre,
      liens: [
        // Marc, livre pilote (D11), en attendant le catalogue.
        LienProvisoire(
          nomsCourtsProvisoires['Mark']!,
          () => context.go('/livre/Mark'),
        ),
      ],
    );
  }
}
