/// Salon, partie, scores et discussion écrite (LUM-151, LUM-152, LUM-153).
///
/// L'état vit en mémoire. Le serveur ou l'application en est le propriétaire.
/// Rien n'est écrit dans le journal du livre. Les messages disparaissent
/// quand la salle se termine ou s'annule. Aucun audio n'est conservé.
library;

import '../model/answer.dart';
import '../model/question.dart';
import '../ports/answer_validator.dart';
import 'camarades.dart';
import 'question_publique.dart';
import 'regles.dart';

/// État d'une salle.
enum StatutSalle { attente, enCours, terminee, annulee }

/// Un joueur de la salle. Pas de courriel.
class JoueurPartie {
  JoueurPartie({
    required this.compteId,
    required this.nom,
    required this.vuLe,
    this.present = true,
  });

  final String compteId;
  final String nom;
  DateTime vuLe;
  bool present;
}

/// Un message du fil. Il n'est pas conservé après la salle.
class MessageSalle {
  const MessageSalle({
    required this.compteId,
    required this.nom,
    required this.texte,
  });

  final String compteId;
  final String nom;
  final String texte;
}

/// Ce qu'un joueur a répondu à une question.
class ReponseEnregistree {
  const ReponseEnregistree({
    required this.points,
    required this.tempsEcoule,
    required this.juste,
  });

  final int points;
  final bool tempsEcoule;
  final bool juste;
}

/// La correction montrée une fois la question close.
class CorrectionQuestion {
  const CorrectionQuestion({
    required this.attendue,
    required this.versets,
    required this.justeParJoueur,
  });

  final String attendue;
  final List<String> versets;
  final Map<String, bool> justeParJoueur;
}

/// L'état complet d'une salle. Les questions complètes restent ici : les
/// joueurs reçoivent [questionPublique] tant que la correction n'est pas là.
class SalleEtat {
  SalleEtat({
    required this.code,
    required this.hoteId,
    required this.livreId,
    required this.nomLivre,
    required this.niveau,
    required this.places,
    required this.creeLe,
    required this.expireLe,
    required this.questions,
    required List<JoueurPartie> joueurs,
  }) : joueurs = joueurs;

  final String code;
  final String hoteId;
  final String livreId;
  final String nomLivre;
  final int niveau;
  int places;
  final DateTime creeLe;
  final DateTime expireLe;
  final List<Question> questions;
  final List<JoueurPartie> joueurs;

  StatutSalle statut = StatutSalle.attente;
  int indexQuestion = 0;
  DateTime? questionOuverteLe;
  bool correctionVisible = false;
  CorrectionQuestion? correction;
  BilanPartie? bilan;
  final List<MessageSalle> messages = [];
  final Map<String, Map<int, ReponseEnregistree>> _reponses = {};
  final Map<String, List<DateTime>> _envois = {};

  bool get discussionOuverte =>
      statut == StatutSalle.attente ||
      statut == StatutSalle.terminee ||
      (statut == StatutSalle.enCours && correctionVisible);

  int scoreDe(String compteId) {
    final reponses = _reponses[compteId];
    if (reponses == null) return 0;
    var total = 0;
    for (final reponse in reponses.values) {
      total += reponse.points;
    }
    return total;
  }

  bool aRepondu(String compteId, int index) =>
      _reponses[compteId]?.containsKey(index) ?? false;

  Map<String, int> get scores => {
    for (final joueur in joueurs) joueur.compteId: scoreDe(joueur.compteId),
  };

  /// Le premier joueur présent qui n'a pas encore répondu.
  String? get tourDe {
    if (statut != StatutSalle.enCours || correctionVisible) return null;
    for (final joueur in joueurs) {
      if (joueur.present && !aRepondu(joueur.compteId, indexQuestion)) {
        return joueur.compteId;
      }
    }
    return null;
  }

  Question? get questionCourante =>
      statut == StatutSalle.enCours && indexQuestion < questions.length
      ? questions[indexQuestion]
      : null;

  Map<String, Object?>? get questionPubliqueCourante {
    final question = questionCourante;
    if (question == null) return null;
    return questionPublique(question);
  }
}

