import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';

import '../calcul/executeur.dart';
import '../data/data_layer.dart';

/// Profil et appareil : avant les comptes (J5), un seul profil local et
/// anonyme (décision D1).
const String profilLocal = 'profil-local';
const String appareilLocal = 'appareil-local';

/// Une série en cours de jeu (LUM-097) : questions, position, résultat de la
/// question courante. Chaque réponse est enregistrée dans le journal **au
/// moment où elle est validée** (PROG-01, PROG-02).
///
/// LUM-098 : après chaque réponse, un encouragement court ; à la fin, le
/// [bilan], 2 encouragements au plus, et les paliers franchis
/// (`MilestoneEvent`). Chaque message affiché est inscrit au journal
/// (`EncouragementShownEvent`), pour ne pas le répéter.
class SessionSerie {
  SessionSerie._({
    required this._donnees,
    required this._validateur,
    required this._encouragements,
    required this.serie,
    required this.index,
    required this._nouvelId,
    required this._maintenant,
    required this._executeur,
  });

  /// Ouvre la série de découverte de [niveau] : reprend celle qui est en
  /// cours (PROG-10), ou en génère une nouvelle. Renvoie `null` si le niveau
  /// est épuisé (GEN-04).
  static Future<SessionSerie?> ouvrir({
    required DataLayer donnees,
    required SeriesGenerator generateur,
    required AnswerValidator validateur,
    required String idLivre,
    required int niveau,
    BankEncouragementEngine? encouragements,
    String Function()? nouvelId,
    DateTime Function()? maintenant,
    Executeur executeur = const ExecuteurDirect(),
  }) async {
    final etat = await donnees.events.etatDuLivre(idLivre);
    return _ouvrir(
      donnees: donnees,
      generateur: generateur,
      validateur: validateur,
      encouragements: encouragements,
      nouvelId: nouvelId ?? newEventId,
      maintenant: maintenant ?? () => DateTime.now().toUtc(),
      executeur: executeur,
      etat: etat,
      enCours: discoverySeriesInProgress(etat, niveau),
      demande: (id) => SeriesRequest(
        seriesId: id,
        profileId: profilLocal,
        bookId: idLivre,
        level: niveau,
        kind: SeriesKind.discovery,
        index: etat.series.values
            .where((s) => s.kind == SeriesKind.discovery && s.level == niveau)
            .length,
        seenVerseIds: etat.seen.keys.toList(),
      ),
    );
  }

  /// Ouvre la série de révision de [idLivre] (LUM-099, PROG-09) : reprend
  /// celle qui est en cours, ou en génère une sur les versets arrivés à
  /// échéance. Renvoie `null` s'il y en a moins de 5, ou si le générateur
  /// n'a plus de question nouvelle à poser sur eux (GEN-09).
  static Future<SessionSerie?> ouvrirRevision({
    required DataLayer donnees,
    required SeriesGenerator generateur,
    required AnswerValidator validateur,
    required String idLivre,
    BankEncouragementEngine? encouragements,
    String Function()? nouvelId,
    DateTime Function()? maintenant,
    Executeur executeur = const ExecuteurDirect(),
  }) async {
    final horloge = maintenant ?? () => DateTime.now().toUtc();
    final etat = await donnees.events.etatDuLivre(idLivre);
    final enCours = etat.series.values
        .where((s) => s.kind == SeriesKind.review && s.isInProgress)
        .firstOrNull;
    final dus = dueItems(etat, horloge());
    if (enCours == null && dus.length < reviewMinDueItems) return null;
    return _ouvrir(
      donnees: donnees,
      generateur: generateur,
      validateur: validateur,
      encouragements: encouragements,
      nouvelId: nouvelId ?? newEventId,
      maintenant: horloge,
      executeur: executeur,
      etat: etat,
      enCours: enCours,
      demande: (id) => SeriesRequest(
        seriesId: id,
        profileId: profilLocal,
        bookId: idLivre,
        // Le niveau d'une question de révision est celui de son verset ;
        // celui-ci ne sert que si l'annotation n'en donne pas.
        level: 1,
        kind: SeriesKind.review,
        index: etat.series.values
            .where((s) => s.kind == SeriesKind.review)
            .length,
        dueItems: dus,
        // Aucune question déjà posée n'est reposée telle quelle (GEN-09).
        servedFingerprints: {
          for (final e in etat.events.whereType<AnswerEvent>()) e.fingerprint,
        }.toList(),
      ),
    );
  }

