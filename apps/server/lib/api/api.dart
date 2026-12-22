import 'dart:convert';
import 'dart:io' show stdout;

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:domain/domain.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../auth/jetons.dart';
import '../auth/verificateur_google.dart';
import '../config.dart';
import '../db/magasin.dart';

/// Journal du serveur. Il ne reçoit jamais le corps des requêtes, les
/// jetons ni les adresses électroniques (LUM-143).
abstract interface class JournalApi {
  void ecrire(String ligne);
}

/// Sur la sortie standard, que Docker conserve.
class JournalConsole implements JournalApi {
  const JournalConsole();

  @override
  void ecrire(String ligne) => stdout.writeln(ligne);
}

/// En mémoire, pour les tests seulement : il grandit à chaque requête.
class JournalMemoire implements JournalApi {
  final List<String> lignes = [];

  @override
  void ecrire(String ligne) => lignes.add(ligne);
}

/// Limite le débit : 60 requêtes par minute et par adresse, 600 par heure
/// et par utilisateur.
class LimiteurDebit {
  final Map<String, List<DateTime>> _instants = {};

  bool autoriser(
    String cle, {
    required int maximum,
    required Duration fenetre,
  }) {
    final maintenant = DateTime.now();
    final liste = _instants.putIfAbsent(cle, () => []);
    liste.removeWhere((instant) => maintenant.difference(instant) > fenetre);
    if (liste.length >= maximum) return false;
    liste.add(maintenant);
    return true;
  }
}

/// L'API `/v1` (LUM-143, LUM-144, LUM-147).
class ApiLumiere {
  ApiLumiere({
    required this.config,
    required this.magasin,
    required this.google,
    JournalApi? journal,
    LimiteurDebit? limiteur,
    this.signalerErreur,
  }) : journal = journal ?? const JournalConsole(),
       limiteur = limiteur ?? LimiteurDebit();

  final ConfigServeur config;
  final MagasinPostgres magasin;
  final VerificateurGoogle google;
  final JournalApi journal;
  final LimiteurDebit limiteur;
  final void Function(Object erreur)? signalerErreur;

  static const _tailleMax = 1024 * 1024;

  Handler get handler {
    final routeur = Router()
      ..get('/v1/sante', _sante)
      ..post('/v1/auth/google', _google)
      ..post('/v1/auth/rafraichir', _rafraichir)
      ..post('/v1/auth/deconnexion', _deconnexion)
      ..post('/v1/evenements', _envoyer)
      ..get('/v1/evenements', _recevoir)
      ..delete('/v1/compte', _supprimer)
      ..get('/v1/compte/export', _exporter);

    final pipeline = Pipeline()
        .addMiddleware(_journaliser())
        .addMiddleware(_cors())
        .addMiddleware(_erreurs())
        .addHandler(routeur.call);
    return pipeline;
  }

  Future<Response> _sante(Request requete) async {
    if (!_debitIp(requete)) return _erreur(429, 'debit', 'Trop de requêtes.');
    try {
      final ok = await magasin.repond();
      if (!ok) return _erreur(503, 'base', 'La base ne répond pas.');
    } on Object {
      return _erreur(503, 'base', 'La base ne répond pas.');
    }
    return _json(200, {'ok': true, 'version': config.version});
  }

  Future<Response> _google(Request requete) async {
    if (!_debitIp(requete)) return _erreur(429, 'debit', 'Trop de requêtes.');
    final corps = await _corps(requete);
    if (corps is Response) return corps;
    final carte = corps as Map<String, Object?>;
    final idToken = carte['idToken'];
    final plateforme = carte['plateforme'];
    if (idToken is! String ||
        plateforme is! String ||
        (plateforme != 'android' && plateforme != 'web')) {
      return _erreur(400, 'requete', 'idToken et plateforme sont requis.');
    }
    final IdentiteGoogle identite;
    try {
      identite = google.verifier(idToken);
    } on JWTException {
      return _erreur(401, 'jeton', 'Jeton Google refusé.');
    }
    final utilisateur = await magasin.utilisateurParGoogle(
      id: uuidV4(),
      googleSub: identite.sub,
      email: identite.email,
    );
    final appareil = await magasin.creerAppareil(
      id: uuidV4(),
      userId: utilisateur.id,
      platform: plateforme,
    );
    return _remettreJetons(
      utilisateur: utilisateur,
      appareil: appareil,
      plateforme: plateforme,
    );
  }