/// Résultat d'une action. [erreur] est un code stable, ou `null`.
class ResultatSalle {
  const ResultatSalle({this.salle, this.erreur});

  final SalleEtat? salle;
  final String? erreur;

  bool get ok => erreur == null;
}

/// Le registre des salles ouvertes sur cet appareil ou ce serveur.
class MoteurSalles {
  MoteurSalles({
    required this.validateur,
    required this.carnet,
    this.maintenant,
    this.tirage,
  });

  final AnswerValidator validateur;
  final CarnetCamarades carnet;
  final DateTime Function()? maintenant;
  final int Function()? tirage;

  final Map<String, SalleEtat> _salles = {};

  DateTime get _maintenant => (maintenant ?? DateTime.now)();

  SalleEtat? parCode(String code) => _salles[normaliserCode(code)];

  ResultatSalle creer({
    required String compteId,
    required String nom,
    required String livreId,
    required String nomLivre,
    required int niveau,
    required int places,
    required List<Question> questions,
  }) {
    if (!placesAcceptees(places)) {
      return const ResultatSalle(erreur: 'places');
    }
    if (questions.length != questionsParPartie) {
      return const ResultatSalle(erreur: 'serie');
    }
    final instant = _maintenant;
    final code = codeDepuisTirage(
      tirage?.call() ?? instant.microsecondsSinceEpoch,
      _salles.keys.toSet(),
    );
    final salle = SalleEtat(
      code: code,
      hoteId: compteId,
      livreId: livreId,
      nomLivre: nomLivre,
      niveau: niveau,
      places: places,
      creeLe: instant,
      expireLe: instant.add(dureeCode),
      questions: questions,
      joueurs: [JoueurPartie(compteId: compteId, nom: nom, vuLe: instant)],
    );
    _salles[code] = salle;
    return ResultatSalle(salle: salle);
  }

