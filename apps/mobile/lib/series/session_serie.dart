import 'package:domain/domain.dart';

import '../data/data_layer.dart';

/// Profil et appareil : avant les comptes (J5), un seul profil local et
/// anonyme (décision D1).
const String profilLocal = 'profil-local';
const String appareilLocal = 'appareil-local';

/// Une série en cours de jeu (LUM-097) : questions, position, résultat de la
/// question courante. Chaque réponse est enregistrée dans le journal **au
/// moment où elle est validée** (PROG-01, PROG-02).
class SessionSerie {
  SessionSerie._({
    required this._donnees,
    required this._validateur,
    required this.serie,
    required this.index,
    required this._nouvelId,
    required this._maintenant,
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
    String Function()? nouvelId,
    DateTime Function()? maintenant,
  }) async {
    final id = nouvelId ?? newEventId;
    final horloge = maintenant ?? () => DateTime.now().toUtc();
    final etat = projectJournal(await donnees.events.byBook(idLivre))
        .book(idLivre);

    // Une série commencée et non terminée reprend à la question suivante.
    final enCours = discoverySeriesInProgress(etat, niveau);
    if (enCours != null) {
      final serie = await donnees.series.load(enCours.seriesId);
      if (serie != null) {
        final session = SessionSerie._(
          donnees: donnees,
          validateur: validateur,
          serie: serie,
          index: resumeIndex(serie, etat) ?? serie.questions.length,
          nouvelId: id,
          maintenant: horloge,
        );
        await session._chargerVersets();
        return session;
      }
    }

    final dejaJouees = etat.series.values
        .where((s) => s.kind == SeriesKind.discovery && s.level == niveau)
        .length;
    final serie = await generateur.buildSeries(
      SeriesRequest(
        seriesId: id(),
        profileId: profilLocal,
        bookId: idLivre,
        level: niveau,
        kind: SeriesKind.discovery,
        index: dejaJouees,
        seenVerseIds: etat.seen.keys.toList(),
      ),
    );
    if (serie == null) return null;
    // La série est gardée entière avant tout (LUM-074), puis son début est
    // inscrit au journal, avec son nombre de questions (LUM-072).
    await donnees.series.save(serie);
    final manifeste = await donnees.corpus.manifest();
    await donnees.events.append(
      seriesStarted(serie, (
        eventId: id(),
        profileId: profilLocal,
        deviceId: appareilLocal,
        occurredAt: horloge(),
        corpusVersion: manifeste.corpusVersion,
        generatorVersion: generateur.version,
      )),
    );
    final session = SessionSerie._(
      donnees: donnees,
      validateur: validateur,
      serie: serie,
      index: 0,
      nouvelId: id,
      maintenant: horloge,
    );
    await session._chargerVersets();
    return session;
  }

  final DataLayer _donnees;
  final AnswerValidator _validateur;
  final String Function() _nouvelId;
  final DateTime Function() _maintenant;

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

  Question get question => serie.questions[index];
  bool get toutesRepondues => index >= serie.questions.length;
  bool get derniere => index == serie.questions.length - 1;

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

  EventStamp _tampon() => (
    eventId: _nouvelId(),
    profileId: profilLocal,
    deviceId: appareilLocal,
    occurredAt: _maintenant(),
    corpusVersion: question.corpusVersion,
    generatorVersion: question.generatorVersion,
  );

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
    if (r.status == AnswerStatus.correct) justes++;
    resultat = r;
    return r;
  }

  /// Passe à la question suivante ; après la dernière, termine la série
  /// (`completed` dans le journal).
  Future<void> suivante() async {
    index++;
    resultat = null;
    if (toutesRepondues) {
      await terminer();
    } else {
      await _chargerVersets();
    }
  }

  /// Inscrit la fin de la série, toutes ses questions ayant une réponse.
  Future<void> terminer() async {
    if (finie) return;
    finie = true;
    await _donnees.events.append(
      seriesCompleted(serie, (
        eventId: _nouvelId(),
        profileId: profilLocal,
        deviceId: appareilLocal,
        occurredAt: _maintenant(),
        corpusVersion: serie.questions.first.corpusVersion,
        generatorVersion: serie.questions.first.generatorVersion,
      )),
    );
  }

  /// Abandon explicite (PROG-10) : la série n'est pas validée.
  Future<void> abandonner() async {
    if (finie) return;
    finie = true;
    await _donnees.events.append(
      seriesAbandoned(serie, (
        eventId: _nouvelId(),
        profileId: profilLocal,
        deviceId: appareilLocal,
        occurredAt: _maintenant(),
        corpusVersion: serie.questions.first.corpusVersion,
        generatorVersion: serie.questions.first.generatorVersion,
      )),
    );
  }
}
