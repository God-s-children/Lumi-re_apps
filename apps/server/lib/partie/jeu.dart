import 'dart:async';

import 'package:domain/domain.dart';
import 'package:postgres/postgres.dart';

import '../db/magasin.dart';
import 'salon.dart';

/// Tire les 10 questions d'une partie. `null` si le livre est trop court.
typedef TirerSerie = Future<List<Question>?> Function({
  required String livre,
  required int niveau,
  required int graine,
});

/// Versets à montrer après la correction.
typedef VersetsDe = Future<List<Map<String, String>>> Function(
  List<String> ids,
);

/// Déroulement d'une partie : questions, scores, absence (LUM-152).
///
/// Rien n'est écrit dans le journal de progression du livre.
class JeuPartie {
  JeuPartie({
    required this.magasin,
    required this.salon,
    required this.tirer,
    required this.maintenant,
    VersetsDe? versets,
    AnswerValidator? validateur,
    this.pauseCloture = const Duration(seconds: 8),
    this.signalerErreur,
  }) : versets = versets ?? ((_) async => const []),
       validateur =
           validateur ?? LexicalAnswerValidator(ProperNameLexicon(const []));

  final MagasinPostgres magasin;
  final SalonDirect salon;
  final TirerSerie tirer;
  final VersetsDe versets;
  final AnswerValidator validateur;
  final DateTime Function() maintenant;
  final Duration pauseCloture;
  final void Function(Object erreur)? signalerErreur;

  Timer? _veille;
  var _balayage = false;
  final Map<String, String> _publie = {};

  /// Dernière présence notée de chaque joueur, le temps de [_ecartPresence].
  final Map<(String, String), DateTime> _presences = {};

  /// Chaque message reçu vaut une présence. Une rafale ne doit pas devenir
  /// autant d'écritures (LUM-168) ; l'absence se compte en dizaines de
  /// secondes, l'écart ne change rien pour le joueur.
  static const _ecartPresence = Duration(seconds: 5);

  /// Parties dont l'erreur en cours est déjà signalée.
  final Set<String> _abimees = {};

