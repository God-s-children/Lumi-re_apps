part of 'magasin.dart';

/// Le prénom montré : « Joueur » si Google n'en a pas donné.
const _prenom = "COALESCE(NULLIF(TRIM(u.given_name), ''), 'Joueur')";

/// Camarades, blocages et invitations (LUM-155).
extension MagasinCamarades on MagasinPostgres {
  /// Demande à [autre] de devenir camarade, ou accepte s'il l'avait déjà
  /// demandé. Rend `demande` ou `accepte`.
  Future<String> demanderCamarade(String moi, String autre) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'INSERT INTO liens (compte_a, compte_b, statut, demandeur) VALUES '
        '(LEAST(@moi::uuid, @autre::uuid), GREATEST(@moi::uuid, @autre::uuid), '
        "'demande', @moi::uuid) "
        'ON CONFLICT (compte_a, compte_b) DO UPDATE SET statut = '
        "CASE WHEN liens.demandeur = @moi::uuid THEN liens.statut ELSE 'accepte' END "
        'RETURNING statut',
      ),
      parameters: {'moi': moi, 'autre': autre},
    );
    return lignes.first.toColumnMap()['statut'] as String;
  }

  /// Accepte la demande de [autre]. Faux s'il n'y en a pas.
  Future<bool> accepterCamarade(String moi, String autre) async {
    final resultat = await _connexion.execute(
      Sql.named(
        "UPDATE liens SET statut = 'accepte' "
        'WHERE compte_a = LEAST(@moi::uuid, @autre::uuid) '
        'AND compte_b = GREATEST(@moi::uuid, @autre::uuid) '
        "AND statut = 'demande' AND demandeur = @autre::uuid",
      ),
      parameters: {'moi': moi, 'autre': autre},
    );
    return resultat.affectedRows > 0;
  }

  /// Efface le lien, accepté ou seulement demandé. Refuser ne touche qu'une
  /// demande ([demandeSeule]) : un camarade ne disparaît pas par erreur.
  Future<bool> effacerLien(
    String moi,
    String autre, {
    bool demandeSeule = false,
    Session? session,
  }) async {
    final resultat = await (session ?? _connexion).execute(
      Sql.named(
        'DELETE FROM liens '
        'WHERE compte_a = LEAST(@moi::uuid, @autre::uuid) '
        'AND compte_b = GREATEST(@moi::uuid, @autre::uuid)'
        "${demandeSeule ? " AND statut = 'demande'" : ''}",
      ),
      parameters: {'moi': moi, 'autre': autre},
    );
    return resultat.affectedRows > 0;
  }

  /// Bloquer sépare vraiment : le lien, la demande et les invitations entre
  /// les deux comptes disparaissent.
  Future<void> bloquer(String moi, String autre) =>
      _connexion.runTx((session) async {
        final deux = {'moi': moi, 'autre': autre};
        await session.execute(
          Sql.named(
            'INSERT INTO blocages (bloqueur, bloque) '
            'VALUES (@moi::uuid, @autre::uuid) ON CONFLICT DO NOTHING',
          ),
          parameters: deux,
        );
        await effacerLien(moi, autre, session: session);
        await session.execute(
          Sql.named(
            'DELETE FROM invitations '
            'WHERE (de = @moi::uuid AND invite = @autre::uuid) '
            'OR (de = @autre::uuid AND invite = @moi::uuid)',
          ),
          parameters: deux,
        );
      });

  Future<void> debloquer(String moi, String autre) => _connexion.execute(
    Sql.named(
      'DELETE FROM blocages '
      'WHERE bloqueur = @moi::uuid AND bloque = @autre::uuid',
    ),
    parameters: {'moi': moi, 'autre': autre},
  );

  /// Vrai si l'un des deux a bloqué l'autre.
  Future<bool> bloquesEntreEux(String moi, String autre) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT 1 FROM blocages '
        'WHERE (bloqueur = @moi::uuid AND bloque = @autre::uuid) '
        'OR (bloqueur = @autre::uuid AND bloque = @moi::uuid)',
      ),
      parameters: {'moi': moi, 'autre': autre},
    );
    return lignes.isNotEmpty;
  }

  /// Les comptes que [compte] a bloqués, et ceux qui l'ont bloqué.
  Future<Set<String>> bloquesAvec(String compte) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT bloque AS autre FROM blocages WHERE bloqueur = @compte::uuid '
        'UNION SELECT bloqueur FROM blocages WHERE bloque = @compte::uuid',
      ),
      parameters: {'compte': compte},
    );
    return {for (final l in lignes) '${l.toColumnMap()['autre']}'};
  }

  /// Vrai si [compte] et un joueur de la salle se sont bloqués, dans un sens
  /// ou dans l'autre.
  Future<bool> bloqueDansSalle(
    String salleId,
    String compte, {
    Session? session,
  }) async {
    final lignes = await (session ?? _connexion).execute(
      Sql.named(
        'SELECT 1 FROM salle_joueurs j JOIN blocages b '
        'ON (b.bloqueur = j.compte_id AND b.bloque = @compte::uuid) '
        'OR (b.bloque = j.compte_id AND b.bloqueur = @compte::uuid) '
        'WHERE j.salle_id = @salle::uuid LIMIT 1',
      ),
      parameters: {'salle': salleId, 'compte': compte},
    );
    return lignes.isNotEmpty;
  }

  Future<bool> sontCamarades(String moi, String autre) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT 1 FROM liens '
        'WHERE compte_a = LEAST(@moi::uuid, @autre::uuid) '
        'AND compte_b = GREATEST(@moi::uuid, @autre::uuid) '
        "AND statut = 'accepte'",
      ),
      parameters: {'moi': moi, 'autre': autre},
    );
    return lignes.isNotEmpty;
  }

  /// Camarades, demandes reçues et envoyées, comptes bloqués : prénoms et
  /// identifiants, jamais le courriel.
  Future<Map<String, List<Map<String, Object?>>>> camaradesDe(
    String moi,
  ) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT CASE '
        "WHEN l.statut = 'accepte' THEN 'camarades' "
        "WHEN l.demandeur = @moi::uuid THEN 'envoyees' ELSE 'recues' END "
        'AS liste, u.id, $_prenom AS nom '
        'FROM liens l JOIN users u ON u.id = '
        'CASE WHEN l.compte_a = @moi::uuid THEN l.compte_b ELSE l.compte_a END '
        'WHERE @moi::uuid IN (l.compte_a, l.compte_b) '
        "UNION ALL SELECT 'bloques', u.id, $_prenom "
        'FROM blocages b JOIN users u ON u.id = b.bloque '
        'WHERE b.bloqueur = @moi::uuid '
        'ORDER BY nom, id',
      ),
      parameters: {'moi': moi},
    );
    final listes = <String, List<Map<String, Object?>>>{
      'camarades': [],
      'recues': [],
      'envoyees': [],
      'bloques': [],
    };
    for (final ligne in lignes.map((l) => l.toColumnMap())) {
      listes[ligne['liste']]!.add({
        'compteId': '${ligne['id']}',
        'nom': ligne['nom'],
      });
    }
    return listes;
  }

  Future<void> inviter({
    required String salleId,
    required String de,
    required String invite,
  }) => _connexion.execute(
    Sql.named(
      'INSERT INTO invitations (salle_id, invite, de) '
      'VALUES (@salle::uuid, @invite::uuid, @de::uuid) ON CONFLICT DO NOTHING',
    ),
    parameters: {'salle': salleId, 'invite': invite, 'de': de},
  );

  /// Invitations qui mènent encore à une salle en attente, avec une place.
  Future<List<Map<String, Object?>>> invitationsDe(
    String moi,
    DateTime quand,
  ) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT s.code, s.livre, s.niveau, $_prenom AS de '
        'FROM invitations i JOIN salles s ON s.id = i.salle_id '
        'JOIN users u ON u.id = i.de '
        "WHERE i.invite = @moi::uuid AND s.statut = 'attente' "
        'AND s.expire_le > @quand AND s.places > '
        '(SELECT COUNT(*) FROM salle_joueurs j WHERE j.salle_id = s.id) '
        'ORDER BY s.creee_le DESC',
      ),
      parameters: {'moi': moi, 'quand': quand.toUtc()},
    );
    return [
      for (final ligne in lignes.map((l) => l.toColumnMap()))
        {
          'code': ligne['code'],
          'livre': ligne['livre'],
          'niveau': _entier(ligne['niveau']),
          'de': ligne['de'],
        },
    ];
  }
}