  Future<Response> _rafraichir(Request requete) async {
    if (!_debitIp(requete)) return _erreur(429, 'debit', 'Trop de requêtes.');
    final present = await _jetonRafraichissement(requete);
    if (present is Response) return present;
    final enregistre = await magasin.jetonParHash(
      hacherJeton(present as String),
    );
    if (enregistre == null) return _erreur(401, 'jeton', 'Jeton inconnu.');
    if (enregistre.revoque) return _reutilisation(enregistre.deviceId);
    if (enregistre.expiresAt.isBefore(DateTime.now().toUtc())) {
      return _erreur(401, 'expire', 'Jeton expiré.');
    }
    final suivant = uuidV4();
    final clair = jetonAleatoire();
    final tourne = await magasin.tournerJeton(
      ancienId: enregistre.id,
      nouvelId: suivant,
      userId: enregistre.userId,
      deviceId: enregistre.deviceId,
      hash: hacherJeton(clair),
      expiresAt: DateTime.now().toUtc().add(const Duration(days: 60)),
    );
    // Un autre rafraîchissement a utilisé ce jeton entre-temps.
    if (!tourne) return _reutilisation(enregistre.deviceId);
    final acces = emettreAcces(
      userId: enregistre.userId,
      deviceId: enregistre.deviceId,
      secret: config.jwtSecret,
    );
    final web = _cookie(requete) != null;
    return _json(200, {
      'accessToken': acces,
      if (!web) 'refreshToken': clair,
    }, entetes: web ? {'set-cookie': _cookieRefresh(clair)} : const {});
  }

  Future<Response> _reutilisation(String deviceId) async {
    await magasin.revoquerChaine(deviceId);
    return _erreur(
      401,
      'reutilisation',
      'Jeton déjà utilisé. Session révoquée.',
    );
  }

  Future<Response> _deconnexion(Request requete) async {
    if (!_debitIp(requete)) return _erreur(429, 'debit', 'Trop de requêtes.');
    final web = _cookie(requete) != null;
    final present = await _jetonRafraichissement(requete);
    if (present is Response) return present;
    final enregistre = await magasin.jetonParHash(
      hacherJeton(present as String),
    );
    if (enregistre != null && !enregistre.revoque) {
      await magasin.revoquerJeton(enregistre.id);
    }
    return _json(200, {
      'ok': true,
    }, entetes: web ? {'set-cookie': _cookieExpire()} : const {});
  }