  void demarrerVeille() {
    _veille ??= Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_tour());
    });
  }

  /// Une erreur dans une tâche que personne n'attend arrêterait tout le
  /// serveur : elle est signalée, et le tour suivant reprend. Un tour plus
  /// long qu'une seconde n'en laisse pas un autre commencer.
  Future<void> _tour() async {
    if (_balayage) return;
    _balayage = true;
    try {
      await balayer();
    } on Object catch (erreur) {
      signalerErreur?.call(erreur);
    } finally {
      _balayage = false;
    }
  }

  void arreter() {
    _veille?.cancel();
    _veille = null;
  }

  /// Enregistre la série avant le passage `enCours`. Faux si elle manque.
  Future<bool> preparer(Session session, Salle salle) async {
    final deja = await magasin.questionsDe(salle.id, session: session);
    if (deja.length == questionsParPartie) return true;
    final serie = await tirer(
      livre: salle.livre,
      niveau: salle.niveau,
      graine: salle.graine,
    );
    if (serie == null || serie.length < questionsParPartie) return false;
    await magasin.enregistrerQuestions(salle.id, [
      for (final question in serie.take(questionsParPartie)) question.toJson(),
    ], session: session);
    final debut = maintenant().toUtc();
    // L'absence se compte à partir d'ici : on peut attendre les autres bien
    // plus d'une minute dans la salle.
    await magasin.tousPresents(salle.id, debut, session: session);
    await magasin.ouvrirQuestion(
      salle.id,
      index: 0,
      quand: debut,
      phase: 'question',
      session: session,
    );
    return true;
  }

  Future<void> annoncerDebut(String code) async {
    final message = await messageCourant(code);
    if (message != null) salon.diffuser(code, message);
  }

  Future<Map<String, Object?>?> messageCourant(String code) async {
    final salle = await magasin.salleParCode(code);
    if (salle == null) return null;
    if (salle.statut == 'terminee') return _bilan(salle);
    if (salle.statut != 'enCours') return null;
    await _echeances(salle);
    final actuelle = await magasin.salleParCode(code);
    if (actuelle == null) return null;
    if (actuelle.statut == 'terminee') return _bilan(actuelle);
    if (actuelle.phase == 'cloture') return _cloture(actuelle);
    return _question(actuelle);
  }

  Future<Map<String, Object?>> etatJeu(Salle salle) async {
    final joueurs = await magasin.joueursDe(salle.id);
    return {
      'index': salle.questionIndex,
      'phase': salle.phase,
      'scores': [
        for (final joueur in joueurs)
          {
            'compteId': joueur.compteId,
            'nom': joueur.nom,
            'score': joueur.score,
            'absent': joueur.absent || joueur.parti,
          },
      ],
    };
  }

  /// Enregistre la première réponse. Une seconde est ignorée.
  Future<String?> repondre({
    required String code,
    required String compteId,
    required int index,
    required Map<String, Object?> reponse,
  }) async {
    String? refus;
    await magasin.avecSalleVerrouillee(code, (session, salle) async {
      await _echeancesVerrouillees(session, salle);
      final actuelle = await _relire(session, code) ?? salle;
      // Renvoyée après une coupure, une réponse déjà comptée n'est pas « trop
      // tard » (LUM-169).
      if (await magasin.aRepondu(
        actuelle.id,
        index,
        compteId,
        session: session,
      )) {
        return;
      }
      final joueursAvant = await magasin.joueursDe(
        actuelle.id,
        session: session,
      );
      final joueurAvant = joueursAvant
          .where((j) => j.compteId == compteId)
          .firstOrNull;
      if (joueurAvant != null && !joueurAvant.present) {
        refus = 'absent';
        return;
      }
      if (actuelle.statut != 'enCours' || actuelle.phase != 'question') {
        refus = 'close';
        return;
      }
      if (actuelle.questionIndex != index) {
        refus = 'index';
        return;
      }
      final joueurs = await magasin.joueursDe(actuelle.id, session: session);
      final joueur = joueurs.where((j) => j.compteId == compteId).firstOrNull;
      if (joueur == null) {
        refus = 'interdit';
        return;
      }
      if (!joueur.present) {
        refus = 'absent';
        return;
      }
      final questions = await magasin.questionsDe(
        actuelle.id,
        session: session,
      );
      final question = Question.fromJson(
        Map<String, dynamic>.from(questions[index]),
      );
      late final UserAnswer saisie;
      try {
        saisie = UserAnswer.fromJson(Map<String, dynamic>.from(reponse));
      } on Object {
        refus = 'reponse';
        return;
      }
      final points = pointsReponse(
        validateur: validateur,
        question: question,
        reponse: saisie,
      );
      final neuve = await magasin.enregistrerReponse(
        salleId: actuelle.id,
        index: index,
        compteId: compteId,
        reponse: reponse,
        points: points,
        juste: points == 1,
        session: session,
      );
      if (neuve && points > 0) {
        await magasin.ajouterScore(
          actuelle.id,
          compteId,
          points,
          session: session,
        );
      }
      await _cloreSiPret(session, actuelle);
    });
    if (refus == null) {
      await _publier(code);
      if (pauseCloture == Duration.zero) await _avancerSiClos(code);
    }
    return refus;
  }

  Future<void> vu(String code, String compteId) async {
    final quand = maintenant();
    _presences.removeWhere((_, le) => quand.difference(le) >= _ecartPresence);
    if (_presences.containsKey((code, compteId))) return;
    _presences[(code, compteId)] = quand;
    final salle = await magasin.salleParCode(code);
    if (salle == null || salle.statut != 'enCours') return;
    final joueurs = await magasin.joueursDe(salle.id);
    final joueur = joueurs.where((j) => j.compteId == compteId).firstOrNull;
    if (joueur == null || joueur.parti || joueur.absent) return;
    final vuLe = joueur.vuLe;
    if (vuLe != null && estAbsent(vuLe, maintenant().toUtc())) {
      await magasin.marquerAbsent(salle.id, compteId);
      await _apresAbsence(code);
      return;
    }
    await magasin.marquerVu(salle.id, compteId, maintenant().toUtc());
  }

  /// Retour avant 60 s : le joueur reprend la question en cours.
  Future<void> revenir(String code, String compteId) async {
    final salle = await magasin.salleParCode(code);
    if (salle == null || salle.statut != 'enCours') return;
    final joueurs = await magasin.joueursDe(salle.id);
    final joueur = joueurs.where((j) => j.compteId == compteId).firstOrNull;
    if (joueur == null || joueur.parti) return;
    if (joueur.absent) return;
    final vuLe = joueur.vuLe;
    if (vuLe != null && estAbsent(vuLe, maintenant().toUtc())) {
      await magasin.marquerAbsent(salle.id, compteId);
      await _apresAbsence(code);
      return;
    }
    await magasin.marquerRevenu(salle.id, compteId, maintenant().toUtc());
  }

  Future<void> quitter(String code, String compteId) async {
    await magasin.avecSalleVerrouillee(code, (session, salle) async {
      if (salle.statut != 'enCours') return;
      await magasin.marquerParti(salle.id, compteId, session: session);
      await _cloreSiPret(session, salle);
    });
    await _publier(code);
    if (pauseCloture == Duration.zero) await _avancerSiClos(code);
    await _direSiSeul(code);
  }

  /// Une partie abîmée n'empêche pas les suivantes d'avancer. Son erreur est
  /// signalée une fois, pas à chaque seconde, jusqu'à ce qu'elle reparte.
  Future<void> balayer() async {
    final codes = await magasin.codesEnCours();
    _abimees.retainAll(codes);
    for (final code in codes) {
      try {
        await _publierSiChange(code);
        if (pauseCloture == Duration.zero) await _avancerSiClos(code);
        _abimees.remove(code);
      } on Object catch (erreur) {
        if (_abimees.add(code)) signalerErreur?.call(erreur);
      }
    }
  }

  Future<void> _echeances(Salle salle) async {
    await magasin.avecSalleVerrouillee(salle.code, (session, actuelle) async {
      await _echeancesVerrouillees(session, actuelle);
    });
  }

  Future<void> _echeancesVerrouillees(Session session, Salle salle) async {
    if (salle.statut != 'enCours') return;
    final maintenantUtc = maintenant().toUtc();
    final joueurs = await magasin.joueursDe(salle.id, session: session);
    var absence = false;
    for (final joueur in joueurs) {
      if (joueur.parti || joueur.absent || joueur.vuLe == null) continue;
      if (estAbsent(joueur.vuLe!, maintenantUtc)) {
        await magasin.marquerAbsent(
          salle.id,
          joueur.compteId,
          session: session,
        );
        absence = true;
      }
    }
    final actuelle = await _relire(session, salle.code) ?? salle;
    if (actuelle.phase == 'question' && actuelle.questionOuverteLe != null) {
      final questions = await magasin.questionsDe(
        actuelle.id,
        session: session,
      );
      final index = actuelle.questionIndex ?? 0;
      final question = Question.fromJson(
        Map<String, dynamic>.from(questions[index]),
      );
      final fin = actuelle.questionOuverteLe!.add(
        tempsImparti(question.patternId),
      );
      if (!maintenantUtc.isBefore(fin)) {
        await _clore(session, actuelle);
        return;
      }
    }
    if (actuelle.phase == 'cloture' && actuelle.questionOuverteLe != null) {
      final suite = actuelle.questionOuverteLe!.add(pauseCloture);
      if (!maintenantUtc.isBefore(suite)) {
        await _avancer(session, actuelle);
      }
    }
    if (absence) await _cloreSiPret(session, actuelle);
  }

  Future<void> _cloreSiPret(Session session, Salle salle) async {
    final actuelle = await _relire(session, salle.code) ?? salle;
    if (actuelle.phase != 'question') return;
    final joueurs = await magasin.joueursDe(actuelle.id, session: session);
    final presents = [
      for (final joueur in joueurs)
        if (joueur.present) joueur,
    ];
    if (presents.isEmpty) return;
    final reponses = await magasin.reponsesDe(
      actuelle.id,
      actuelle.questionIndex ?? 0,
      session: session,
    );
    final repondu = {for (final reponse in reponses) reponse.compteId};
    if (presents.every((joueur) => repondu.contains(joueur.compteId))) {
      await _clore(session, actuelle);
    }
  }

  Future<void> _clore(Session session, Salle salle) async {
    final index = salle.questionIndex ?? 0;
    final joueurs = await magasin.joueursDe(salle.id, session: session);
    final reponses = await magasin.reponsesDe(
      salle.id,
      index,
      session: session,
    );
    final repondu = {for (final reponse in reponses) reponse.compteId};
    for (final joueur in joueurs) {
      if (repondu.contains(joueur.compteId)) continue;
      await magasin.enregistrerReponse(
        salleId: salle.id,
        index: index,
        compteId: joueur.compteId,
        reponse: null,
        points: 0,
        juste: false,
        session: session,
      );
    }
    await magasin.ouvrirQuestion(
      salle.id,
      index: index,
      quand: maintenant().toUtc(),
      phase: 'cloture',
      session: session,
    );
  }

  Future<void> _avancer(Session session, Salle salle) async {
    final index = salle.questionIndex ?? 0;
    if (index + 1 >= questionsParPartie) {
      await magasin.changerStatut(salle.id, 'terminee', session: session);
      await magasin.ouvrirQuestion(
        salle.id,
        index: index,
        quand: maintenant().toUtc(),
        phase: 'bilan',
        session: session,
      );
      return;
    }
    await magasin.ouvrirQuestion(
      salle.id,
      index: index + 1,
      quand: maintenant().toUtc(),
      phase: 'question',
      session: session,
    );
  }

  Future<void> _apresAbsence(String code) async {
    await magasin.avecSalleVerrouillee(code, (session, salle) async {
      await _cloreSiPret(session, salle);
    });
    await _publier(code);
    if (pauseCloture == Duration.zero) await _avancerSiClos(code);
    await _direSiSeul(code);
  }

  Future<void> _direSiSeul(String code) async {
    final salle = await magasin.salleParCode(code);
    if (salle == null || salle.statut != 'enCours') return;
    final joueurs = await magasin.joueursDe(salle.id);
    final presents = joueurs.where((joueur) => joueur.present).length;
    if (presents < 2) {
      salon.diffuser(code, {
        'type': 'seul',
        'message': 'Vous êtes seul. La partie s\'arrête.',
      });
    }
  }

  Future<void> _publier(String code) async {
    final message = await messageCourant(code);
    if (message != null) salon.diffuser(code, message);
    await _direSiSeul(code);
  }

  Future<void> _publierSiChange(String code) async {
    final salle = await magasin.salleParCode(code);
    if (salle == null) return;
    final avant = '${salle.statut}:${salle.phase}:${salle.questionIndex}';
    await _echeances(salle);
    final apres = await magasin.salleParCode(code);
    if (apres == null) return;
    final cle = '${apres.statut}:${apres.phase}:${apres.questionIndex}';
    if (cle == avant && _publie[code] == cle) return;
    _publie[code] = cle;
    final message = await messageCourant(code);
    if (message != null) salon.diffuser(code, message);
    await _direSiSeul(code);
  }

  Future<Map<String, Object?>> _question(Salle salle) async {
    final questions = await magasin.questionsDe(salle.id);
    final index = salle.questionIndex ?? 0;
    final question = Question.fromJson(
      Map<String, dynamic>.from(questions[index]),
    );
    final ouverte = salle.questionOuverteLe ?? maintenant().toUtc();
    final duree = tempsImparti(question.patternId);
    final fin = ouverte.add(duree);
    final reste = fin.difference(maintenant().toUtc()).inMilliseconds;
    return {
      'type': 'question',
      'index': index,
      'question': questionPublique(question),
      'tempsMs': duree.inMilliseconds,
      'finLe': fin.toIso8601String(),
      // L'horloge d'un téléphone peut être fausse : il compte à partir d'ici.
      'resteMs': reste < 0 ? 0 : reste,
      'repondu': [
        for (final reponse in await magasin.reponsesDe(salle.id, index))
          reponse.compteId,
      ],
      'jeu': await etatJeu(salle),
    };
  }

  Future<Map<String, Object?>> _cloture(Salle salle) async {
    final questions = await magasin.questionsDe(salle.id);
    final index = salle.questionIndex ?? 0;
    final question = Question.fromJson(
      Map<String, dynamic>.from(questions[index]),
    );
    final resultat = validateur.validate(question, _reponseNeutre(question));
    final joueurs = await magasin.joueursDe(salle.id);
    final reponses = await magasin.reponsesDe(salle.id, index);
    final parCompte = {
      for (final reponse in reponses) reponse.compteId: reponse,
    };
    return {
      'type': 'cloture',
      'index': index,
      'correction': {
        'reponseAttendue': resultat.expectedAnswer,
        'versets': await versets(question.supportVerseIds),
        'references': question.supportVerseIds,
      },
      'resultats': [
        for (final joueur in joueurs)
          {
            'compteId': joueur.compteId,
            'nom': joueur.nom,
            'juste': parCompte[joueur.compteId]?.juste ?? false,
            'score': joueur.score,
          },
      ],
      'jeu': await etatJeu(salle),
    };
  }

  Future<Map<String, Object?>> _bilan(Salle salle) async {
    final joueurs = await magasin.joueursDe(salle.id);
    final bilan = classement([
      for (final joueur in joueurs)
        if (!joueur.parti)
          (compteId: joueur.compteId, nom: joueur.nom, score: joueur.score),
    ]);
    return {
      'type': 'bilan',
      'bilan': {
        'libelle': bilan.libelle,
        'phrase': bilan.phrase,
        'lignes': [
          for (final ligne in bilan.lignes)
            {
              'compteId': ligne.compteId,
              'nom': ligne.nom,
              'score': ligne.score,
              'rang': ligne.rang,
            },
        ],
      },
    };
  }

  UserAnswer _reponseNeutre(Question question) {
    final cle = question.answerKey;
    return switch (cle) {
      ChoiceAnswerKey(:final correctIndex) => UserAnswer.choice(
        choiceIndex: correctIndex,
      ),
      TypingAnswerKey(:final blanks) => UserAnswer.typing(
        blanks: [for (final trou in blanks) trou.acceptedForms.first],
      ),
      OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
        order: correctOrder,
      ),
      TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(value: isTrue),
      MatchingAnswerKey(:final correctRightIndices) => UserAnswer.matching(
        rightIndices: correctRightIndices,
      ),
    };
  }

  Future<void> _avancerSiClos(String code) async {
    await magasin.avecSalleVerrouillee(code, (session, salle) async {
      if (salle.statut == 'enCours' && salle.phase == 'cloture') {
        await _avancer(session, salle);
      }
    });
    await _publier(code);
  }

  Future<Salle?> _relire(Session session, String code) =>
      magasin.salleParCode(code, session: session);
}
