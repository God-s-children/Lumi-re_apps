import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client_salon.dart';
import 'session_compte.dart';

/// Un autre joueur : son prénom, jamais son courriel.
typedef Joueur = ({String compteId, String nom});

/// Les liens du compte (LUM-155). Une demande n'est pas encore un lien.
typedef Camarades = ({
  List<Joueur> camarades,
  List<Joueur> recues,
  List<Joueur> envoyees,
  List<Joueur> bloques,
});

typedef Invitation = ({String code, String livre, int niveau, String de});

final camaradesProvider = FutureProvider.autoDispose<Camarades>((ref) {
  ref.watch(sessionCompteProvider.select((session) => session.compteId));
  return ref.watch(clientSalonProvider).camarades();
}, retry: (_, _) => null);

/// Les invitations, relues tant qu'un écran les montre : un camarade peut
/// inviter pendant qu'on regarde.
final invitationsProvider = FutureProvider.autoDispose<List<Invitation>>((ref) {
  ref.watch(sessionCompteProvider.select((session) => session.compteId));
  final reprise = Timer(const Duration(seconds: 30), ref.invalidateSelf);
  ref.onDispose(reprise.cancel);
  return ref.watch(clientSalonProvider).invitations();
}, retry: (_, _) => null);

extension ClientCamarades on ClientSalon {
  Future<Camarades> camarades() async {
    final corps = await appeler('GET', '/v1/camarades');
    List<Joueur> liste(String nom) => [
      for (final joueur in corps[nom]! as List)
        if (joueur case {
          'compteId': final String compteId,
          'nom': final String nom,
        })
          (compteId: compteId, nom: nom),
    ];
    return (
      camarades: liste('camarades'),
      recues: liste('recues'),
      envoyees: liste('envoyees'),
      bloques: liste('bloques'),
    );
  }

  /// Propose, ou accepte si l'autre avait déjà proposé.
  Future<void> proposerCamarade(String compte) =>
      appeler('POST', '/v1/camarades', {'compte': compte});

  Future<void> refuserCamarade(String compte) =>
      appeler('POST', '/v1/camarades/$compte/refuser');

  /// Retire un camarade, ou reprend une demande envoyée.
  Future<void> retirerCamarade(String compte) =>
      appeler('DELETE', '/v1/camarades/$compte');

  Future<void> bloquer(String compte) =>
      appeler('POST', '/v1/blocages', {'compte': compte});

  Future<void> debloquer(String compte) =>
      appeler('DELETE', '/v1/blocages/$compte');

  Future<void> inviter(String code, String compte) =>
      appeler('POST', '/v1/parties/$code/inviter', {'compte': compte});

  Future<List<Invitation>> invitations() async {
    final corps = await appeler('GET', '/v1/invitations');
    return [
      for (final invitation in corps['invitations']! as List)
        if (invitation case {
          'code': final String code,
          'livre': final String livre,
          'niveau': final int niveau,
          'de': final String de,
        })
          (code: code, livre: livre, niveau: niveau, de: de),
    ];
  }
}
