import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/couche_donnees.dart';
import '../../providers/livre.dart';
import '../../sauvegarde/fichiers.dart';
import '../../sauvegarde/sauvegarde.dart';

/// Dans les paramètres : garder sa progression dans un fichier, et la
/// retrouver sur un autre appareil ou après un navigateur vidé (LUM-100).
class SectionSauvegarde extends ConsumerStatefulWidget {
  const SectionSauvegarde({super.key});

  @override
  ConsumerState<SectionSauvegarde> createState() => _SectionSauvegardeState();
}

class _SectionSauvegardeState extends ConsumerState<SectionSauvegarde> {
  /// Un export ou un import à la fois.
  bool _occupe = false;

  Future<void> _exporter() async {
    final donnees = await ref.read(coucheDonneesProvider.future);
    final maintenant = DateTime.now();
    await ref
        .read(fichiersProvider)
        .donner(
          exporterSauvegarde(await donnees.events.all(), date: maintenant),
          nomFichierSauvegarde(maintenant),
        );
  }

  Future<String?> _importer(AppLocalizations l10n) async {
    final octets = await ref.read(fichiersProvider).choisir();
    if (octets == null) return null;
    final donnees = await ref.read(coucheDonneesProvider.future);
    final int ajoutees;
    try {
      ajoutees = await importerSauvegarde(octets, donnees.events);
    } on SauvegardeRefusee catch (refus) {
      return switch (refus.motif) {
        MotifRefus.illisible => l10n.sauvegardeIllisible,
        MotifRefus.versionInconnue => l10n.sauvegardeVersionInconnue,
      };
    }
    if (mounted) {
      // Les écrans déjà ouverts relisent la progression.
      ref
        ..invalidate(etatDuLivreProvider)
        ..invalidate(revisionsProposeesProvider)
        ..invalidate(catalogueProvider);
    }
    return l10n.sauvegardeImportee(ajoutees);
  }

  /// Lance [action] et affiche le message qu'elle renvoie, ou [echec].
  Future<void> _lancer(
    Future<String?> Function() action, {
    required String echec,
  }) async {
    final messages = ScaffoldMessenger.of(context);
    setState(() => _occupe = true);
    String? message;
    try {
      message = await action();
    } on Object {
      message = echec;
    }
    if (mounted) setState(() => _occupe = false);
    if (message != null) {
      messages.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Son propre nœud : sinon le titre englobe toute la section.
        Semantics(
          container: true,
          header: true,
          child: Text(
            l10n.sauvegardeTitre,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        ListTile(
          enabled: !_occupe,
          leading: const Icon(Icons.save_alt),
          title: Text(l10n.sauvegardeExporter),
          subtitle: Text(l10n.sauvegardeExporterDetail),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          onTap: () => _lancer(() async {
            await _exporter();
            return null;
          }, echec: l10n.sauvegardeEchecExport),
        ),
        ListTile(
          enabled: !_occupe,
          leading: const Icon(Icons.settings_backup_restore),
          title: Text(l10n.sauvegardeImporter),
          subtitle: Text(l10n.sauvegardeImporterDetail),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          onTap: () =>
              _lancer(() => _importer(l10n), echec: l10n.sauvegardeEchecImport),
        ),
      ],
    );
  }
}