  /// Reprend [enCours] si la série est encore dans le magasin, sinon en
  /// génère une avec [demande] et inscrit son début au journal.
  static Future<SessionSerie?> _ouvrir({
    required DataLayer donnees,
    required SeriesGenerator generateur,
    required AnswerValidator validateur,
    required BankEncouragementEngine? encouragements,
    required String Function() nouvelId,
    required DateTime Function() maintenant,
    required Executeur executeur,
    required BookState etat,
    required SeriesRecord? enCours,
    required SeriesRequest Function(String id) demande,
  }) async {
    await _retirerDerniereFinie(donnees, etat);
    // Une série commencée et non terminée reprend à la question suivante.
    if (enCours != null) {
      final serie = await donnees.series.load(enCours.seriesId);
      if (serie == null) {
        // La série est encore « en cours » dans le journal, mais son texte
        // a disparu. Sans cet abandon, le niveau reste bloqué : on ne peut
        // plus la reprendre, ni en commencer une autre.
        final manifeste = await donnees.corpus.manifest();
        final livre = demande(enCours.seriesId).bookId;
        await donnees.events.append(
          JournalEvent.series(
            eventId: nouvelId(),
            profileId: profilLocal,
            deviceId: appareilLocal,
            occurredAt: maintenant(),
            corpusVersion: manifeste.corpusVersion,
            generatorVersion: generateur.version,
            seriesId: enCours.seriesId,
            seriesEventType: SeriesEventType.abandoned,
            bookId: livre,
            level: enCours.level,
            seriesKind: enCours.kind,
            seriesIndex: enCours.index,
          ),
        );
      } else {
        final session = SessionSerie._(
          donnees: donnees,
          validateur: validateur,
          encouragements: encouragements,
          serie: serie,
          index: resumeIndex(serie, etat) ?? serie.questions.length,
          nouvelId: nouvelId,
          maintenant: maintenant,
          executeur: executeur,
        )..justes = enCours.correctCount;
        await session._chargerLivre();
        // Toutes les réponses étaient données, mais l'application s'est
        // fermée avant le bilan : la série se termine maintenant.
        if (session.toutesRepondues) {
          await session.terminer();
        } else {
          await session._chargerVersets();
        }
        return session;
      }
    }

    final serie = await generateur.buildSeries(demande(nouvelId()));
    if (serie == null) return null;
    // La série est gardée entière avant tout (LUM-074), puis son début est
    // inscrit au journal, avec son nombre de questions (LUM-072).
    await donnees.series.save(serie);
    final manifeste = await donnees.corpus.manifest();
    await donnees.events.append(
      seriesStarted(serie, (
        eventId: nouvelId(),
        profileId: profilLocal,
        deviceId: appareilLocal,
        occurredAt: maintenant(),
        corpusVersion: manifeste.corpusVersion,
        generatorVersion: generateur.version,
      )),
    );
    final session = SessionSerie._(
      donnees: donnees,
      validateur: validateur,
      encouragements: encouragements,
      serie: serie,
      index: 0,
      nouvelId: nouvelId,
      maintenant: maintenant,
      executeur: executeur,
    );
    await session._chargerLivre();
    await session._chargerVersets();
    return session;
  }