  ResultatSalle rejoindre({
    required String code,
    required String compteId,
    required String nom,
  }) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    if (etat.statut == StatutSalle.annulee) {
      return const ResultatSalle(erreur: 'annulee');
    }
    if (etat.statut == StatutSalle.attente &&
        _maintenant.isAfter(etat.expireLe)) {
      return const ResultatSalle(erreur: 'expire');
    }
    for (final joueur in etat.joueurs) {
      if (carnet.estBloque(compteId, joueur.compteId)) {
        return const ResultatSalle(erreur: 'bloque');
      }
    }
    for (final joueur in etat.joueurs) {
      if (joueur.compteId == compteId) {
        joueur.present = true;
        joueur.vuLe = _maintenant;
        return ResultatSalle(salle: etat);
      }
    }
    if (etat.joueurs.length >= etat.places) {
      return const ResultatSalle(erreur: 'pleine');
    }
    if (etat.statut != StatutSalle.attente) {
      return const ResultatSalle(erreur: 'fermee');
    }
    etat.joueurs.add(
      JoueurPartie(compteId: compteId, nom: nom, vuLe: _maintenant),
    );
    if (etat.joueurs.length == etat.places) _ouvrir(etat);
    return ResultatSalle(salle: etat);
  }

  ResultatSalle quitter({required String code, required String compteId}) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    if (etat.statut == StatutSalle.attente && compteId == etat.hoteId) {
      etat.statut = StatutSalle.annulee;
      etat.messages.clear();
      return ResultatSalle(salle: etat);
    }
    etat.joueurs.removeWhere((joueur) => joueur.compteId == compteId);
    if (etat.statut == StatutSalle.attente &&
        etat.joueurs.isNotEmpty &&
        etat.places > etat.joueurs.length) {
      // La place se libère. Le nombre choisi ne change pas.
    }
    return ResultatSalle(salle: etat);
  }

  /// L'hôte baisse le nombre de places, pas sous 2 ni sous les présents.
  ResultatSalle baisserPlaces({
    required String code,
    required String compteId,
    required int places,
  }) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    if (compteId != etat.hoteId) return const ResultatSalle(erreur: 'hote');
    if (etat.statut != StatutSalle.attente) {
      return const ResultatSalle(erreur: 'fermee');
    }
    if (places < 2 || places > 4 || places < etat.joueurs.length) {
      return const ResultatSalle(erreur: 'places');
    }
    etat.places = places;
    if (etat.joueurs.length == etat.places) _ouvrir(etat);
    return ResultatSalle(salle: etat);
  }

  ResultatSalle repondre({
    required String code,
    required String compteId,
    required UserAnswer reponse,
  }) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    final joueur = _joueur(etat, compteId);
    if (joueur == null || !joueur.present) {
      return const ResultatSalle(erreur: 'absent');
    }
    if (etat.statut != StatutSalle.enCours || etat.correctionVisible) {
      return const ResultatSalle(erreur: 'fermee');
    }
    joueur.vuLe = _maintenant;
    final index = etat.indexQuestion;
    if (etat.aRepondu(compteId, index)) return ResultatSalle(salle: etat);
    final question = etat.questions[index];
    final resultat = validateur.validate(question, reponse);
    etat._reponses.putIfAbsent(compteId, () => {})[index] = ReponseEnregistree(
      points: pointsDe(resultat),
      tempsEcoule: false,
      juste: resultat.status == AnswerStatus.correct,
    );
    if (_toutLeMondeARepondu(etat))
      _clore(etat, resultat.expectedAnswer, resultat.referenceVerseIds);
    return ResultatSalle(salle: etat);
  }

  /// Clôt la question si le temps imparti est dépassé. Les silencieux ont 0.
  ResultatSalle cloturerSiTemps({required String code}) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    if (etat.statut != StatutSalle.enCours || etat.correctionVisible) {
      return ResultatSalle(salle: etat);
    }
    final ouverte = etat.questionOuverteLe;
    final question = etat.questionCourante;
    if (ouverte == null || question == null) return ResultatSalle(salle: etat);
    if (_maintenant.difference(ouverte) < tempsImparti(question.patternId)) {
      return ResultatSalle(salle: etat);
    }
    final index = etat.indexQuestion;
    for (final joueur in etat.joueurs.where((j) => j.present)) {
      if (!etat.aRepondu(joueur.compteId, index)) {
        etat._reponses.putIfAbsent(
          joueur.compteId,
          () => {},
        )[index] = const ReponseEnregistree(
          points: 0,
          tempsEcoule: true,
          juste: false,
        );
      }
    }
    final apercu = validateur.validate(question, _reponseNeutre(question));
    _clore(etat, apercu.expectedAnswer, apercu.referenceVerseIds);
    return ResultatSalle(salle: etat);
  }

  ResultatSalle questionSuivante({required String code}) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    if (!etat.correctionVisible) return const ResultatSalle(erreur: 'fermee');
    final suivant = etat.indexQuestion + 1;
    if (suivant >= etat.questions.length) {
      _terminer(etat);
      return ResultatSalle(salle: etat);
    }
    etat.indexQuestion = suivant;
    etat.correctionVisible = false;
    etat.correction = null;
    etat.questionOuverteLe = _maintenant;
    return ResultatSalle(salle: etat);
  }

  ResultatSalle message({
    required String code,
    required String compteId,
    required String texte,
  }) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    final propre = texte.trim();
    if (propre.isEmpty) return const ResultatSalle(erreur: 'vide');
    if (propre.length > 200) return const ResultatSalle(erreur: 'long');
    if (!etat.discussionOuverte) {
      return const ResultatSalle(erreur: 'question_en_cours');
    }
    final joueur = _joueur(etat, compteId);
    if (joueur == null) return const ResultatSalle(erreur: 'absent');
    final instant = _maintenant;
    final envois = etat._envois.putIfAbsent(compteId, () => []);
    envois.removeWhere(
      (envoi) => instant.difference(envoi) > const Duration(minutes: 1),
    );
    if (envois.length >= 10) return const ResultatSalle(erreur: 'debit');
    envois.add(instant);
    joueur.vuLe = instant;
    etat.messages.add(
      MessageSalle(compteId: compteId, nom: joueur.nom, texte: propre),
    );
    return ResultatSalle(salle: etat);
  }

  /// Marque absents ceux qui n'ont pas donné signe de vie depuis 60 s.
  ResultatSalle appliquerAbsences({required String code}) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    if (etat.statut != StatutSalle.enCours) return ResultatSalle(salle: etat);
    final instant = _maintenant;
    for (final joueur in etat.joueurs) {
      if (joueur.present && estAbsent(joueur.vuLe, instant)) {
        joueur.present = false;
      }
    }
    final presents = etat.joueurs.where((joueur) => joueur.present).toList();
    if (presents.isEmpty) {
      _terminer(etat);
      return ResultatSalle(salle: etat);
    }
    if (!etat.correctionVisible && _toutLeMondeARepondu(etat)) {
      final question = etat.questions[etat.indexQuestion];
      final apercu = validateur.validate(question, _reponseNeutre(question));
      _clore(etat, apercu.expectedAnswer, apercu.referenceVerseIds);
    }
    return ResultatSalle(salle: etat);
  }

  /// Le joueur est encore là. Sert au délai d'absence de 60 secondes.
  ResultatSalle presenter({required String code, required String compteId}) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    final joueur = _joueur(etat, compteId);
    if (joueur == null || !joueur.present) {
      return const ResultatSalle(erreur: 'absent');
    }
    joueur.vuLe = _maintenant;
    return ResultatSalle(salle: etat);
  }

  /// Sur un seul appareil, tout le monde est devant l'écran.
  ResultatSalle presenterToutLeMonde({required String code}) {
    final salle = _exiger(code);
    if (salle is ResultatSalle) return salle;
    final etat = salle as SalleEtat;
    final instant = _maintenant;
    for (final joueur in etat.joueurs) {
      if (joueur.present) joueur.vuLe = instant;
    }
    return ResultatSalle(salle: etat);
  }

  void _ouvrir(SalleEtat etat) {
    etat.statut = StatutSalle.enCours;
    etat.indexQuestion = 0;
    etat.questionOuverteLe = _maintenant;
    etat.correctionVisible = false;
  }

  void _clore(SalleEtat etat, String attendue, List<String> versets) {
    final index = etat.indexQuestion;
    etat.correctionVisible = true;
    etat.correction = CorrectionQuestion(
      attendue: attendue,
      versets: versets,
      justeParJoueur: {
        for (final joueur in etat.joueurs)
          joueur.compteId:
              etat._reponses[joueur.compteId]?[index]?.juste ?? false,
      },
    );
  }

  void _terminer(SalleEtat etat) {
    etat.statut = StatutSalle.terminee;
    etat.bilan = classement([
      for (final joueur in etat.joueurs)
        (
          compteId: joueur.compteId,
          nom: joueur.nom,
          score: etat.scoreDe(joueur.compteId),
        ),
    ]);
    etat.messages.clear();
  }

  bool _toutLeMondeARepondu(SalleEtat etat) {
    final presents = etat.joueurs.where((joueur) => joueur.present);
    if (presents.isEmpty) return false;
    return presents.every(
      (joueur) => etat.aRepondu(joueur.compteId, etat.indexQuestion),
    );
  }

  Object _exiger(String code) {
    final etat = _salles[normaliserCode(code)];
    if (etat == null) return const ResultatSalle(erreur: 'inconnu');
    return etat;
  }

  JoueurPartie? _joueur(SalleEtat etat, String compteId) {
    for (final joueur in etat.joueurs) {
      if (joueur.compteId == compteId) return joueur;
    }
    return null;
  }
}

/// Une réponse factice, seulement pour lire la réponse attendue quand
/// personne n'a répondu avant la fin du temps.
UserAnswer _reponseNeutre(Question question) => switch (question.answerKey) {
  ChoiceAnswerKey() => const UserAnswer.choice(choiceIndex: -1),
  TypingAnswerKey(:final blanks) => UserAnswer.typing(
    blanks: List.filled(blanks.length, ''),
  ),
  OrderingAnswerKey(:final items) => UserAnswer.ordering(
    order: [for (var i = 0; i < items.length; i++) i],
  ),
  TrueFalseAnswerKey() => const UserAnswer.trueFalse(value: false),
};
