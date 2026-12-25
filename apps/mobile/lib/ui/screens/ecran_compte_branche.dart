import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../sync/connexion_compte.dart';
import '../../sync/session_compte.dart';
import '../../sync/synchroniseur.dart';
import '../camarades/camarades.dart';
import 'ecran_compte.dart';

/// Écran Compte branché sur la session locale et, s'il y a un compte, sur
/// l'API (LUM-146).
class EcranCompteBranche extends ConsumerWidget {
  const EcranCompteBranche({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionCompteProvider);
    return EcranCompte(
      connecte: session.connecte,
      aReconnecter: session.aReconnecter,
      autreCompte: session.autreCompte,
      reponsesAjoutees: session.reponsesAjoutees,
      indicateur: session.indicateur,
      occupe: ref.watch(connexionCompteProvider),
      connexionConfiguree: ref.watch(jetonGoogleProvider) != null,
      onConnexion: () => _connecter(context, ref),
      onEffacerPuisConnecter: () => _effacerPuisConnecter(context, ref),
      onAbandonner: () =>
          ref.read(connexionCompteProvider.notifier).abandonner(),
      onDeconnexion: (garder) => _deconnecter(context, ref, garder: garder),
      onExporter: () => _exporter(context, ref),
      onSupprimer: () => _supprimer(context, ref),
      suite: session.connecte ? const SectionCamarades() : null,
    );
  }

  Future<void> _connecter(BuildContext context, WidgetRef ref) async {
    final messages = ScaffoldMessenger.of(context);
    final echec = AppLocalizations.of(context).compteEchecConnexion;
    final issue = await ref.read(connexionCompteProvider.notifier).connecter();
    if (issue == IssueConnexion.echec) {
      messages.showSnackBar(SnackBar(content: Text(echec)));
    }
  }

  Future<void> _effacerPuisConnecter(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final messages = ScaffoldMessenger.of(context);
    final echec = AppLocalizations.of(context).compteEchecEffacement;
    try {
      await ref.read(connexionCompteProvider.notifier).effacerPuisConnecter();
    } on Object {
      messages.showSnackBar(SnackBar(content: Text(echec)));
    }
  }

  Future<void> _deconnecter(
    BuildContext context,
    WidgetRef ref, {
    required bool garder,
  }) async {
    final messages = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final connexion = ref.read(connexionCompteProvider.notifier);
    try {
      if (!garder) {
        final perdues = await connexion.reponsesNonEnvoyees();
        if (perdues == null || !context.mounted) return;
        if (perdues > 0 &&
            !await EcranCompte.confirmer(
              context,
              l10n.compteNonEnvoyees(perdues),
            )) {
          return;
        }
      }
      await connexion.deconnecter(garder: garder);
    } on Object {
      messages.showSnackBar(
        SnackBar(content: Text(l10n.compteEchecEffacement)),
      );
    }
  }

  Future<void> _exporter(BuildContext context, WidgetRef ref) async {
    final messages = ScaffoldMessenger.of(context);
    final echec = AppLocalizations.of(context).compteEchecExport;
    List<int>? export;
    try {
      export = await ref.read(clientApiProvider).exporterCompte();
    } on Object {
      // Pas de réseau : même message qu'un refus du serveur.
    }
    if (export == null) {
      messages.showSnackBar(SnackBar(content: Text(echec)));
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(export),
            name: 'lumiere-compte.json',
            mimeType: 'application/json',
          ),
        ],
      ),
    );
  }

  /// Ne déconnecte que si le serveur a confirmé : sinon, on croirait le
  /// compte supprimé alors qu'il existe encore.
  Future<void> _supprimer(BuildContext context, WidgetRef ref) async {
    final messages = ScaffoldMessenger.of(context);
    final echec = AppLocalizations.of(context).compteEchecSuppression;
    final connexion = ref.read(connexionCompteProvider.notifier);
    var supprime = false;
    try {
      supprime = await connexion.supprimer();
    } on Object {
      // Pas de réseau : le compte existe toujours.
    }
    if (!supprime) {
      messages.showSnackBar(SnackBar(content: Text(echec)));
    }
  }
}