  /// Retire du magasin la dernière série finie du livre, si elle y est
  /// encore : l'application a pu s'arrêter entre l'inscription de sa fin au
  /// journal et sa suppression (PERF-02). Les précédentes ont été retirées
  /// de la même façon, il suffit donc de regarder la dernière.
  static Future<void> _retirerDerniereFinie(
    DataLayer donnees,
    BookState etat,
  ) async {
    final fin = etat.events.reversed
        .whereType<SeriesEvent>()
        .where((e) => e.seriesEventType != SeriesEventType.started)
        .firstOrNull;
    if (fin != null) await donnees.series.delete(fin.seriesId);
  }

  final DataLayer _donnees;
  final AnswerValidator _validateur;
  final BankEncouragementEngine? _encouragements;
  final String Function() _nouvelId;
  final DateTime Function() _maintenant;
  final Executeur _executeur;

  final Series serie;

  /// Indice de la question courante ; égal au nombre de questions quand
  /// toutes ont une réponse.
  int index;

  /// Le résultat de la question courante, une fois validée.
  ValidationResult? resultat;

  /// Les versets de la question courante (passage, contexte, supports).
  Map<String, Verse> versets = const {};

  /// Nombre de réponses justes depuis le début de la session.
  int justes = 0;

  /// Vrai quand la série est terminée ou abandonnée.
  bool finie = false;

  /// L'encouragement de la question courante, une fois validée ; `null`
  /// si la banque n'a pas de message pour ce cas.
  Encouragement? encouragement;

  /// Le bilan, une fois la série terminée (pas après un abandon).
  SeriesReport? bilan;

  /// Les encouragements du bilan : 2 au plus (section 4.6 a).
  List<Encouragement> encouragementsBilan = const [];

  Book? _livre;
  String? _categorie;

  Question get question => serie.questions[index];
  bool get toutesRepondues => index >= serie.questions.length;
  bool get derniere => index == serie.questions.length - 1;

  Future<void> _chargerLivre() async {
    _livre = await _donnees.corpus.book(serie.bookId);
    final livre = _livre;
    if (livre == null) return;
    _categorie = (await _donnees.corpus.categories())
        .where((c) => c.id == livre.categoryId)
        .firstOrNull
        ?.name;
  }

  Future<void> _chargerVersets() async {
    if (toutesRepondues) return;
    final q = question;
    final ids = {
      ...q.supportVerseIds,
      ...q.contextVerseIds,
      ?q.passageVerseId,
    }.toList();
    versets = {for (final v in await _donnees.corpus.verses(ids)) v.id: v};
  }

  /// Le tampon d'un nouvel événement ; les versions sont celles des
  /// questions de la série.
  EventStamp _tampon() {
    final q = serie.questions[index.clamp(0, serie.questions.length - 1)];
    return (
      eventId: _nouvelId(),
      profileId: profilLocal,
      deviceId: appareilLocal,
      occurredAt: _maintenant(),
      corpusVersion: q.corpusVersion,
      generatorVersion: q.generatorVersion,
    );
  }

  /// Corrige [reponse] et l'enregistre aussitôt dans le journal.
  Future<ValidationResult> valider(UserAnswer reponse) async {
    if (resultat != null) return resultat!;
    final q = question;
    final r = _validateur.validate(q, reponse);
    final t = _tampon();
    await _donnees.events.append(
      JournalEvent.answer(
        eventId: t.eventId,
        profileId: t.profileId,
        deviceId: t.deviceId,
        occurredAt: t.occurredAt,
        corpusVersion: t.corpusVersion,
        generatorVersion: t.generatorVersion,
        seriesId: serie.id,
        seriesKind: serie.kind,
        bookId: serie.bookId,
        level: serie.level,
        fingerprint: q.fingerprint,
        patternId: q.patternId,
        supportVerseIds: q.supportVerseIds,
        status: r.status,
      ),
    );
    final juste = r.status == AnswerStatus.correct;
    if (juste) justes++;
    encouragement = (await _encourager([
      EncouragementContext(
        trigger: juste
            ? EncouragementTrigger.questionCorrect
            : EncouragementTrigger.questionIncorrect,
        eventId: t.eventId,
        book: _livre,
        categoryName: _categorie,
        score: justes,
        total: serie.questions.length,
        level: serie.level,
        seriesIndex: serie.index,
      ),
    ])).firstOrNull;
    resultat = r;
    return r;
  }

