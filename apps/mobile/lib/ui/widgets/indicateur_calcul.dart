import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/calcul.dart';

/// Une barre fine sous la barre du haut, visible pendant un calcul lourd
/// (LUM-093). Elle garde sa place quand elle est cachée : rien ne bouge à
/// l'écran quand le calcul commence ou finit.
class IndicateurCalcul extends ConsumerWidget implements PreferredSizeWidget {
  const IndicateurCalcul({super.key});

  static const double hauteur = 4;

  @override
  Size get preferredSize => const Size.fromHeight(hauteur);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(calculEnCoursProvider)) {
      return const SizedBox(height: hauteur);
    }
    return LinearProgressIndicator(
      minHeight: hauteur,
      semanticsLabel: AppLocalizations.of(context).calculEnCours,
    );
  }
}
