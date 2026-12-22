import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_layer.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../providers/couche_donnees.dart';
import '../../providers/livre.dart';
import '../../providers/outils_test.dart';
import '../../series/session_serie.dart';

/// Remet [idLivre] à zéro (PROG-12) : un événement de plus au journal, rien
/// n'y est effacé. La série en cours du livre n'est plus à reprendre.
Future<void> recommencerLivre(
  DataLayer donnees,
  String idLivre, {
  required DateTime maintenant,
}) async {
  final etat = await donnees.events.etatDuLivre(idLivre);
  // Le journal se lit dans l'ordre des dates : si l'horloge de l'appareil a
  // reculé, la remise à zéro doit quand même venir après les réponses.
  var date = maintenant.toUtc();
  for (final e in etat.events) {
    if (!e.occurredAt.isBefore(date)) {
      date = e.occurredAt.toUtc().add(const Duration(milliseconds: 1));
    }
  }
  final manifeste = await donnees.corpus.manifest();
  await donnees.events.append(
    bookReset(idLivre, (
      eventId: newEventId(),
      profileId: profilLocal,
      deviceId: appareilLocal,
      occurredAt: date,
      corpusVersion: manifeste.corpusVersion,
      generatorVersion: generatorVersion,
    )),
  );
  for (final serie in etat.series.values.where((s) => s.isInProgress)) {
    try {
      await donnees.series.delete(serie.seriesId);
    } on Object {
      // Le livre est déjà remis à zéro : une série oubliée dans le magasin
      // ne se reprend plus.
    }
  }
}

/// Dans les paramètres : recommencer un livre à zéro, après deux
/// confirmations (PROG-12, LUM-102). Seuls les livres commencés sont
/// proposés.
class RecommencerLivre extends ConsumerWidget {
  const RecommencerLivre({super.key});

  Future<void> _demander(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    void dire(String texte) =>
        messages.showSnackBar(SnackBar(content: Text(texte)));
    try {
      final donnees = await ref.read(coucheDonneesProvider.future);
      final etat = await donnees.events.etat();
      final commences = [
        for (final livre in await donnees.corpus.books())
          if (etat.books[livre.id] case final e?)
            if (e.seen.isNotEmpty || e.series.isNotEmpty) livre,
      ];
      if (commences.isEmpty) return dire(l10n.reinitAucun);
      if (!context.mounted) return;
      final livre = await showDialog<Book>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(l10n.reinitChoix),
          children: [
            for (final livre in commences)
              SimpleDialogOption(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                onPressed: () => Navigator.pop(context, livre),
                child: Text(livre.shortName),
              ),
          ],
        ),
      );
      if (livre == null) return;

      var confirmation = const ResetConfirmation.none();
      for (final (titre, texte, bouton) in [
        (
          l10n.reinitQuestion(livre.shortName),
          l10n.reinitExplication,
          l10n.reinitContinuer,
        ),
        (
          l10n.reinitSeconde(livre.shortName),
          l10n.reinitSecondeExplication,
          l10n.reinitEffacer,
        ),
      ]) {
        if (!context.mounted) return;
        final oui = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(titre),
            content: Text(texte),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.reinitAnnuler),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(bouton),
              ),
            ],
          ),
        );
        if (oui != true) return;
        confirmation = confirmation.confirm(livre.id);
      }
      if (!confirmation.isConfirmed || !context.mounted) return;

      await recommencerLivre(
        donnees,
        livre.id,
        maintenant: ref.read(horlogeProvider)(),
      );
      if (context.mounted) {
        // Les écrans déjà ouverts relisent la progression.
        ref
          ..invalidate(etatDuLivreProvider)
          ..invalidate(revisionsProposeesProvider)
          ..invalidate(catalogueProvider);
      }
      dire(l10n.reinitFait(livre.shortName));
    } on Object {
      dire(l10n.reinitEchec);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.restart_alt),
      title: Text(l10n.reinitTitre),
      subtitle: Text(l10n.reinitDetail),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      onTap: () => _demander(context, ref),
    );
  }
}
