import 'dart:convert';
import 'dart:typed_data';

import 'package:postgres/postgres.dart';

/// Un utilisateur du serveur.
class Utilisateur {
  const Utilisateur({
    required this.id,
    required this.googleSub,
    required this.email,
    this.nomAffiche = 'Joueur',
  });

  final String id;
  final String googleSub;
  final String email;

  /// Prénom montré aux autres joueurs. Jamais le courriel.
  final String nomAffiche;
}

/// Un appareil relié à un compte.
class Appareil {
  const Appareil({
    required this.id,
    required this.userId,
    required this.platform,
  });

  final String id;
  final String userId;
  final String platform;
}

/// Jeton de rafraîchissement déjà enregistré.
class JetonRafraichissement {
  const JetonRafraichissement({
    required this.id,
    required this.userId,
    required this.deviceId,
    required this.expiresAt,
    required this.revokedAt,
  });

  final String id;
  final String userId;
  final String deviceId;
  final DateTime expiresAt;
  final DateTime? revokedAt;

  bool get revoque => revokedAt != null;
}

/// Résultat d'un envoi d'événements.
class ResultatEnvoi {
  const ResultatEnvoi({
    required this.acceptes,
    required this.ignores,
    required this.dernierSeq,
    required this.conflits,
    this.idsEnConflit = const [],
  });

  final int acceptes;
  final int ignores;
  final int dernierSeq;
  final int conflits;

  /// `event_id` du lot déjà pris par un autre compte.
  final List<String> idsEnConflit;
}

/// Une page d'événements, dans l'ordre de `server_seq`.
class PageEvenements {
  const PageEvenements({
    required this.evenements,
    required this.prochainSeq,
    required this.encore,
  });

  final List<Map<String, Object?>> evenements;
  final int prochainSeq;
  final bool encore;
}

/// Accès paramétré à PostgreSQL (LUM-142). Aucune requête n'est construite
/// par concaténation de valeurs venues de l'extérieur.
class MagasinPostgres {
  MagasinPostgres(this._connexion);

  final Connection _connexion;

  Future<bool> repond() async {
    final lignes = await _connexion.execute('SELECT 1 AS ok');
    return lignes.isNotEmpty;
  }

  Future<Utilisateur> utilisateurParGoogle({
    required String id,
    required String googleSub,
    required String email,
    String nomAffiche = 'Joueur',
  }) async {
    await _connexion.execute(
      Sql.named(
        'INSERT INTO users (id, google_sub, email, given_name) '
        'VALUES (@id::uuid, @sub, @email, @nom) '
        'ON CONFLICT (google_sub) DO NOTHING',
      ),
      parameters: {
        'id': id,
        'sub': googleSub,
        'email': email,
        'nom': nomAffiche,
      },
    );
    if (nomAffiche.isNotEmpty && nomAffiche != 'Joueur') {
      await _connexion.execute(
        Sql.named('UPDATE users SET given_name = @nom WHERE google_sub = @sub'),
        parameters: {'nom': nomAffiche, 'sub': googleSub},
      );
    }
    final ligne = (await _connexion.execute(
      Sql.named(
        'SELECT id, google_sub, email, given_name FROM users WHERE google_sub = @sub',
      ),
      parameters: {'sub': googleSub},
    )).first.toColumnMap();
    return _utilisateur(ligne);
  }

