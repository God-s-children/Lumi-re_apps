import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/couche_donnees.dart';

/// Sur le Web, si le navigateur refuse un stockage persistant, un bandeau
/// le dit, **une seule fois** (LUM-092), et conseille d'exporter une
/// sauvegarde (LUM-100). Ailleurs, rien.
class BandeauStockage extends ConsumerStatefulWidget {
  const BandeauStockage({super.key});

  @override
  ConsumerState<BandeauStockage> createState() => _BandeauStockageState();
}

class _BandeauStockageState extends ConsumerState<BandeauStockage> {
  bool _ferme = false;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || _ferme) return const SizedBox.shrink();
    final donnees = ref.watch(coucheDonneesProvider).value;
    if (donnees == null || !donnees.showStorageWarning) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return MaterialBanner(
      margin: const EdgeInsets.only(bottom: 16),
      content: Text(l10n.bandeauStockage),
      actions: [
        TextButton(
          onPressed: () {
            donnees.markStorageWarningSeen();
            setState(() => _ferme = true);
          },
          child: Text(l10n.bandeauStockageCompris),
        ),
      ],
    );
  }
}
