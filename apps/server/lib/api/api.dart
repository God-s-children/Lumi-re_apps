import 'dart:async';
import 'dart:convert';
import 'dart:io' show stdout;

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:domain/domain.dart';

import 'dart:math';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../auth/cles_google.dart';
import '../auth/jetons.dart';
import '../auth/verificateur_google.dart';
import '../config.dart';
import '../db/magasin.dart';
import '../db/suppressions.dart';
import '../partie/capacite.dart';
import '../partie/jeu.dart';
import '../partie/prenom.dart';
import '../partie/salon.dart';

part 'camarades.dart';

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
    required ConfigServeur config,
    required MagasinPostgres magasin,
    required VerificateurGoogle google,
    JournalApi? journal,
    LimiteurDebit? limiteur,
    CapaciteParties? capacite,
    SalonDirect? salon,
    DateTime Function()? maintenant,
    TirerSerie? tirer,
    VersetsDe? versets,
    AnswerValidator? validateur,
    Duration pauseCloture = const Duration(seconds: 8),
    void Function(Object erreur)? signalerErreur,
  }) : this._(
         config: config,
         magasin: magasin,
         google: google,
         journal: journal ?? const JournalConsole(),
         limiteur: limiteur ?? LimiteurDebit(),
         capacite: capacite ?? CapaciteParties.depuisDisque(),
         salon: salon ?? SalonDirect(),
         maintenant: maintenant ?? DateTime.now,
         tirer: tirer,
         versets: versets,
         validateur: validateur,
         pauseCloture: pauseCloture,
         signalerErreur: signalerErreur,
       );

  ApiLumiere._({
    required this.config,
    required this.magasin,
    required this.google,
    required this.journal,
    required this.limiteur,
    required this.capacite,
    required this.salon,
    required this.maintenant,
    required TirerSerie? tirer,
    required VersetsDe? versets,
    required AnswerValidator? validateur,
    required Duration pauseCloture,
    required this.signalerErreur,
  }) : jeu = JeuPartie(
         magasin: magasin,
         salon: salon,
         tirer:
             tirer ??
             (({
               required String livre,
               required int niveau,
               required int graine,
             }) async => null),
         versets: versets,
         validateur: validateur,
         maintenant: maintenant,
         signalerErreur: signalerErreur,
         pauseCloture: pauseCloture,
       );

  final ConfigServeur config;
  final MagasinPostgres magasin;
  final VerificateurGoogle google;
  final JournalApi journal;
  final LimiteurDebit limiteur;
  final CapaciteParties capacite;
  final SalonDirect salon;
  final DateTime Function() maintenant;
  final JeuPartie jeu;
  final void Function(Object erreur)? signalerErreur;
  final Random _tirage = Random.secure();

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
      ..get('/v1/compte/export', _exporter)
      ..post('/v1/parties', _creerPartie)
      // Avant <code>. Aucun code ne vaut LIBRES : l'alphabet n'a pas de I.
      ..get('/v1/parties/libres', _partiesLibres)
      ..get('/v1/parties/<code>', _lirePartie)
      ..post('/v1/parties/<code>/rejoindre', _rejoindre)
      ..post('/v1/parties/<code>/quitter', _quitter)
      ..post('/v1/parties/<code>/places', _places)
      ..post('/v1/parties/<code>/reponse', _reponse)
      ..post('/v1/parties/<code>/inviter', _inviter)
      ..get('/v1/invitations', _invitations)
      ..get('/v1/camarades', _camarades)
      ..post('/v1/camarades', _demander)
      ..post('/v1/camarades/<compte>/accepter', _accepter)
      ..post('/v1/camarades/<compte>/refuser', _refuser)
      ..delete('/v1/camarades/<compte>', _retirer)
      ..post('/v1/blocages', _bloquer)
      ..delete('/v1/blocages/<compte>', _debloquer);

    final pipeline = Pipeline()
        .addMiddleware(_journaliser())
        .addMiddleware(_cors())
        .addMiddleware(_erreurs())
        .addHandler(routeur.call);
    // Le WebSocket détourne la requête : il reste hors des middlewares qui
    // attendent une réponse HTTP ordinaire.
    return (requete) {
      final direct = _websocket(requete);
      if (direct != null) return direct;
      return pipeline(requete);
    };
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
      identite = await google.verifier(idToken);
    } on JWTException {
      return _erreur(401, 'jeton', 'Jeton Google refusé.');
    } on ClesIndisponibles catch (erreur) {
      signalerErreur?.call(erreur);
      return _erreur(503, 'google', 'La connexion Google ne répond pas.');
    }
    final utilisateur = await magasin.utilisateurParGoogle(
      id: identifiantCompte(identite.sub, config.secretComptes),
      googleSub: identite.sub,
      email: identite.email,
      nomAffiche: prenomAffiche(
        givenName: identite.givenName,
        name: identite.name,
      ),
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
    // Le jeton vaut encore quelques minutes après la suppression du compte :
    // l'appareil doit l'apprendre, pas recevoir une erreur 500 (LUM-149).
    if (await magasin.utilisateurParId(jeton.userId) == null) {
      return _erreur(401, 'auth', 'Compte introuvable.');
    }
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
    if (await magasin.utilisateurParId(jeton.userId) == null) {
      return _erreur(401, 'auth', 'Compte introuvable.');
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
      'base': await magasin.basePour(jeton.userId),
      'evenements': page.evenements,
      'prochainSeq': page.prochainSeq,
      'encore': page.encore,
    });
  }

  Future<Response> _supprimer(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    final compte = (session as JetonAcces).userId;
    // Noté d'abord : si l'écriture échoue, le compte existe encore et la
    // personne peut réessayer.
    if (config.dossierSuppressions case final dossier when dossier.isNotEmpty) {
      await noterSuppression(dossier, compte, quand: maintenant());
    }
    await magasin.supprimerCompte(compte);
    return _json(200, {'ok': true});
  }

  Future<Response> _exporter(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    final export = await magasin.exporter((session as JetonAcces).userId);
    if (export == null) return _erreur(401, 'auth', 'Compte introuvable.');
    return _json(200, export);
  }

  Future<Response> _creerPartie(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    if (!_debitUtilisateur(jeton)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    final corps = await _corps(requete);
    if (corps is Response) return corps;
    final carte = corps as Map<String, Object?>;
    final livre = carte['livre'];
    final niveau = carte['niveau'];
    final places = carte['places'];
    final libre = carte['libre'] ?? false;
    if (livre is! String || livre.isEmpty || niveau is! int || places is! int) {
      return _erreur(400, 'requete', 'livre, niveau et places sont requis.');
    }
    if (libre is! bool) {
      return _erreur(400, 'requete', 'libre doit être vrai ou faux.');
    }
    if (!placesAcceptees(places)) {
      return _erreur(400, 'places', 'Choisissez 2, 3 ou 4 places.');
    }
    if (niveau < 1 || niveau > 10) {
      return _erreur(400, 'niveau', 'Le niveau va de 1 à 10.');
    }
    if (!capacite.suffisant(livre, niveau)) {
      return _erreur(
        400,
        'livre_insuffisant',
        'Ce livre n\'a pas assez de versets pour ce niveau.',
      );
    }
    final maintenantUtc = maintenant().toUtc();
    final deja = await magasin.creationsDepuis(
      jeton.userId,
      maintenantUtc.subtract(const Duration(hours: 1)),
    );
    if (deja >= 10) {
      return _erreur(429, 'debit', 'Trop de salles créées.');
    }
    final utilisateur = await magasin.utilisateurParId(jeton.userId);
    if (utilisateur == null) {
      return _erreur(401, 'auth', 'Compte introuvable.');
    }
    final code = await _codeLibre();
    final expire = maintenantUtc.add(dureeCode);
    await magasin.creerSalle(
      id: uuidV4(),
      code: code,
      hoteId: jeton.userId,
      nomHote: utilisateur.nomAffiche,
      livre: livre,
      niveau: niveau,
      places: places,
      graine: _tirage.nextInt(0x7fffffff),
      creeeLe: maintenantUtc,
      expireLe: expire,
      libre: libre,
    );
    return _json(200, {
      'code': code,
      'places': places,
      'expireLe': expire.toIso8601String(),
    });
  }

  /// Parties ouvertes à tous. Aucun prénom n'en sort : les joueurs ne se
  /// voient qu'une fois dans la même salle.
  Future<Response> _partiesLibres(Request requete) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    if (!_debitUtilisateur(jeton)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    final salles = await magasin.sallesLibres(
      maintenant(),
      compte: jeton.userId,
    );
    return _json(200, {
      'parties': [
        for (final (:salle, :joueurs)
            in salles
                // Sans hôte devant son écran, personne ne lancerait la partie.
                .where((s) => salon.present(s.salle.code, s.salle.hoteId))
                .take(20))
          {
            'code': salle.code,
            'livre': salle.livre,
            'niveau': salle.niveau,
            'places': salle.places,
            'joueurs': joueurs,
          },
      ],
    });
  }

  Future<Response> _lirePartie(Request requete, String code) async {
    final salle = await _salleMembre(requete, code);
    if (salle is Response) return salle;
    final actuelle = salle as Salle;
    final etat = await _etat(actuelle);
    final jeuCourant = await jeu.messageCourant(actuelle.code);
    if (jeuCourant != null) etat['jeu'] = jeuCourant;
    return _json(200, etat);
  }

  Future<Response> _rejoindre(Request requete, String code) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    if (!_debitUtilisateur(jeton)) {
      return _erreur(429, 'debit', 'Trop de requêtes.');
    }
    final normalise = normaliserCode(code);
    final utilisateur = await magasin.utilisateurParId(jeton.userId);
    if (utilisateur == null) {
      return _erreur(401, 'auth', 'Compte introuvable.');
    }
    Map<String, Object?>? etat;
    final resultat = await magasin.avecSalleVerrouillee(normalise, (
      tx,
      ouverte,
    ) async {
      final refus = _refusSalle(ouverte);
      if (refus != null) return refus;
      if (await magasin.estMembre(ouverte.id, jeton.userId, session: tx)) {
        return _json(200, await _etat(ouverte, session: tx));
      }
      if (ouverte.statut != 'attente') {
        return _erreur(409, 'en_cours', 'La partie a déjà commencé.');
      }
      if (await magasin.bloqueDansSalle(
        ouverte.id,
        jeton.userId,
        session: tx,
      )) {
        return _refusBlocage;
      }
      final joueurs = await magasin.joueursDe(ouverte.id, session: tx);
      if (joueurs.length >= ouverte.places) {
        return _erreur(409, 'salle_pleine', 'La salle est pleine.');
      }
      await magasin.ajouterJoueur(
        salleId: ouverte.id,
        compteId: jeton.userId,
        nom: utilisateur.nomAffiche,
        quand: maintenant().toUtc(),
        session: tx,
      );
      final apres = await magasin.joueursDe(ouverte.id, session: tx);
      final commencee = apres.length >= ouverte.places;
      if (commencee && !await jeu.preparer(tx, ouverte)) {
        await magasin.retirerJoueur(ouverte.id, jeton.userId, session: tx);
        return _erreur(
          503,
          'serie',
          'La série de la partie n\'a pas pu être tirée.',
        );
      }
      if (commencee) {
        await magasin.changerStatut(ouverte.id, 'enCours', session: tx);
      }
      etat = await _etat(
        commencee ? ouverte.avec(statut: 'enCours') : ouverte,
        session: tx,
      );
      return _json(200, etat!);
    });
    if (resultat == null) {
      return _erreur(404, 'code_inconnu', 'Code inconnu.');
    }
    if (etat != null) {
      salon.diffuser(normalise, {'type': 'salle', 'salle': etat!});
      if (etat!['statut'] == 'enCours') await jeu.annoncerDebut(normalise);
    }
    return resultat;
  }

  Future<Response> _quitter(Request requete, String code) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    final normalise = normaliserCode(code);
    var annulee = false;
    Map<String, Object?>? etat;
    final resultat = await magasin.avecSalleVerrouillee(normalise, (
      tx,
      salle,
    ) async {
      if (!await magasin.estMembre(salle.id, jeton.userId, session: tx)) {
        return _erreur(403, 'interdit', 'Vous n\'êtes pas dans cette salle.');
      }
      if (salle.statut == 'attente' && salle.hoteId == jeton.userId) {
        await magasin.changerStatut(salle.id, 'annulee', session: tx);
        annulee = true;
        return _json(200, {'statut': 'annulee'});
      }
      if (salle.statut == 'enCours') {
        return _json(200, {'statut': 'enCours', 'parti': true});
      }
      if (salle.statut != 'attente') {
        return _erreur(409, 'en_cours', 'La partie a déjà commencé.');
      }
      await magasin.retirerJoueur(salle.id, jeton.userId, session: tx);
      etat = await _etat(salle, session: tx);
      return _json(200, etat!);
    });
    if (resultat == null) {
      return _erreur(404, 'code_inconnu', 'Code inconnu.');
    }
    if (annulee) {
      salon.diffuser(normalise, {
        'type': 'annulee',
        'message': 'La partie a été annulée',
      });
    } else if (resultat.statusCode == 200 && etat == null) {
      await jeu.quitter(normalise, jeton.userId);
      salon.fermerCompte(normalise, jeton.userId);
    } else if (etat != null) {
      salon.fermerCompte(normalise, jeton.userId);
      salon.diffuser(normalise, {'type': 'salle', 'salle': etat!});
    }
    return resultat;
  }

  Future<Response> _places(Request requete, String code) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    final corps = await _corps(requete);
    if (corps is Response) return corps;
    final places = (corps as Map<String, Object?>)['places'];
    if (places is! int) {
      return _erreur(400, 'requete', 'places est requis.');
    }
    final normalise = normaliserCode(code);
    Map<String, Object?>? etat;
    final resultat = await magasin.avecSalleVerrouillee(normalise, (
      tx,
      ouverte,
    ) async {
      final refus = _refusSalle(ouverte);
      if (refus != null) return refus;
      if (ouverte.hoteId != jeton.userId) {
        return _erreur(403, 'hote', 'Seul l\'hôte peut changer les places.');
      }
      if (ouverte.statut != 'attente') {
        return _erreur(409, 'en_cours', 'La partie a déjà commencé.');
      }
      final joueurs = await magasin.joueursDe(ouverte.id, session: tx);
      if (!placesAcceptees(places) ||
          places > ouverte.places ||
          places < joueurs.length) {
        return _erreur(
          400,
          'places',
          'Le nombre de places ne peut que baisser, sans passer sous les présents ni sous 2.',
        );
      }
      final commencee = joueurs.length >= places;
      if (commencee && !await jeu.preparer(tx, ouverte)) {
        return _erreur(
          503,
          'serie',
          'La série de la partie n\'a pas pu être tirée.',
        );
      }
      await magasin.changerPlaces(ouverte.id, places, session: tx);
      if (commencee) {
        await magasin.changerStatut(ouverte.id, 'enCours', session: tx);
      }
      etat = await _etat(
        ouverte.avec(
          places: places,
          statut: commencee ? 'enCours' : ouverte.statut,
        ),
        session: tx,
      );
      return _json(200, etat!);
    });
    if (resultat == null) {
      return _erreur(404, 'code_inconnu', 'Code inconnu.');
    }
    if (etat != null) {
      salon.diffuser(normalise, {'type': 'salle', 'salle': etat!});
      if (etat!['statut'] == 'enCours') await jeu.annoncerDebut(normalise);
    }
    return resultat;
  }

  Future<Response> _reponse(Request requete, String code) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    final corps = await _corps(requete);
    if (corps is Response) return corps;
    final carte = corps as Map<String, Object?>;
    final index = carte['index'];
    final reponse = carte['reponse'];
    if (index is! int || reponse is! Map) {
      return _erreur(400, 'requete', 'index et reponse sont requis.');
    }
    final normalise = normaliserCode(code);
    final salle = await magasin.salleParCode(normalise);
    if (salle == null) {
      return _erreur(404, 'code_inconnu', 'Code inconnu.');
    }
    if (!await magasin.estMembre(salle.id, jeton.userId)) {
      return _erreur(403, 'interdit', 'Vous n\'êtes pas dans cette salle.');
    }
    final refus = await jeu.repondre(
      code: normalise,
      compteId: jeton.userId,
      index: index,
      reponse: Map<String, Object?>.from(reponse),
    );
    if (refus == 'absent') {
      return _erreur(409, 'absent', 'Vous êtes absent de cette partie.');
    }
    if (refus == 'reponse') {
      return _erreur(400, 'reponse', 'Réponse illisible.');
    }
    if (refus != null) {
      return _erreur(409, 'close', 'Cette question est close.');
    }
    final actuelle = await magasin.salleParCode(normalise);
    return _json(200, {
      'ok': true,
      if (actuelle != null) 'jeu': await jeu.messageCourant(actuelle.code),
    });
  }

  Future<Object> _salleMembre(Request requete, String code) async {
    final session = _session(requete);
    if (session is Response) return session;
    final jeton = session as JetonAcces;
    final salle = await magasin.salleParCode(normaliserCode(code));
    if (salle == null) {
      return _erreur(404, 'code_inconnu', 'Code inconnu.');
    }
    if (!await magasin.estMembre(salle.id, jeton.userId)) {
      return _erreur(403, 'interdit', 'Vous n\'êtes pas dans cette salle.');
    }
    return salle;
  }

  Response? _refusSalle(Salle? salle) {
    if (salle == null) {
      return _erreur(404, 'code_inconnu', 'Code inconnu.');
    }
    if (salle.statut == 'annulee') {
      return _erreur(409, 'annulee', 'La partie a été annulée.');
    }
    if (salle.statut == 'attente' &&
        !maintenant().toUtc().isBefore(salle.expireLe)) {
      return _erreur(410, 'expiree', 'Ce code a expiré.');
    }
    return null;
  }

  Future<Map<String, Object?>> _etat(Salle salle, {Session? session}) async {
    final joueurs = await magasin.joueursDe(salle.id, session: session);
    return {
      'code': salle.code,
      'livre': salle.livre,
      'niveau': salle.niveau,
      'places': salle.places,
      'libre': salle.libre,
      'statut': salle.statut,
      'hoteId': salle.hoteId,
      'expireLe': salle.expireLe.toIso8601String(),
      'presents': [
        for (final joueur in joueurs)
          {'compteId': joueur.compteId, 'nom': joueur.nom},
      ],
      'attendus': salle.places - joueurs.length,
    };
  }

  Future<String> _codeLibre() async {
    final pris = await magasin.codesOuverts();
    for (var essai = 0; essai < 20; essai++) {
      final code = codeDepuisTirage(_tirage.nextInt(0x7fffffff), pris);
      if (!pris.contains(code)) return code;
    }
    throw StateError('Aucun code disponible.');
  }

  Future<Response>? _websocket(Request requete) {
    final morceaux = requete.url.path
        .split('/')
        .where((morceau) => morceau.isNotEmpty)
        .toList();
    if (requete.method != 'GET' ||
        morceaux.length != 3 ||
        morceaux[0] != 'v1' ||
        morceaux[1] != 'parties' ||
        requete.headers['upgrade']?.toLowerCase() != 'websocket') {
      return null;
    }
    final code = normaliserCode(morceaux[2]);
    return _ouvrirWebsocket(requete, code);
  }

  Future<Response> _ouvrirWebsocket(Request requete, String code) async {
    final deja = _jetonWebsocket(requete);
    final handler = webSocketHandler((canal, _) {
      _brancherWebsocket(canal, code, deja);
      // Un téléphone qui perd le réseau ne ferme pas son canal : sans ce
      // contrôle, son hôte resterait compté présent.
    }, pingInterval: const Duration(seconds: 30));
    return await handler(requete);
  }

  void _brancherWebsocket(
    WebSocketChannel canal,
    String code,
    JetonAcces? deja,
  ) {
    var entre = false;
    String? compte = deja?.userId;
    final attente = deja == null
        ? Timer(const Duration(seconds: 5), () {
            if (!entre) canal.sink.close();
          })
        : null;
    Future<void> entrer(JetonAcces jeton) async {
      if (entre) return;
      entre = true;
      attente?.cancel();
      try {
        final salle = await magasin.salleParCode(code);
        if (salle == null || !await magasin.estMembre(salle.id, jeton.userId)) {
          canal.sink.close();
          return;
        }
        salon.ajouter(code, jeton.userId, canal);
        await jeu.revenir(code, jeton.userId);
        final etat = await _etat(salle);
        canal.sink.add(jsonEncode({'type': 'salle', 'salle': etat}));
        final courant = await jeu.messageCourant(code);
        if (courant != null) canal.sink.add(jsonEncode(courant));
      } on Object catch (erreur) {
        signalerErreur?.call(erreur);
        journal.ecrire('GET v1/parties/* 500');
        salon.retirer(code, canal);
        canal.sink.close();
      }
    }

    if (deja != null) unawaited(entrer(deja));
    canal.stream.listen(
      (brut) {
        if (entre) {
          final id = compte;
          if (id != null) {
            unawaited(
              jeu.vu(code, id).onError<Object>((erreur, _) {
                signalerErreur?.call(erreur);
              }),
            );
          }
          if (id != null) unawaited(_recevoirDirect(canal, code, id, brut));
          return;
        }
        if (deja != null) return;
        final jeton = _jetonMessage(brut);
        if (jeton == null) {
          canal.sink.close();
          return;
        }
        compte = jeton.userId;
        unawaited(entrer(jeton));
      },
      onDone: () => salon.retirer(code, canal),
      onError: (_) => salon.retirer(code, canal),
    );
  }

  /// Un message du canal direct : la discussion écrite, ou la mise en
  /// relation des voix.
  Future<void> _recevoirDirect(
    WebSocketChannel canal,
    String code,
    String compteId,
    Object? brut,
  ) async {
    if (brut is! String || brut.length > _tailleMaxVoix) return;
    final Object? lu;
    try {
      lu = jsonDecode(brut);
    } on FormatException {
      return;
    }
    if (lu is! Map) return;
    if (lu['type'] == 'message') {
      return _discuter(canal, code, compteId, lu, brut.length);
    }
    if (const {'offre', 'reponse', 'candidat'}.contains(lu['type'])) {
      return _relierVoix(canal, code, compteId, lu);
    }
  }

  /// Une description WebRTC de voix seule fait quelques milliers de
  /// caractères.
  static const _tailleMaxVoix = 16000;

  void _refuserDirect(
    WebSocketChannel canal,
    String type,
    String erreur,
    String texte,
  ) {
    try {
      canal.sink.add(
        jsonEncode({'type': type, 'erreur': erreur, 'message': texte}),
      );
    } on StateError {
      // Le canal vient de se fermer : plus personne à prévenir.
    }
  }

  /// Transmet au joueur `a` de la même salle de quoi ouvrir une liaison
  /// directe entre les deux appareils (LUM-154). Le serveur ne reçoit jamais
  /// la voix, et ne garde rien de ces messages.
  ///
  /// La liaison montre à chacun l'adresse IP de l'autre : jamais entre
  /// inconnus, ni entre deux joueurs dont l'un a bloqué l'autre.
  Future<void> _relierVoix(
    WebSocketChannel canal,
    String code,
    String compteId,
    Map<Object?, Object?> lu,
  ) async {
    void refuser(String erreur, String texte) =>
        _refuserDirect(canal, 'voix_refus', erreur, texte);
    try {
      final a = lu['a'];
      final donnees = lu['donnees'];
      if (a is! String || a == compteId || donnees is! Map) {
        return refuser('requete', 'a et donnees sont requis.');
      }
      // Avant la base : une rafale ne doit pas la charger.
      if (!limiteur.autoriser(
        'voix:$compteId',
        maximum: 300,
        fenetre: const Duration(minutes: 1),
      )) {
        return refuser('debit', 'Trop de messages. Attendez un peu.');
      }
      final salle = await magasin.salleParCode(code);
      final presents = salle == null
          ? const <String>{}
          : {
              for (final j in await magasin.joueursDe(salle.id))
                if (!j.parti) j.compteId,
            };
      if (salle == null || !presents.contains(compteId)) {
        return refuser('interdit', 'Vous n\'êtes pas dans cette salle.');
      }
      if (salle.libre) {
        return refuser('fermee', 'Pas de voix dans une partie ouverte.');
      }
      if (salle.statut == 'annulee') {
        return refuser('annulee', 'La partie a été annulée');
      }
      // Une liaison commencée peut finir de s'établir pendant une question :
      // c'est l'appareil qui coupe le micro.
      if (lu['type'] == 'offre' &&
          salle.statut == 'enCours' &&
          salle.phase != 'cloture') {
        return refuser(
          'question_en_cours',
          'La discussion reprend après la correction.',
        );
      }
      // Absent, parti ou bloqué : la même réponse, pour que le blocage ne se
      // voie pas.
      if (!presents.contains(a) ||
          !salon.present(code, a) ||
          (await magasin.bloquesAvec(compteId)).contains(a)) {
        return refuser('absent', 'Ce joueur n\'est pas joignable.');
      }
      salon.envoyer(code, a, {
        'type': lu['type'],
        'de': compteId,
        'donnees': donnees,
      });
    } on Object catch (erreur) {
      signalerErreur?.call(erreur);
      refuser('erreur', 'La voix n\'a pas pu être reliée.');
    }
  }

  /// Relaie un message écrit aux joueurs de la salle (LUM-153). Il n'est
  /// gardé nulle part : ni table, ni mémoire, ni journal.
  Future<void> _discuter(
    WebSocketChannel canal,
    String code,
    String compteId,
    Map<Object?, Object?> lu,
    int taille,
  ) async {
    void refuser(String erreur, String texte) =>
        _refuserDirect(canal, 'refus', erreur, texte);

    const tropLong = 'Un message fait au plus $longueurMaxMessage caractères.';
    try {
      // Bien plus que 200 caractères une fois écrits en JSON.
      if (taille > 4000) return refuser('trop_long', tropLong);
      final texte = nettoyerMessage('${lu['texte'] ?? ''}');
      if (texte.isEmpty) return refuser('vide', 'Le message est vide.');
      if (texte.runes.length > longueurMaxMessage) {
        return refuser('trop_long', tropLong);
      }
      // Avant la base : une rafale ne doit pas la charger. Large, car les
      // messages refusés plus bas comptent aussi.
      if (!limiteur.autoriser(
        'discussion:$compteId',
        maximum: 60,
        fenetre: const Duration(minutes: 1),
      )) {
        return refuser('debit', 'Trop de messages. Attendez un peu.');
      }
      final salle = await magasin.salleParCode(code);
      final joueur = salle == null
          ? null
          : (await magasin.joueursDe(salle.id))
                .where((j) => j.compteId == compteId && !j.parti)
                .firstOrNull;
      if (salle == null || joueur == null) {
        return refuser('interdit', 'Vous n\'êtes pas dans cette salle.');
      }
      // Une partie ouverte à tous réunit des inconnus (LUM-161).
      if (salle.libre) {
        return refuser('fermee', 'Pas de discussion dans une partie ouverte.');
      }
      if (salle.statut == 'annulee') {
        return refuser('annulee', 'La partie a été annulée');
      }
      // Pendant une question, un message pourrait donner la réponse.
      if (salle.statut == 'enCours' && salle.phase != 'cloture') {
        return refuser(
          'question_en_cours',
          'La discussion reprend après la correction.',
        );
      }
      if (!limiteur.autoriser(
        'message:$compteId',
        maximum: 10,
        fenetre: const Duration(minutes: 1),
      )) {
        return refuser('debit', 'Trop de messages. Attendez un peu.');
      }
      salon.diffuser(code, {
        'type': 'message',
        'compteId': compteId,
        'nom': joueur.nom,
        'texte': texte,
      }, sauf: await magasin.bloquesAvec(compteId));
    } on Object catch (erreur) {
      signalerErreur?.call(erreur);
      refuser('erreur', 'Le message n\'est pas parti.');
    }
  }

  JetonAcces? _jetonMessage(Object? brut) {
    try {
      final message = jsonDecode('$brut');
      if (message is! Map || message['type'] != 'auth') return null;
      final acces = message['acces'];
      if (acces is! String || acces.isEmpty) return null;
      return lireAcces(acces, config.jwtSecret);
    } on Object {
      return null;
    }
  }

  JetonAcces? _jetonWebsocket(Request requete) {
    final entete = requete.headers['authorization'];
    if (entete != null && entete.startsWith('Bearer ')) {
      return lireAcces(entete.substring(7), config.jwtSecret);
    }
    return null;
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
        '${requete.method} ${_cheminJournal(requete.url.path)} ${reponse.statusCode}',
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
        journal.ecrire(
          '${requete.method} ${_cheminJournal(requete.url.path)} 500',
        );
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

/// Ni code de salle, ni identifiant de compte dans le journal.
String _cheminJournal(String chemin) => chemin.replaceFirstMapped(
  RegExp(r'v1/(parties|camarades|blocages)/[^/]+'),
  (m) => 'v1/${m[1]}/*',
);

bool _uuid(String valeur) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
).hasMatch(valeur);
