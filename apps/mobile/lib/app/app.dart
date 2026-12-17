import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../preferences/preferences.dart';
import '../providers/couche_donnees.dart';
import '../providers/erreur_globale.dart';
import '../providers/routeur.dart';
import '../ui/screens/ecran_chargement.dart';
import '../ui/screens/ecran_erreur.dart';
import '../sync/pilote_sync.dart';
import '../ui/widgets/cadre_ecran.dart';
import 'theme.dart';

/// Application Lumière (LUM-090) : routes, thèmes clair et sombre,
/// localisation en français et écran d'erreur global.
class LumiereApp extends ConsumerWidget {
  const LumiereApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    return PiloteSync(
      child: MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).nomApplication,
      routerConfig: ref.watch(routeurProvider),
      theme: themeClair,
      darkTheme: themeSombre,
      themeMode: prefs?.theme ?? ThemeMode.system,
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
        if (erreur != null) return EcranErreur(erreur: erreur);
        if (prefs == null) return const EcranChargement();
        // Sur le Web, le premier démarrage télécharge le corpus : écran de
        // chargement avec une barre de progression (LUM-092).
        if (kIsWeb) {
          final donnees = ref.watch(coucheDonneesProvider);
          if (donnees.hasError) return EcranErreur(erreur: donnees.error!);
          if (!donnees.hasValue) return const EcranChargement();
        }
        final echelle = prefs.echelleTexte;
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(echelle)),
          child: CadreEcran(child: page!),
        );
      },
    ),
    );
  }
}
