import 'dart:async';
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/couche_donnees.dart';
import '../providers/jeu.dart';

const _cleSession = 'partie_session';

/// Ce que l'écran de partie affiche.
class EtatPartie {
  const EtatPartie({
    this.prete = false,
    this.chargement = false,
    this.prenom = '',
    this.compteId = '',
    this.erreur,
    this.code = '',
    this.nomLivre = '',
    this.places = 0,
    this.hote = false,
    this.joueurs = const [],
    this.scores = const {},
    this.tourDe,
    this.question,
    this.versets = const {},
    this.position = 1,
    this.discussionOuverte = true,
    this.messages = const [],
    this.correction,
    this.bilan,
    this.annulee = false,
    this.voixOuverte = false,
    this.voixRepli = false,
    this.noms = const {},
  });

  final bool prete;
  final bool chargement;
  final String prenom;
  final String compteId;
  final String? erreur;
  final String code;
  final String nomLivre;
  final int places;
  final bool hote;
  final List<JoueurPartie> joueurs;
  final Map<String, int> scores;
  final String? tourDe;
  final Question? question;
  final Map<String, Verse> versets;
  final int position;
  final bool discussionOuverte;
  final List<MessageSalle> messages;
  final CorrectionQuestion? correction;
  final BilanPartie? bilan;
  final bool annulee;
  final bool voixOuverte;
  final bool voixRepli;
  final Map<String, String> noms;

  bool get enSalle => code.isNotEmpty && !annulee && bilan == null;
}

class SessionPartie extends Notifier<EtatPartie> {
  MoteurSalles? _moteur;
  final CarnetCamarades carnet = CarnetCamarades();
  final SessionVoix _voix = SessionVoix();
  final Map<String, String> _noms = {};
  String _compteId = '';
  String _prenom = '';
  Timer? _voixTimer;

  @override
  EtatPartie build() {
    ref.onDispose(() => _voixTimer?.cancel());
    _charger();
    return const EtatPartie();
  }

