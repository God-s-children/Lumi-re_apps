import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/ecran_provisoire.dart';

/// Série de révision d'un livre (route `/livre/:id/revision`, LUM-099).
class EcranRevision extends StatelessWidget {
  const EcranRevision({required this.idLivre, super.key});

  final String idLivre;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EcranProvisoire(titre: l10n.revisionTitre(idLivre));
  }
}
