import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../partie/session_partie.dart';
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
    final partie = ref.watch(sessionPartieProvider);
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
            ref.read(sessionCompteProvider).copyWith(synchronises: {}),
          );
        }
      },
      onExporter: () => _exporter(session),
      onSupprimer: () => _supprimer(ref, session),
      suite: _Camarades(etat: partie),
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

  Future<void> _exporter(SessionCompte session) async {
    if (apiBase.isEmpty || !session.connecte) return;
    final reponse = await http.get(
      Uri.parse('$apiBase/v1/compte/export'),
      headers: {'authorization': 'Bearer ${session.accessToken}'},
    );
    if (reponse.statusCode != 200) return;
    await Share.shareXFiles([
      XFile.fromData(
        reponse.bodyBytes,
        name: 'lumiere-compte.json',
        mimeType: 'application/json',
      ),
    ]);
  }

  Future<void> _supprimer(WidgetRef ref, SessionCompte session) async {
    if (apiBase.isNotEmpty && session.connecte) {
      await http.delete(
        Uri.parse('$apiBase/v1/compte'),
        headers: {'authorization': 'Bearer ${session.accessToken}'},
      );
    }
    await ref.read(sessionCompteProvider.notifier).deconnecter();
    await ref.read(sessionPartieProvider.notifier).effacerCompte();
  }
}

class _Camarades extends ConsumerWidget {
  const _Camarades({required this.etat});

  final EtatPartie etat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.read(sessionPartieProvider.notifier);
    final demandes = session.carnet.demandesRecues(etat.compteId);
    final amis = session.carnet.camaradesDe(etat.compteId);
    if (demandes.isEmpty && amis.isEmpty) return const SizedBox.shrink();
    String nom(String id) => etat.noms[id] ?? id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Camarades', style: Theme.of(context).textTheme.titleMedium),
        for (final id in demandes) ...[
          Text('${nom(id)} vous propose de devenir camarades.'),
          Row(
            children: [
              TextButton(
                onPressed: () => session.accepterCamarade(id),
                child: const Text('Accepter'),
              ),
              TextButton(
                onPressed: () => session.refuserCamarade(id),
                child: const Text('Refuser'),
              ),
            ],
          ),
        ],
        for (final id in amis)
          Row(
            children: [
              Expanded(child: Text(nom(id))),
              TextButton(
                onPressed: () => session.retirerCamarade(id),
                child: const Text('Retirer'),
              ),
              TextButton(
                onPressed: () => session.bloquer(id),
                child: const Text('Bloquer'),
              ),
            ],
          ),
      ],
    );
  }
}
