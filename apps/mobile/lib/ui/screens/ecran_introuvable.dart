import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/ecran_provisoire.dart';

/// Adresse inconnue ou mal formée (par exemple `/livre/Mark/niveau/x/serie`).
class EcranIntrouvable extends StatelessWidget {
  const EcranIntrouvable({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EcranProvisoire(
      titre: l10n.pageIntrouvableTitre,
      texte: l10n.pageIntrouvableTexte,
      liens: [LienProvisoire(l10n.retourAccueil, () => context.go('/'))],
    );
  }
}
