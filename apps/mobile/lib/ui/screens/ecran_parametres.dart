import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/diagnostic_donnees.dart';
import '../widgets/ecran_provisoire.dart';
import '../widgets/outils_de_test.dart';

/// Paramètres (route `/parametres`, LUM-102).
class EcranParametres extends StatelessWidget {
  const EcranParametres({super.key});

  @override
  Widget build(BuildContext context) => EcranProvisoire(
    titre: AppLocalizations.of(context).parametresTitre,
    enPlus: const [DiagnosticDonnees(), OutilsDeTest()],
  );
}
