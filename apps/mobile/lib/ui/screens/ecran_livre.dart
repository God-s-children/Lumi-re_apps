import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/ecran_provisoire.dart';

/// Écran d'un livre (route `/livre/:id`, LUM-096).
class EcranLivre extends StatelessWidget {
  const EcranLivre({required this.idLivre, required this.nomLivre, super.key});

  /// Code OSIS du livre, par exemple `Mark`.
  final String idLivre;

  /// Nom court affiché, par exemple « Marc ».
  final String nomLivre;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EcranProvisoire(
      titre: nomLivre,
      liens: [
        LienProvisoire(
          l10n.livreNiveau(1),
          () => context.go('/livre/$idLivre/niveau/1/serie'),
        ),
        LienProvisoire(
          l10n.livreRevision,
          () => context.go('/livre/$idLivre/revision'),
        ),
      ],
    );
  }
}
