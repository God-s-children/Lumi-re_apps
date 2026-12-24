import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/apparence.dart';
import '../providers/couche_donnees.dart';
import '../providers/erreur_globale.dart';
import '../providers/onglet.dart';
import '../providers/routeur.dart';
import '../sync/pilote_sync.dart';
import '../ui/screens/ecran_autre_onglet.dart';
import '../ui/screens/ecran_chargement.dart';
import '../ui/screens/ecran_erreur.dart';
import 'theme.dart';

/// Application Lumière (LUM-090) : routes, thèmes clair et sombre,
/// localisation en français et écran d'erreur global.
class LumiereApp extends ConsumerWidget {
  const LumiereApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Synchronise au démarrage, au retour au premier plan, en fin de série
    // et toutes les cinq minutes, s'il y a un compte (LUM-145).
    return PiloteSync(
      child: MaterialApp.router(
        onGenerateTitle: (context) =>
            AppLocalizations.of(context).nomApplication,
        routerConfig: ref.watch(routeurProvider),
        theme: themeClair,
        darkTheme: themeSombre,
        // Comme l'appareil, jour ou nuit : le choix des paramètres (LUM-102).
        themeMode: ref.watch(choixThemeProvider),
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
          final Widget contenu;
          if (ref.watch(ongletActifProvider) == false) {
            contenu = const EcranAutreOnglet();
          } else if (erreur != null) {
            contenu = EcranErreur(erreur: erreur);
          } else {
            contenu = _selonDonnees(ref, page!);
          }
          final taille = ref.watch(choixTailleProvider);
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: taille.appliquer(MediaQuery.textScalerOf(context)),
            ),
            child: contenu,
          );
        },
      ),
    );
  }

  /// Sur le Web, le premier démarrage télécharge le corpus : écran de
  /// chargement avec une barre de progression (LUM-092).
  ///
  /// L'introduction, elle, n'a pas besoin du corpus : elle se lit pendant
  /// qu'il se télécharge (LUM-112).
  Widget _selonDonnees(WidgetRef ref, Widget page) {
    if (!ref.watch(attendreDonneesProvider)) return page;
    final donnees = ref.watch(coucheDonneesProvider);
    if (donnees.hasError) return EcranErreur(erreur: donnees.error!);
    // `isLoading` : après un passage par un autre onglet, l'ancienne couche,
    // déjà fermée, reste visible le temps que la nouvelle s'ouvre.
    if (donnees.hasValue && !donnees.isLoading) return page;
    final adresse = ref
        .read(routeurProvider)
        .routeInformationProvider
        .value
        .uri
        .path;
    final intro =
        !ref.watch(introVueProvider) &&
        const ['', '/', '/intro'].contains(adresse);
    return intro ? page : const EcranChargement();
  }
}
