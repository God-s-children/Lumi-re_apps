import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../crash/rapports_plantage.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../providers/apparence.dart';
import '../../sync/session_compte.dart';
import '../widgets/diagnostic_donnees.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/outils_de_test.dart';
import '../widgets/recommencer_livre.dart';
import '../widgets/section_sauvegarde.dart';
import '../widgets/titre_barre.dart';
import 'ecran_a_propos.dart';
import 'ecran_erreur.dart';

/// Paramètres (route `/parametres`, LUM-102). Le thème et la taille du
/// texte, la sauvegarde (LUM-100), recommencer un livre, le compte,
/// signaler un problème et « À propos ». Le diagnostic des données et les
/// outils de test n'apparaissent que dans les versions de test.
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
      appBar: barreTitre(context, l10n.parametresTitre),
      body: SafeArea(
        top: false,
        child: LargeurLisible(
          builder: (context, marges) => ListView(
            padding: const EdgeInsets.all(16) + marges,
            children: [
              _Titre(l10n.parametresApparence),
              const SizedBox(height: 8),
              RadioGroup<ThemeMode>(
                groupValue: mode,
                onChanged: (m) {
                  if (m != null) {
                    ref.read(choixThemeProvider.notifier).choisir(m);
                  }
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
              _Titre(l10n.parametresTaille),
              Text(
                l10n.parametresTailleDetail,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              // Toute l'application change de taille aussitôt : l'écran
              // lui-même sert d'aperçu.
              RadioGroup<TailleTexte>(
                groupValue: ref.watch(choixTailleProvider),
                onChanged: (t) {
                  if (t != null) {
                    ref.read(choixTailleProvider.notifier).choisir(t);
                  }
                },
                child: Column(
                  children: [
                    for (final (taille, nom) in [
                      (TailleTexte.normale, l10n.parametresTailleNormale),
                      (TailleTexte.grande, l10n.parametresTailleGrande),
                      (TailleTexte.tresGrande, l10n.parametresTailleTresGrande),
                    ])
                      RadioListTile<TailleTexte>(
                        value: taille,
                        title: Text(nom),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionSauvegarde(),
              const RecommencerLivre(),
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
              const SizedBox(height: 24),
              _Titre(l10n.parametresAide),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.mail_outline),
                title: Text(l10n.parametresSignaler),
                subtitle: Text(l10n.parametresSignalerDetail),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                onTap: () => signaler(
                  context,
                  'Lumière $versionApplication ($plateforme)',
                ),
              ),
              // Sans adresse d'envoi, rien ne part : le réglage n'aurait
              // aucun effet.
              if (ref.watch(adresseRapportsProvider).isNotEmpty)
                SwitchListTile(
                  secondary: const Icon(Icons.bug_report_outlined),
                  title: Text(l10n.parametresRapports),
                  subtitle: Text(l10n.parametresRapportsDetail),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  value: ref.watch(envoiRapportsProvider),
                  onChanged: (envoyer) => ref
                      .read(envoiRapportsProvider.notifier)
                      .choisir(envoyer: envoyer),
                ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.aProposTitre),
                subtitle: Text(l10n.parametresAProposDetail),
                trailing: const Icon(Icons.chevron_right),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                onTap: () => context.go('/parametres/a-propos'),
              ),
              const DiagnosticDonnees(),
              const OutilsDeTest(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le titre d'une partie des paramètres.
class _Titre extends StatelessWidget {
  const _Titre(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(texte, style: Theme.of(context).textTheme.titleMedium),
  );
}