  Future<Utilisateur?> utilisateurParId(String id) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT id, google_sub, email, given_name FROM users WHERE id = @id::uuid',
      ),
      parameters: {'id': id},
    );
    if (lignes.isEmpty) return null;
    return _utilisateur(lignes.first.toColumnMap());
  }

  Utilisateur _utilisateur(Map<String, dynamic> ligne) {
    final nom = '${ligne['given_name'] ?? ''}'.trim();
    return Utilisateur(
      id: '${ligne['id']}',
      googleSub: ligne['google_sub'] as String,
      email: ligne['email'] as String,
      nomAffiche: nom.isEmpty ? 'Joueur' : nom,
    );
  }

  Future<Appareil> creerAppareil({
    required String id,
    required String userId,
    required String platform,
  }) async {
    await _connexion.execute(
      Sql.named(
        'INSERT INTO devices (id, user_id, platform, last_seen_at) '
        'VALUES (@id::uuid, @user::uuid, @platform, now())',
      ),
      parameters: {'id': id, 'user': userId, 'platform': platform},
    );
    return Appareil(id: id, userId: userId, platform: platform);
  }

  Future<void> enregistrerRafraichissement({
    required String id,
    required String userId,
    required String deviceId,
    required Uint8List hash,
    required DateTime expiresAt,
  }) async {
    await _connexion.execute(
      Sql.named(
        'INSERT INTO refresh_tokens '
        '(id, user_id, device_id, token_hash, expires_at) '
        'VALUES (@id::uuid, @user::uuid, @device::uuid, @hash, @expires)',
      ),
      parameters: {
        'id': id,
        'user': userId,
        'device': deviceId,
        'hash': hash,
        'expires': expiresAt,
      },
    );
  }

  Future<JetonRafraichissement?> jetonParHash(Uint8List hash) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT id, user_id, device_id, expires_at, revoked_at '
        'FROM refresh_tokens WHERE token_hash = @hash',
      ),
      parameters: {'hash': hash},
    );
    if (lignes.isEmpty) return null;
    final ligne = lignes.first.toColumnMap();
    return JetonRafraichissement(
      id: '${ligne['id']}',
      userId: '${ligne['user_id']}',
      deviceId: '${ligne['device_id']}',
      expiresAt: _date(ligne['expires_at']),
      revokedAt: ligne['revoked_at'] == null
          ? null
          : _date(ligne['revoked_at']),
    );
  }

  Future<void> revoquerJeton(String id) async {
    await _connexion.execute(
      Sql.named(
        'UPDATE refresh_tokens SET revoked_at = now() WHERE id = @id::uuid',
      ),
      parameters: {'id': id},
    );
  }

  /// Remplace le jeton [ancienId] par un nouveau, en une transaction.
  /// `false` si l'ancien vient d'être révoqué : de deux rafraîchissements
  /// simultanés avec le même jeton, un seul réussit (LUM-143).
  Future<bool> tournerJeton({
    required String ancienId,
    required String nouvelId,
    required String userId,
    required String deviceId,
    required Uint8List hash,
    required DateTime expiresAt,
  }) => _connexion.runTx((session) async {
    final revoque = await session.execute(
      Sql.named(
        'UPDATE refresh_tokens SET revoked_at = now(), replaced_by = @suivant::uuid '
        'WHERE id = @id::uuid AND revoked_at IS NULL',
      ),
      parameters: {'id': ancienId, 'suivant': nouvelId},
    );
    if (revoque.affectedRows == 0) return false;
    await session.execute(
      Sql.named(
        'INSERT INTO refresh_tokens '
        '(id, user_id, device_id, token_hash, expires_at) '
        'VALUES (@id::uuid, @user::uuid, @device::uuid, @hash, @expires)',
      ),
      parameters: {
        'id': nouvelId,
        'user': userId,
        'device': deviceId,
        'hash': hash,
        'expires': expiresAt,
      },
    );
    return true;
  });

  /// Révoque tous les jetons encore valides de l'appareil (réutilisation
  /// d'un jeton déjà révoqué, LUM-143).
  Future<void> revoquerChaine(String deviceId) async {
    await _connexion.execute(
      Sql.named(
        'UPDATE refresh_tokens SET revoked_at = now() '
        'WHERE device_id = @device::uuid AND revoked_at IS NULL',
      ),
      parameters: {'device': deviceId},
    );
  }

  Future<int> compterJetonsActifs(String deviceId) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT COUNT(*) AS n FROM refresh_tokens '
        'WHERE device_id = @device::uuid AND revoked_at IS NULL',
      ),
      parameters: {'device': deviceId},
    );
    return _entier(lignes.first.toColumnMap()['n']);
  }

  Future<ResultatEnvoi> insererEvenements({
    required String userId,
    required List<Map<String, Object?>> evenements,
  }) async {
    var acceptes = 0;
    var ignores = 0;
    final idsEnConflit = <String>[];
    await _connexion.runTx((session) async {
      for (final evenement in evenements) {
        final id = evenement['event_id'] as String;
        final existant = await session.execute(
          Sql.named('SELECT user_id FROM events WHERE event_id = @id::uuid'),
          parameters: {'id': id},
        );
        if (existant.isNotEmpty) {
          final proprietaire = '${existant.first.toColumnMap()['user_id']}';
          if (proprietaire == userId) {
            ignores++;
          } else {
            idsEnConflit.add(id);
          }
          continue;
        }
        await session.execute(
          Sql.named(
            'INSERT INTO events (event_id, user_id, type, book_id, occurred_at, payload) '
            'VALUES (@id::uuid, @user::uuid, @type, @book, @quand, @payload::jsonb)',
          ),
          parameters: {
            'id': id,
            'user': userId,
            'type': evenement['type'],
            'book': evenement['book_id'],
            'quand': DateTime.parse(evenement['occurred_at']! as String)
                .toUtc(),
            'payload': jsonEncode(evenement),
          },
        );
        acceptes++;
      }
    });
    final dernier = await _connexion.execute(
      Sql.named(
        'SELECT COALESCE(MAX(server_seq), 0) AS n FROM events WHERE user_id = @user::uuid',
      ),
      parameters: {'user': userId},
    );
    return ResultatEnvoi(
      acceptes: acceptes,
      ignores: ignores,
      dernierSeq: _entier(dernier.first.toColumnMap()['n']),
      conflits: idsEnConflit.length,
      idsEnConflit: idsEnConflit,
    );
  }

  Future<PageEvenements> evenementsDepuis({
    required String userId,
    required int depuis,
    required int limite,
  }) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT server_seq, payload FROM events '
        'WHERE user_id = @user::uuid AND server_seq > @depuis '
        'ORDER BY server_seq LIMIT @limite',
      ),
      parameters: {'user': userId, 'depuis': depuis, 'limite': limite + 1},
    );
    final encore = lignes.length > limite;
    final page = lignes.take(limite).toList();
    final evenements = [
      for (final ligne in page) _objetJson(ligne.toColumnMap()['payload']),
    ];
    final prochain = page.isEmpty
        ? depuis
        : _entier(page.last.toColumnMap()['server_seq']);
    return PageEvenements(
      evenements: evenements,
      prochainSeq: prochain,
      encore: encore,
    );
  }

  Future<void> supprimerCompte(String userId) async {
    await _connexion.execute(
      Sql.named('DELETE FROM users WHERE id = @id::uuid'),
      parameters: {'id': userId},
    );
  }

  Future<Map<String, Object?>> exporter(String userId) async {
    final utilisateur = await _connexion.execute(
      Sql.named(
        'SELECT id, google_sub, email, created_at FROM users WHERE id = @id::uuid',
      ),
      parameters: {'id': userId},
    );
    final appareils = await _connexion.execute(
      Sql.named(
        'SELECT id, platform, created_at FROM devices WHERE user_id = @id::uuid',
      ),
      parameters: {'id': userId},
    );
    final evenements = await _connexion.execute(
      Sql.named(
        'SELECT payload FROM events WHERE user_id = @id::uuid ORDER BY server_seq',
      ),
      parameters: {'id': userId},
    );
    final ligne = utilisateur.first.toColumnMap();
    return {
      'utilisateur': {
        'id': '${ligne['id']}',
        'googleSub': ligne['google_sub'],
        'email': ligne['email'],
        'createdAt': _date(ligne['created_at']).toIso8601String(),
      },
      'appareils': [
        for (final a in appareils)
          {
            'id': '${a.toColumnMap()['id']}',
            'platform': a.toColumnMap()['platform'],
          },
      ],
      'evenements': [
        for (final e in evenements) _objetJson(e.toColumnMap()['payload']),
      ],
    };
  }

  Future<int> compterLignes(String table, String userId) async {
    final sql = switch (table) {
      'users' => 'SELECT COUNT(*) AS n FROM users WHERE id = @id::uuid',
      'devices' =>
        'SELECT COUNT(*) AS n FROM devices WHERE user_id = @id::uuid',
      'refresh_tokens' =>
        'SELECT COUNT(*) AS n FROM refresh_tokens WHERE user_id = @id::uuid',
      'events' => 'SELECT COUNT(*) AS n FROM events WHERE user_id = @id::uuid',
      _ => throw ArgumentError(table),
    };
    final lignes = await _connexion.execute(
      Sql.named(sql),
      parameters: {'id': userId},
    );
    return _entier(lignes.first.toColumnMap()['n']);
  }

  Future<void> vider() async {
    await _connexion.execute(
      'TRUNCATE salle_creations, salle_joueurs, salles, refresh_tokens, events, devices, users RESTART IDENTITY CASCADE',
    );
  }

  Future<int> creationsDepuis(String userId, DateTime depuis) async {
    final lignes = await _connexion.execute(
      Sql.named(
        'SELECT COUNT(*) AS n FROM salle_creations '
        'WHERE compte_id = @id::uuid AND creee_le >= @depuis',
      ),
      parameters: {'id': userId, 'depuis': depuis.toUtc()},
    );
    return _entier(lignes.first.toColumnMap()['n']);
  }

  Future<Set<String>> codesOuverts() async {
    final lignes = await _connexion.execute(
      "SELECT code FROM salles WHERE statut IN ('attente', 'enCours')",
    );
    return {for (final ligne in lignes) ligne.toColumnMap()['code'] as String};
  }

  Future<void> creerSalle({
    required String id,
    required String code,
    required String hoteId,
    required String nomHote,
    required String livre,
    required int niveau,
    required int places,
    required int graine,
    required DateTime creeeLe,
    required DateTime expireLe,
  }) async {
    await _connexion.runTx((session) async {
      await session.execute(
        Sql.named(
          'INSERT INTO salles '
          '(id, code, hote_id, livre, niveau, places, statut, graine, creee_le, expire_le) '
          'VALUES (@id::uuid, @code, @hote::uuid, @livre, @niveau, @places, '
          "'attente', @graine, @creee, @expire)",
        ),
        parameters: {
          'id': id,
          'code': code,
          'hote': hoteId,
          'livre': livre,
          'niveau': niveau,
          'places': places,
          'graine': graine,
          'creee': creeeLe.toUtc(),
          'expire': expireLe.toUtc(),
        },
      );
      await session.execute(
        Sql.named(
          'INSERT INTO salle_joueurs (salle_id, compte_id, nom_affiche, rejoint_le) '
          'VALUES (@salle::uuid, @compte::uuid, @nom, @quand)',
        ),
        parameters: {
          'salle': id,
          'compte': hoteId,
          'nom': nomHote,
          'quand': creeeLe.toUtc(),
        },
      );
      await session.execute(
        Sql.named(
          'INSERT INTO salle_creations (compte_id, creee_le) '
          'VALUES (@compte::uuid, @quand)',
        ),
        parameters: {'compte': hoteId, 'quand': creeeLe.toUtc()},
      );
    });
  }

  Future<Salle?> salleParCode(String code) => _salleParCode(_connexion, code);

  /// Verrouille la salle le temps de [action], pour que deux arrivées
  /// simultanées ne prennent pas la même dernière place.
  Future<T?> avecSalleVerrouillee<T>(
    String code,
    Future<T> Function(Session session, Salle salle) action,
  ) {
    return _connexion.runTx((session) async {
      final salle = await _salleParCode(session, code, verrou: true);
      if (salle == null) return null;
      return action(session, salle);
    });
  }

  Future<Salle?> _salleParCode(
    Session session,
    String code, {
    bool verrou = false,
  }) async {
    final lignes = await session.execute(
      Sql.named(
        'SELECT id, code, hote_id, livre, niveau, places, statut, graine, '
        'creee_le, expire_le FROM salles WHERE code = @code '
        "AND statut IN ('attente', 'enCours', 'annulee', 'terminee') "
        'ORDER BY creee_le DESC LIMIT 1${verrou ? ' FOR UPDATE' : ''}',
      ),
      parameters: {'code': code},
    );
    if (lignes.isEmpty) return null;
    return _salle(lignes.first.toColumnMap());
  }

  Future<List<JoueurSalle>> joueursDe(
    String salleId, {
    Session? session,
  }) async {
    final lignes = await (session ?? _connexion).execute(
      Sql.named(
        'SELECT compte_id, nom_affiche, absent FROM salle_joueurs '
        'WHERE salle_id = @id::uuid ORDER BY rejoint_le',
      ),
      parameters: {'id': salleId},
    );
    return [
      for (final ligne in lignes)
        JoueurSalle(
          compteId: '${ligne.toColumnMap()['compte_id']}',
          nom: ligne.toColumnMap()['nom_affiche'] as String,
          absent: ligne.toColumnMap()['absent'] == true,
        ),
    ];
  }

  Future<bool> estMembre(
    String salleId,
    String compteId, {
    Session? session,
  }) async {
    final lignes = await (session ?? _connexion).execute(
      Sql.named(
        'SELECT 1 FROM salle_joueurs '
        'WHERE salle_id = @salle::uuid AND compte_id = @compte::uuid',
      ),
      parameters: {'salle': salleId, 'compte': compteId},
    );
    return lignes.isNotEmpty;
  }

  Future<void> ajouterJoueur({
    required String salleId,
    required String compteId,
    required String nom,
    required DateTime quand,
    Session? session,
  }) async {
    await (session ?? _connexion).execute(
      Sql.named(
        'INSERT INTO salle_joueurs (salle_id, compte_id, nom_affiche, rejoint_le) '
        'VALUES (@salle::uuid, @compte::uuid, @nom, @quand) '
        'ON CONFLICT DO NOTHING',
      ),
      parameters: {
        'salle': salleId,
        'compte': compteId,
        'nom': nom,
        'quand': quand.toUtc(),
      },
    );
  }

  Future<void> retirerJoueur(
    String salleId,
    String compteId, {
    Session? session,
  }) async {
    await (session ?? _connexion).execute(
      Sql.named(
        'DELETE FROM salle_joueurs '
        'WHERE salle_id = @salle::uuid AND compte_id = @compte::uuid',
      ),
      parameters: {'salle': salleId, 'compte': compteId},
    );
  }

  Future<void> changerStatut(
    String salleId,
    String statut, {
    Session? session,
  }) async {
    await (session ?? _connexion).execute(
      Sql.named('UPDATE salles SET statut = @statut WHERE id = @id::uuid'),
      parameters: {'statut': statut, 'id': salleId},
    );
  }

  Future<void> changerPlaces(
    String salleId,
    int places, {
    Session? session,
  }) async {
    await (session ?? _connexion).execute(
      Sql.named('UPDATE salles SET places = @places WHERE id = @id::uuid'),
      parameters: {'places': places, 'id': salleId},
    );
  }

  Salle _salle(Map<String, dynamic> ligne) => Salle(
    id: '${ligne['id']}',
    code: ligne['code'] as String,
    hoteId: '${ligne['hote_id']}',
    livre: ligne['livre'] as String,
    niveau: _entier(ligne['niveau']),
    places: _entier(ligne['places']),
    statut: ligne['statut'] as String,
    graine: _entier(ligne['graine']),
    creeeLe: _date(ligne['creee_le']),
    expireLe: _date(ligne['expire_le']),
  );
}

