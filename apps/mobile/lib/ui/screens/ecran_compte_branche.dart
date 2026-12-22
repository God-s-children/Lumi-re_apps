import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../sync/client_api.dart';
import '../../sync/session_compte.dart';
import 'ecran_compte.dart';

/// Le client Google n'est pas dans cette version : il s'ajoute au déploiement,
/// avec `--dart-define=GOOGLE_WEB_CLIENT_ID=…`.
const clientGoogle = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

/// Écran Compte branché sur la session locale et, s'il y a un compte, sur l'API.
class EcranCompteBranche extends ConsumerWidget {
  const EcranCompteBranche({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionCompteProvider);
    return EcranCompte(
      connecte: session.connecte,
      autreCompte: session.autreCompte,
      reponsesAjoutees: session.reponsesAjoutees,
      indicateur: session.indicateur,
      connexionConfiguree: clientGoogle.isNotEmpty,
      onConnexion: () {},
      onDeconnexion: (garder) async {
        await _revoquer(session);
        final notifier = ref.read(sessionCompteProvider.notifier);
        await notifier.deconnecter();
        if (!garder) {
          await notifier.remplacer(
            ref
                .read(sessionCompteProvider)
                .copyWith(synchronises: {}, refuses: {}),
          );
        }
      },
      onExporter: () => _exporter(context, ref),
      onSupprimer: () => _supprimer(context, ref),
    );
  }

  Future<void> _revoquer(SessionCompte session) async {
    if (apiBase.isEmpty || session.refreshToken.isEmpty) return;
    try {
      await http.post(
        Uri.parse('$apiBase/v1/auth/deconnexion'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'refreshToken': session.refreshToken}),
      );
    } on Object {
      // Hors ligne : la session locale est quand même oubliée.
    }
  }

  ClientApi _client(WidgetRef ref) => ClientApi(
    session: () => ref.read(sessionCompteProvider),
    enregistrer: (suivante) =>
        ref.read(sessionCompteProvider.notifier).remplacer(suivante),
  );

  Future<void> _exporter(BuildContext context, WidgetRef ref) async {
    final messages = ScaffoldMessenger.of(context);
    final echec = AppLocalizations.of(context).compteEchecExport;
    List<int>? export;
    try {
      export = await _client(ref).exporterCompte();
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
    final notifier = ref.read(sessionCompteProvider.notifier);
    var supprime = false;
    try {
      supprime = await _client(ref).supprimerCompte();
    } on Object {
      // Pas de réseau : le compte existe toujours.
    }
    if (supprime) {
      await notifier.deconnecter();
    } else {
      messages.showSnackBar(SnackBar(content: Text(echec)));
    }
  }
}
