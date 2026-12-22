import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/couche_donnees.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/titre_barre.dart';

/// Version affichée : celle de `pubspec.yaml`, sans le numéro de
/// construction (`test/ui/a_propos_test.dart` vérifie qu'elles vont
/// ensemble).
const String versionApplication = '1.0.0';

/// Le numéro de construction (après le « + » du même fichier, ou celui de
/// `--build-number`), pour les rapports de plantage (LUM-107).
const String buildApplication = String.fromEnvironment(
  'FLUTTER_BUILD_NUMBER',
  defaultValue: '1',
);

/// La version du corpus installé.
final versionCorpusProvider = FutureProvider<String>((ref) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  return (await donnees.corpus.manifest()).corpusVersion;
});

/// Page « À propos » (routes `/a-propos` et `/parametres/a-propos`,
/// LUM-102) : d'où vient le texte, les versions, les licences et la
/// politique de confidentialité.
///
/// Les deux mentions viennent de `data/source/fraLSG/LICENCE.md` et de
/// `data/source/openbible/LICENCE.md` ; la seconde est obligatoire (CC-BY).
class EcranAPropos extends ConsumerWidget {
  const EcranAPropos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textes = Theme.of(context).textTheme;
    final corpus = ref.watch(versionCorpusProvider).value;

    // Le libellé des liens s'aligne sur le texte.
    const aligne = ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
    );
    Widget titre(String texte) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        header: true,
        child: Text(texte, style: textes.titleMedium),
      ),
    );
    Widget source(String site, String adresse) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: aligne,
        onPressed: () =>
            launchUrl(Uri.parse(adresse), mode: LaunchMode.externalApplication),
        child: Text(l10n.aProposVoirSource(site)),
      ),
    );

    return Scaffold(
      appBar: barreTitre(context, l10n.aProposTitre),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: const EdgeInsets.all(16) + marges,
          children: [
            titre(l10n.aProposTexteTitre),
            Text(l10n.aProposSegond),
            source('eBible.org', 'https://ebible.org/details.php?id=fraLSG'),
            const SizedBox(height: 8),
            Text(l10n.aProposOpenBible),
            Text(l10n.aProposOpenBibleDetail),
            source(
              'OpenBible.info',
              'https://www.openbible.info/labs/cross-references/',
            ),
            const SizedBox(height: 24),
            titre(l10n.aProposApplicationTitre),
            Text(l10n.aProposVersion(versionApplication)),
            if (corpus != null) Text(l10n.aProposCorpus(corpus)),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: aligne,
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: l10n.nomApplication,
                  applicationVersion: versionApplication,
                ),
                child: Text(l10n.aProposLicences),
              ),
            ),
            const SizedBox(height: 24),
            titre(l10n.aProposConfidentialite),
            Text(l10n.aProposConfidentialiteTexte),
          ],
        ),
      ),
    );
  }
}