  /// Choisit les messages de [contextes] (2 au plus, par priorité) et
  /// inscrit chacun au journal. Un cas sans message dans la banque relue
  /// est simplement passé : jamais de message non relu.
  Future<List<Encouragement>> _encourager(
    List<EncouragementContext> contextes,
  ) async {
    final moteur = _encouragements;
    if (moteur == null) return const [];
    // Lus en mémoire : le journal n'est pas relu à chaque réponse (PERF-01).
    final historique = [...await _donnees.events.encouragementsMontres()];
    final possibles = [
      for (final c in contextes)
        if (moteur.hasMessagesFor(c.trigger) &&
            _choisissable(moteur, c, historique))
          c,
    ];
    final choisis = moteur.selectForEvents(possibles, historique);
    for (final m in choisis) {
      final t = _tampon();
      await _donnees.events.append(
        shownEvent(
          m,
          eventId: t.eventId,
          profileId: t.profileId,
          deviceId: t.deviceId,
          occurredAt: t.occurredAt,
          corpusVersion: t.corpusVersion,
          generatorVersion: t.generatorVersion,
        ),
      );
    }
    return choisis;
  }

  /// Faux si aucun message ne convient à [c], même en repli (banque sans
  /// message générique pour ce déclencheur).
  static bool _choisissable(
    BankEncouragementEngine moteur,
    EncouragementContext c,
    List<EncouragementShownEvent> historique,
  ) {
    try {
      moteur.select(c, historique);
      return true;
    } on StateError {
      return false;
    }
  }

  /// Passe à la question suivante ; après la dernière, termine la série
  /// (`completed` dans le journal).
  Future<void> suivante() async {
    index++;
    resultat = null;
    encouragement = null;
    if (toutesRepondues) {
      await terminer();
    } else {
      await _chargerVersets();
    }
  }

  /// Inscrit la fin de la série, toutes ses questions ayant une réponse,
  /// puis prépare le [bilan] : ses encouragements et ses paliers sont
  /// inscrits au journal (un palier n'est célébré qu'une fois, PROG-04).
  Future<void> terminer() async {
    if (finie) return;
    finie = true;
    final fin = _tampon();
    await _donnees.events.append(seriesCompleted(serie, fin));
    // Le journal suffit maintenant : la série n'a plus à être gardée
    // entière (PERF-02).
    await _donnees.series.delete(serie.id);
    // Le bilan rejoue le journal du livre, avec et sans cette série : hors
    // du fil d'interface (LUM-093). Les événements viennent de la mémoire.
    final rapport = await _executeur.executer(_bilan, (
      serie: serie,
      faits: await loadBookFacts(_donnees.corpus, serie.bookId),
      journal: (await _donnees.events.etatDuLivre(serie.bookId)).events,
    ));
    encouragementsBilan = await _encourager(
      seriesEncouragementContexts(
        rapport,
        eventId: fin.eventId,
        book: _livre,
        categoryName: _categorie,
      ),
    );
    // Un par un : un ajout en nombre ferait relire tout le journal.
    for (final palier in milestoneEvents(
      rapport,
      _tampon(),
      newEventId: _nouvelId,
    )) {
      await _donnees.events.append(palier);
    }
    bilan = rapport;
  }

  /// Abandon explicite (PROG-10) : la série n'est pas validée.
  Future<void> abandonner() async {
    if (finie) return;
    finie = true;
    await _donnees.events.append(seriesAbandoned(serie, _tampon()));
    await _donnees.series.delete(serie.id);
  }
}

SeriesReport _bilan(
  ({Series serie, BookFacts faits, List<JournalEvent> journal}) a,
) => seriesReport(series: a.serie, facts: a.faits, journal: a.journal);