  Future<Response> _envoyer(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    if (!_debitUtilisateur(jeton)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    final corps = await _corps(requete);
    if (corps is Response) return corps;
    final brut = (corps as Map<String, Object?>)['evenements'];
    if (brut is! List) return _erreur(400, 'requete', 'evenements est requis.');
    if (brut.length > 500) {
      return _erreur(413, 'lot', '500 événements au plus.');
    }
    final valides = <Map<String, Object?>>[];
    final idsRefuses = <String>[];
    String? premierProbleme;
    for (final element in brut) {
      if (element is! Map) {
        premierProbleme ??= 'Événement illisible.';
        continue;
      }
      final map = Map<String, Object?>.from(element);
      final probleme = _validerEvenement(map);
      if (probleme != null) {
        premierProbleme ??= probleme;
        final id = map['event_id'];
        if (id is String && _uuid(id) && !idsRefuses.contains(id)) {
          idsRefuses.add(id);
        }
        continue;
      }
      valides.add(map);
    }
    if (premierProbleme != null) {
      return _json(400, {
        'erreur': 'evenement',
        'message': premierProbleme,
        'idsRefuses': idsRefuses,
      });
    }
    final resultat = await magasin.insererEvenements(
      userId: jeton.userId,
      evenements: valides,
    );
    if (resultat.conflits > 0) {
      signalerErreur?.call(
        StateError('event_id déjà attribué à un autre utilisateur'),
      );
      return _json(409, {
        'erreur': 'conflit',
        'message': 'Un événement appartient déjà à un autre compte.',
        'acceptes': resultat.acceptes,
        'ignores': resultat.ignores,
        'dernierSeq': resultat.dernierSeq,
        'conflits': resultat.conflits,
        'idsEnConflit': resultat.idsEnConflit,
      });
    }
    return _json(200, {
      'acceptes': resultat.acceptes,
      'ignores': resultat.ignores,
      'dernierSeq': resultat.dernierSeq,
      'conflits': resultat.conflits,
    });
  }

  Future<Response> _recevoir(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    if (!_debitUtilisateur(jeton)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    final depuis =
        int.tryParse(requete.url.queryParameters['depuis'] ?? '0') ?? 0;
    final demande =
        int.tryParse(requete.url.queryParameters['limite'] ?? '500') ?? 500;
    final limite = demande.clamp(1, 500);
    final page = await magasin.evenementsDepuis(
      userId: jeton.userId,
      depuis: depuis,
      limite: limite,
    );
    return _json(200, {
      'evenements': page.evenements,
      'prochainSeq': page.prochainSeq,
      'encore': page.encore,
    });
  }

  Future<Response> _supprimer(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    await magasin.supprimerCompte((session as JetonAcces).userId);
    return _json(200, {'ok': true});
  }

  Future<Response> _exporter(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    final export = await magasin.exporter((session as JetonAcces).userId);
    return _json(200, export);
  }

  Future<Response> _remettreJetons({
    required Utilisateur utilisateur,
    required Appareil appareil,
    required String plateforme,
  }) async {
    final clair = jetonAleatoire();
    await magasin.enregistrerRafraichissement(
      id: uuidV4(),
      userId: utilisateur.id,
      deviceId: appareil.id,
      hash: hacherJeton(clair),
      expiresAt: DateTime.now().toUtc().add(const Duration(days: 60)),
    );
    final acces = emettreAcces(
      userId: utilisateur.id,
      deviceId: appareil.id,
      secret: config.jwtSecret,
    );
    final corps = {
      'accessToken': acces,
      'userId': utilisateur.id,
      'deviceId': appareil.id,
      if (plateforme == 'android') 'refreshToken': clair,
    };
    return _json(
      200,
      corps,
      entetes: plateforme == 'web'
          ? {'set-cookie': _cookieRefresh(clair)}
          : const {},
    );
  }

  String? _validerEvenement(Map<String, Object?> map) {
    try {
      JournalEvent.fromJson(map);
    } on Object {
      return 'Événement non reconnu.';
    }
    final quand = DateTime.tryParse('${map['occurred_at']}');
    if (quand == null) return 'Date absente.';
    if (quand.isAfter(DateTime.now().toUtc().add(const Duration(hours: 24)))) {
      return 'Date trop loin dans le futur.';
    }
    final id = map['event_id'];
    if (id is! String || !_uuid(id)) return 'eventId invalide.';
    return null;
  }

  Object _session(Request requete) {
    if (!_debitIp(requete)) return _erreur(429, 'debit', 'Trop de requêtes.');
    final entete = requete.headers['authorization'];
    if (entete == null || !entete.startsWith('Bearer ')) {
      return _erreur(401, 'auth', 'Jeton d\'accès requis.');
    }
    final lu = lireAcces(entete.substring(7), config.jwtSecret);
    if (lu == null) return _erreur(401, 'auth', 'Jeton d\'accès refusé.');
    return lu;
  }

  Future<Object> _jetonRafraichissement(Request requete) async {
    final cookie = _cookie(requete);
    if (cookie != null) return cookie;
    final corps = await _corps(requete);
    if (corps is Response) return corps;
    final jeton = (corps as Map<String, Object?>)['refreshToken'];
    if (jeton is! String || jeton.isEmpty) {
      return _erreur(401, 'jeton', 'Jeton de rafraîchissement requis.');
    }
    return jeton;
  }

  String? _cookie(Request requete) {
    final brut = requete.headers['cookie'];
    if (brut == null) return null;
    for (final morceau in brut.split(';')) {
      final couple = morceau.trim().split('=');
      if (couple.length == 2 && couple[0] == 'refresh') return couple[1];
    }
    return null;
  }

  String _cookieRefresh(String jeton) =>
      'refresh=$jeton; HttpOnly; Secure; SameSite=Strict; Path=/v1/auth; Max-Age=5184000';

  String _cookieExpire() =>
      'refresh=; HttpOnly; Secure; SameSite=Strict; Path=/v1/auth; Max-Age=0';

  Future<Object> _corps(Request requete) async {
    final annonce = requete.headers['content-length'];
    if (annonce != null && (int.tryParse(annonce) ?? 0) > _tailleMax) {
      return _erreur(413, 'taille', 'Corps trop volumineux.');
    }
    // Sans content-length (envoi par morceaux), la limite s'applique pendant
    // la lecture : le corps n'est jamais gardé en entier s'il est trop gros.
    final octets = <int>[];
    await for (final bloc in requete.read()) {
      if (octets.length + bloc.length > _tailleMax) {
        return _erreur(413, 'taille', 'Corps trop volumineux.');
      }
      octets.addAll(bloc);
    }
    if (octets.isEmpty) return <String, Object?>{};
    try {
      final decode = jsonDecode(utf8.decode(octets));
      if (decode is Map) return Map<String, Object?>.from(decode);
    } on Object {
      return _erreur(400, 'json', 'JSON illisible.');
    }
    return _erreur(400, 'json', 'Un objet JSON est attendu.');
  }

  bool _debitIp(Request requete) {
    final ip =
        requete.headers['x-forwarded-for']?.split(',').first.trim() ?? 'local';
    return limiteur.autoriser(
      'ip:$ip',
      maximum: 60,
      fenetre: const Duration(minutes: 1),
    );
  }

  bool _debitUtilisateur(JetonAcces session) => limiteur.autoriser(
    'user:${session.userId}',
    maximum: 600,
    fenetre: const Duration(hours: 1),
  );

  Middleware _journaliser() => (interne) {
    return (requete) async {
      final reponse = await interne(requete);
      journal.ecrire(
        '${requete.method} ${requete.url.path} ${reponse.statusCode}',
      );
      return reponse;
    };
  };

  Middleware _cors() => (interne) {
    return (requete) async {
      final origine = requete.headers['origin'];
      if (requete.method == 'OPTIONS') {
        if (origine != config.origineAutorisee) return Response(403);
        return Response.ok('', headers: _entetesCors(origine!));
      }
      final reponse = await interne(requete);
      if (origine == null || origine != config.origineAutorisee) return reponse;
      return reponse.change(headers: _entetesCors(origine));
    };
  };

  Map<String, String> _entetesCors(String origine) => {
    'access-control-allow-origin': origine,
    'access-control-allow-credentials': 'true',
    'access-control-allow-headers': 'authorization, content-type',
    'access-control-allow-methods': 'GET, POST, DELETE, OPTIONS',
  };

  Middleware _erreurs() => (interne) {
    return (requete) async {
      try {
        return await interne(requete);
      } on Object catch (erreur) {
        signalerErreur?.call(erreur);
        journal.ecrire('${requete.method} ${requete.url.path} 500');
        return _erreur(500, 'interne', 'Erreur interne.');
      }
    };
  };

  Response _json(
    int statut,
    Map<String, Object?> corps, {
    Map<String, String> entetes = const {},
  }) => Response(
    statut,
    body: jsonEncode(corps),
    headers: {'content-type': 'application/json; charset=utf-8', ...entetes},
  );

  Response _erreur(int statut, String code, String message) =>
      _json(statut, {'erreur': code, 'message': message});
}

bool _uuid(String valeur) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
).hasMatch(valeur);
