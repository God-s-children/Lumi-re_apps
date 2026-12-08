import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/ecran_provisoire.dart';

/// Introduction au premier lancement (route `/intro`, LUM-102).
class EcranIntro extends StatelessWidget {
  const EcranIntro({super.key});

  @override
  Widget build(BuildContext context) =>
      EcranProvisoire(titre: AppLocalizations.of(context).introTitre);
}
