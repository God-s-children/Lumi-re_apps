import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/ecran_provisoire.dart';

/// Série de questions d'un niveau (route `/livre/:id/niveau/:n/serie`,
/// LUM-097 et LUM-098).
class EcranSerie extends StatelessWidget {
  const EcranSerie({required this.idLivre, required this.niveau, super.key});

  final String idLivre;
  final int niveau;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EcranProvisoire(titre: l10n.serieTitre(idLivre, niveau));
  }
}
