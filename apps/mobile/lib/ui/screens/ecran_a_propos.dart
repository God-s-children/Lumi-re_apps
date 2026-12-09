import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/ecran_provisoire.dart';

/// Page « À propos » et licences (route `/a-propos`, LUM-102).
class EcranAPropos extends StatelessWidget {
  const EcranAPropos({super.key});

  @override
  Widget build(BuildContext context) =>
      EcranProvisoire(titre: AppLocalizations.of(context).aProposTitre);
}