/// Une salle de partie.
class Salle {
  const Salle({
    required this.id,
    required this.code,
    required this.hoteId,
    required this.livre,
    required this.niveau,
    required this.places,
    required this.statut,
    required this.graine,
    required this.creeeLe,
    required this.expireLe,
  });

  final String id;
  final String code;
  final String hoteId;
  final String livre;
  final int niveau;
  final int places;
  final String statut;
  final int graine;
  final DateTime creeeLe;
  final DateTime expireLe;

  Salle avec({int? places, String? statut}) => Salle(
    id: id,
    code: code,
    hoteId: hoteId,
    livre: livre,
    niveau: niveau,
    places: places ?? this.places,
    statut: statut ?? this.statut,
    graine: graine,
    creeeLe: creeeLe,
    expireLe: expireLe,
  );
}

/// Un joueur présent dans une salle.
class JoueurSalle {
  const JoueurSalle({
    required this.compteId,
    required this.nom,
    required this.absent,
  });

  final String compteId;
  final String nom;
  final bool absent;
}

Map<String, Object?> _objetJson(Object? valeur) {
  if (valeur is Map) return Map<String, Object?>.from(valeur);
  return Map<String, Object?>.from(jsonDecode('$valeur') as Map);
}

DateTime _date(Object? valeur) {
  if (valeur is DateTime) return valeur.toUtc();
  return DateTime.parse('$valeur').toUtc();
}

int _entier(Object? valeur) {
  if (valeur is int) return valeur;
  return int.parse('$valeur');
}
