import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/erreur_globale.dart';
import '../providers/routeur.dart';
import '../ui/screens/ecran_erreur.dart';
import 'theme.dart';

/// Application Lumière (LUM-090) : routes, thèmes clair et sombre,
/// localisation en français et écran d'erreur global.
class LumiereApp extends ConsumerWidget {
  const LumiereApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).nomApplication,
      routerConfig: ref.watch(routeurProvider),
      theme: themeClair,
      darkTheme: themeSombre,
      // Les délégués de package:material_ui : ceux que génère
      // `flutter gen-l10n` (AppLocalizations.localizationsDelegates) viennent
      // de flutter_localizations, obsolète depuis Flutter 3.47, et ne
      // fournissent plus les textes des widgets Material.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, page) {
        final erreur = ref.watch(erreurGlobaleProvider);
        return erreur == null ? page! : EcranErreur(erreur: erreur);
      },
    );
  }
}