  Future<void> _charger() async {
    final validateur = await ref.read(validateurProvider.future);
    _moteur = MoteurSalles(validateur: validateur, carnet: carnet);
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      final brut = prefs.getString(_cleSession);
      if (brut != null) {
        final carte = jsonDecode(brut) as Map<String, Object?>;
        _compteId = carte['id'] as String? ?? '';
        _prenom = carte['prenom'] as String? ?? '';
        final noms = carte['noms'];
        if (noms is Map) {
          _noms.addAll(noms.map((cle, valeur) => MapEntry('$cle', '$valeur')));
        }
        final liens = carte['liens'];
        if (liens is List) {
          carnet.importer([
            for (final lien in liens)
              if (lien is Map) Map<String, Object?>.from(lien),
          ]);
        }
      }
    } on Object {
      // Hors d'une application : la partie reste en mémoire.
    }
    if (_compteId.isEmpty) {
      _compteId = 'local-${DateTime.now().microsecondsSinceEpoch}';
    }
    _noms[_compteId] = _prenom;
    state = EtatPartie(
      prete: true,
      prenom: _prenom,
      compteId: _compteId,
      noms: Map.of(_noms),
    );
    await _sauver();
  }

  Future<void> definirPrenom(String prenom) async {
    final propre = prenom.trim();
    if (propre.isEmpty) return;
    _prenom = propre;
    _noms[_compteId] = propre;
    state = _copie(prenom: propre);
    await _sauver();
  }

  Future<void> creer({
    required String livreId,
    required String nomLivre,
    required int niveau,
    required int places,
  }) async {
    final moteur = _moteur;
    if (moteur == null || _prenom.isEmpty) return;
    state = _copie(chargement: true, erreur: null);
    final questions = await serieDePartie(
      generateur: ref.read(generateurProvider),
      livre: livreId,
      niveau: niveau,
      graine: DateTime.now().microsecondsSinceEpoch,
    );
    if (questions == null) {
      state = _copie(
        chargement: false,
        erreur: 'Ce livre n\'a pas assez de versets pour ce niveau.',
      );
      return;
    }
    final resultat = moteur.creer(
      compteId: _compteId,
      nom: _prenom,
      livreId: livreId,
      nomLivre: nomLivre,
      niveau: niveau,
      places: places,
      questions: questions,
    );
    await _appliquer(resultat);
  }

  Future<void> ajouterJoueur(String prenom) async {
    final moteur = _moteur;
    final propre = prenom.trim();
    if (moteur == null || propre.isEmpty || state.code.isEmpty) return;
    final id = 'invite-${DateTime.now().microsecondsSinceEpoch}';
    _noms[id] = propre;
    moteur.presenterToutLeMonde(code: state.code);
    await _appliquer(
      moteur.rejoindre(code: state.code, compteId: id, nom: propre),
    );
  }

  Future<void> rejoindre(String code, String prenom) async {
    final moteur = _moteur;
    final propre = prenom.trim();
    if (moteur == null || propre.isEmpty) return;
    await definirPrenom(propre);
    await _appliquer(
      moteur.rejoindre(
        code: normaliserCode(code),
        compteId: _compteId,
        nom: propre,
      ),
    );
  }

  Future<void> commencerAuNombrePresent() async {
    final moteur = _moteur;
    final salle = moteur?.parCode(state.code);
    if (moteur == null || salle == null) return;
    await _appliquer(
      moteur.baisserPlaces(
        code: salle.code,
        compteId: _compteId,
        places: salle.joueurs.length,
      ),
    );
  }

  Future<void> annuler() async {
    final moteur = _moteur;
    if (moteur == null || state.code.isEmpty) return;
    await _appliquer(moteur.quitter(code: state.code, compteId: _compteId));
  }

  Future<void> repondre(UserAnswer reponse) async {
    final moteur = _moteur;
    final tour = state.tourDe;
    if (moteur == null || tour == null) return;
    _fermerVoix();
    moteur.presenterToutLeMonde(code: state.code);
    await _appliquer(
      moteur.repondre(code: state.code, compteId: tour, reponse: reponse),
    );
  }

  Future<void> questionSuivante() async {
    final moteur = _moteur;
    if (moteur == null) return;
    _fermerVoix();
    await _appliquer(moteur.questionSuivante(code: state.code));
  }

  Future<void> envoyer(String texte) async {
    final moteur = _moteur;
    if (moteur == null) return;
    await _appliquer(
      moteur.message(code: state.code, compteId: _compteId, texte: texte),
    );
  }

  void parler() {
    final salle = _moteur?.parCode(state.code);
    _voix.appuyer(
      autorisee: salle?.discussionOuverte ?? false,
      microDisponible: true,
      maintenant: DateTime.now(),
    );
    _voixTimer?.cancel();
    if (_voix.ouverte) {
      _voixTimer = Timer(dureeAppuiVoix, _fermerVoix);
    }
    state = _copie(voixOuverte: _voix.ouverte, voixRepli: _voix.repli);
  }

  void relacher() => _fermerVoix();

  void _fermerVoix() {
    _voixTimer?.cancel();
    _voix.relacher();
    if (state.voixOuverte || state.voixRepli) {
      state = _copie(voixOuverte: false);
    }
  }

  Future<void> devenirCamarade(String autreId) async {
    carnet.demander(_compteId, autreId);
    // Sur cet appareil, l'autre joueur n'a pas son propre écran : sa place
    // accepte tout de suite. Deux comptes distincts devront chacun accepter.
    if (autreId.startsWith('invite-')) {
      carnet.demander(autreId, _compteId);
    }
    await _sauver();
    state = _copie();
  }

  Future<void> accepterCamarade(String autreId) async {
    carnet.accepter(_compteId, autreId);
    await _sauver();
    state = _copie();
  }

  Future<void> refuserCamarade(String autreId) async {
    carnet.refuser(_compteId, autreId);
    await _sauver();
    state = _copie();
  }

  Future<void> retirerCamarade(String autreId) async {
    carnet.retirer(_compteId, autreId);
    await _sauver();
    state = _copie();
  }

  Future<void> bloquer(String autreId) async {
    carnet.bloquer(_compteId, autreId);
    await _sauver();
    state = _copie();
  }

  Future<void> effacerCompte() async {
    carnet.effacerCompte(_compteId);
    await _sauver();
    state = _copie();
  }

  Future<void> quitterBilan() async {
    _fermerVoix();
    state = EtatPartie(
      prete: true,
      prenom: _prenom,
      compteId: _compteId,
      noms: Map.of(_noms),
    );
  }

  Future<void> _appliquer(ResultatSalle resultat) async {
    final salle = resultat.salle;
    if (!resultat.ok || salle == null) {
      state = _copie(chargement: false, erreur: _message(resultat.erreur));
      return;
    }
    final versets = await _versetsDe(salle.questionCourante);
    final nomTour = salle.tourDe;
    state = EtatPartie(
      prete: true,
      prenom: _prenom,
      compteId: _compteId,
      code: salle.code,
      nomLivre: salle.nomLivre,
      places: salle.places,
      hote: salle.hoteId == _compteId,
      joueurs: [...salle.joueurs],
      scores: salle.scores,
      tourDe: nomTour,
      question: salle.correctionVisible ? null : salle.questionCourante,
      versets: versets,
      position: salle.indexQuestion + 1,
      discussionOuverte: salle.discussionOuverte,
      messages: [...salle.messages],
      correction: salle.correction,
      bilan: salle.bilan,
      annulee: salle.statut == StatutSalle.annulee,
      voixOuverte: _voix.ouverte,
      noms: Map.of(_noms),
    );
    await _sauver();
  }

  Future<Map<String, Verse>> _versetsDe(Question? question) async {
    if (question == null) return const {};
    final donnees = await ref.read(coucheDonneesProvider.future);
    final ids = {
      ...question.supportVerseIds,
      if (question.passageVerseId != null) question.passageVerseId!,
    };
    final versets = <String, Verse>{};
    for (final id in ids) {
      final verset = await donnees.corpus.verse(id);
      if (verset != null) versets[id] = verset;
    }
    return versets;
  }

  EtatPartie _copie({
    bool? chargement,
    String? erreur,
    String? prenom,
    bool voixOuverte = false,
    bool voixRepli = false,
  }) => EtatPartie(
    prete: state.prete,
    chargement: chargement ?? state.chargement,
    prenom: prenom ?? state.prenom,
    compteId: _compteId,
    erreur: erreur,
    code: state.code,
    nomLivre: state.nomLivre,
    places: state.places,
    hote: state.hote,
    joueurs: state.joueurs,
    scores: state.scores,
    tourDe: state.tourDe,
    question: state.question,
    versets: state.versets,
    position: state.position,
    discussionOuverte: state.discussionOuverte,
    messages: state.messages,
    correction: state.correction,
    bilan: state.bilan,
    annulee: state.annulee,
    voixOuverte: voixOuverte,
    voixRepli: voixRepli,
    noms: Map.of(_noms),
  );

  Future<void> _sauver() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      await prefs.setString(
        _cleSession,
        jsonEncode({
          'id': _compteId,
          'prenom': _prenom,
          'noms': _noms,
          'liens': carnet.exporter(),
        }),
      );
    } on Object {
      // La partie en cours reste jouable sans stockage.
    }
  }

  String _message(String? code) => switch (code) {
    'places' => 'Choisissez 2, 3 ou 4 joueurs.',
    'inconnu' => 'Code inconnu.',
    'expire' => 'Cette salle a expiré.',
    'annulee' => 'La partie a été annulée.',
    'pleine' => 'La salle est pleine.',
    'bloque' => 'Vous ne pouvez pas rejoindre cette salle.',
    'vide' => 'Écrivez un message.',
    'long' => '200 caractères au plus.',
    'debit' => 'Attendez un peu avant d\'envoyer un autre message.',
    'question_en_cours' => 'La discussion reprend après la correction.',
    _ => 'Cette action n\'est pas possible.',
  };
}

final sessionPartieProvider = NotifierProvider<SessionPartie, EtatPartie>(
  SessionPartie.new,
);
