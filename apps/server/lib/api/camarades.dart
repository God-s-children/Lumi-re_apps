part of 'api.dart';

/// Camarades, blocages et invitations (LUM-155).
extension on ApiLumiere {
  /// Les deux comptes d'une demande : celui qui appelle, et [autre], qui doit
  /// exister et ne pas être lui-même.
  Future<Object> _paire(Request requete, Object? autre) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    if (!_debitUtilisateur(jeton)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    if (autre is! String || !_uuid(autre)) {
      return _erreur(400, 'requete', 'compte est requis.');
    }
    if (autre.toLowerCase() == jeton.userId) {
      return _erreur(400, 'soi_meme', 'Choisissez un autre joueur.');
    }
    if (await magasin.utilisateurParId(autre) == null) {
      return _erreur(404, 'compte_inconnu', 'Ce compte n\'existe plus.');
    }
    return (moi: jeton.userId, autre: autre);
  }

  Future<Object> _paireDuCorps(Request requete) async {
    final corps = await _corps(requete);
    if (corps is Response) return corps;
    return _paire(requete, (corps as Map<String, Object?>)['compte']);
  }

  Response get _aucuneDemande =>
      _erreur(404, 'demande_inconnue', 'Cette demande n\'existe plus.');

  Response get _refusBlocage =>
      _erreur(409, 'bloque', 'Ce n\'est pas possible avec ce joueur.');

  Future<Response> _camarades(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    if (!_debitUtilisateur(session as JetonAcces)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    return _json(200, await magasin.camaradesDe(session.userId));
  }

  Future<Response> _demander(Request requete) async {
    final paire = await _paireDuCorps(requete);
    if (paire is! ({String moi, String autre})) return paire as Response;
    if (await magasin.bloquesEntreEux(paire.moi, paire.autre)) {
      return _refusBlocage;
    }
    return _json(200, {
      'statut': await magasin.demanderCamarade(paire.moi, paire.autre),
    });
  }

  Future<Response> _accepter(Request requete, String compte) async {
    final paire = await _paire(requete, compte);
    if (paire is! ({String moi, String autre})) return paire as Response;
    return await magasin.accepterCamarade(paire.moi, paire.autre)
        ? _json(200, {'statut': 'accepte'})
        : _aucuneDemande;
  }

  Future<Response> _refuser(Request requete, String compte) async {
    final paire = await _paire(requete, compte);
    if (paire is! ({String moi, String autre})) return paire as Response;
    return await magasin.effacerLien(paire.moi, paire.autre, demandeSeule: true)
        ? _json(200, {'ok': true})
        : _aucuneDemande;
  }

  Future<Response> _retirer(Request requete, String compte) async {
    final paire = await _paire(requete, compte);
    if (paire is! ({String moi, String autre})) return paire as Response;
    await magasin.effacerLien(paire.moi, paire.autre);
    return _json(200, {'ok': true});
  }

  Future<Response> _bloquer(Request requete) async {
    final paire = await _paireDuCorps(requete);
    if (paire is! ({String moi, String autre})) return paire as Response;
    await magasin.bloquer(paire.moi, paire.autre);
    return _json(200, {'ok': true});
  }

  Future<Response> _debloquer(Request requete, String compte) async {
    final paire = await _paire(requete, compte);
    if (paire is! ({String moi, String autre})) return paire as Response;
    await magasin.debloquer(paire.moi, paire.autre);
    return _json(200, {'ok': true});
  }

  /// Invite un camarade dans une salle qui attend encore.
  Future<Response> _inviter(Request requete, String code) async {
    final paire = await _paireDuCorps(requete);
    if (paire is! ({String moi, String autre})) return paire as Response;
    final salle = await magasin.salleParCode(normaliserCode(code));
    final refus = _refusSalle(salle);
    if (refus != null) return refus;
    if (!await magasin.estMembre(salle!.id, paire.moi)) {
      return _erreur(403, 'interdit', 'Vous n\'êtes pas dans cette salle.');
    }
    if (salle.statut != 'attente') {
      return _erreur(409, 'en_cours', 'La partie a déjà commencé.');
    }
    if (!await magasin.sontCamarades(paire.moi, paire.autre)) {
      return _erreur(403, 'pas_camarade', 'Invitez seulement vos camarades.');
    }
    await magasin.inviter(
      salleId: salle.id,
      de: paire.moi,
      invite: paire.autre,
    );
    return _json(200, {'ok': true});
  }

  Future<Response> _invitations(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    if (!_debitUtilisateur(session as JetonAcces)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    return _json(200, {
      'invitations': await magasin.invitationsDe(session.userId, maintenant()),
    });
  }
}
