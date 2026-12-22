import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/apparence.dart';
import '../../sync/session_compte.dart';
import '../widgets/diagnostic_donnees.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/outils_de_test.dart';
import '../widgets/section_sauvegarde.dart';

/// Paramètres (route `/parametres`, LUM-102). Pour l'instant : le thème
/// (comme l'appareil, jour ou nuit) et la sauvegarde (LUM-100). Le diagnostic des données et les outils
/// de test n'apparaissent que dans les versions de test.
class EcranParametres extends ConsumerWidget {
  const EcranParametres({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mode = ref.watch(choixThemeProvider);
    RadioListTile<ThemeMode> option(
      ThemeMode valeur,
      IconData icone,
      String titre,
      String detail,
    ) => RadioListTile<ThemeMode>(
      value: valeur,
      title: Text(titre),
      subtitle: Text(detail),
      secondary: Icon(icone),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parametresTitre)),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: const EdgeInsets.all(16) + marges,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.parametresApparence,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup<ThemeMode>(
              groupValue: mode,
              onChanged: (m) {
                if (m != null) ref.read(choixThemeProvider.notifier).choisir(m);
              },
              child: Column(
                children: [
                  option(
                    ThemeMode.system,
                    Icons.brightness_6_outlined,
                    l10n.parametresThemeAppareil,
                    l10n.parametresThemeAppareilDetail,
                  ),
                  option(
                    ThemeMode.light,
                    Icons.light_mode_outlined,
                    l10n.parametresThemeJour,
                    l10n.parametresThemeJourDetail,
                  ),
                  option(
                    ThemeMode.dark,
                    Icons.dark_mode_outlined,
                    l10n.parametresThemeNuit,
                    l10n.parametresThemeNuitDetail,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionSauvegarde(),
            const SizedBox(height: 24),
            // Le compte est facultatif : l'application marche sans (D01).
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(l10n.compteTitre),
              subtitle: Text(
                ref.watch(sessionCompteProvider).connecte
                    ? ref.watch(sessionCompteProvider).indicateur
                    : l10n.compteIndicateurNonConnecte,
              ),
              trailing: const Icon(Icons.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              onTap: () => context.go('/parametres/compte'),
            ),
            const DiagnosticDonnees(),
            const OutilsDeTest(),
          ],
        ),
      ),
    );
  }
}
