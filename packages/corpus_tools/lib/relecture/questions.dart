/// Échantillon de questions pour la relecture théologique (LUM-110).
///
/// `questions-sample` écrit un CSV par livre dans
/// `docs/relectures/questions/`. Un livre de palier B reçoit 30 questions
/// par patron ; un livre de palier A en reçoit 10. `questions-report`
/// calcule les taux à partir des CSV relus.
library;

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';

/// Questions demandées pour chaque patron d'un livre de palier B.
const int questionsPalierBParPatron = 30;

/// Questions demandées pour un livre de palier A.
const int questionsPalierA = 10;

const String separateurQuestions = ';';

const List<String> enteteQuestions = [
  'livre',
  'patron',
  'niveau',
  'fingerprint',
  'verset',
  'énoncé',
  'passage',
  'choix',
  'bonne_réponse',
  'classement',
  'commentaire',
];

/// Classements admis dans la colonne `classement`.
const Set<String> classementsQuestions = {'ok', 'mineure', 'bloquante'};

/// Une ligne du CSV de relecture.
typedef LigneQuestion = ({
  String livre,
  String patron,
  String niveau,
  String fingerprint,
  String verset,
  String enonce,
  String passage,
  String choix,
  String bonneReponse,
  String classement,
  String commentaire,
});

/// Résultat du tirage d'un livre.
class EchantillonQuestions {
  const EchantillonQuestions({
    required this.livre,
    required this.palierB,
    required this.questions,
    required this.manquants,
  });

  final String livre;
  final bool palierB;
  final List<Question> questions;

  /// Patron → nombre encore manquant. Pour le palier A, la clé est `total`.
  final Map<String, int> manquants;

  bool get complet => manquants.isEmpty;
}

/// Tire l'échantillon de [bookId] avec le vrai générateur, puis complète
/// un patron encore court par le même générateur de patron.
Future<EchantillonQuestions> tirerQuestions(
  CorpusRepository corpus,
  String bookId, {
  int graine = 1,
}) async {
  final book = await corpus.book(bookId);
  if (book == null) {
    throw ArgumentError.value(bookId, 'bookId', 'livre absent du corpus');
  }
  final ctx = await _Contexte.charger(corpus, book);
  final retenues = <Question>[];
  final vus = <String>{};

  void ajouter(Question? question) {
    if (question == null) return;
    if (questionProblems(question, verses: ctx.verseById).isNotEmpty) return;
    if (vus.add(question.fingerprint)) retenues.add(question);
  }

  final generateur = DiscoverySeriesGenerator(corpus);
  final profil = 'relecture-lum-110-$graine';
  if (!book.hasTierB) {
    await _tirerSeries(
      generateur: generateur,
      book: book,
      profil: profil,
      ajouter: ajouter,
      assez: () => retenues.length >= questionsPalierA,
    );
    if (retenues.length < questionsPalierA) {
      await _completerPalierA(ctx, graine, ajouter, retenues);
    }
    final questions = retenues.take(questionsPalierA).toList();
    return EchantillonQuestions(
      livre: bookId,
      palierB: false,
      questions: questions,
      manquants: {
        if (questions.length < questionsPalierA)
          'total': questionsPalierA - questions.length,
      },
    );
  }

  await _tirerSeries(
    generateur: generateur,
    book: book,
    profil: profil,
    ajouter: ajouter,
    assez: () => _quotasAtteints(retenues),
  );
  for (final patron in _patronsClassiques) {
    if (_compte(retenues, patron) >= questionsPalierBParPatron) continue;
    await _completerPatron(ctx, patron, graine, ajouter, retenues);
  }

  final questions = <Question>[
    for (final patron in _patronsClassiques)
      ...retenues
          .where((q) => q.patternId == patron)
          .take(questionsPalierBParPatron),
  ];
  return EchantillonQuestions(
    livre: bookId,
    palierB: true,
    questions: questions,
    manquants: {
      for (final patron in _patronsClassiques)
        if (_compte(questions, patron) < questionsPalierBParPatron)
          patron.name: questionsPalierBParPatron - _compte(questions, patron),
    },
  );
}

/// Patrons du générateur v10 (hors banque préparée).
final _patronsClassiques = PatternId.values
    .where((p) => !p.isPreparedBank)
    .toList(growable: false);

bool _quotasAtteints(List<Question> questions) => _patronsClassiques.every(
  (patron) => _compte(questions, patron) >= questionsPalierBParPatron,
);

int _compte(List<Question> questions, PatternId patron) =>
    questions.where((q) => q.patternId == patron).length;

Future<void> _tirerSeries({
  required DiscoverySeriesGenerator generateur,
  required Book book,
  required String profil,
  required void Function(Question question) ajouter,
  required bool Function() assez,
}) async {
  for (var index = 0; index < 24 && !assez(); index++) {
    for (var level = 1; level <= book.levelCount && !assez(); level++) {
      final serie = await generateur.buildSeries(
        SeriesRequest(
          seriesId: 'lum-110-${book.id}-$level-$index',
          profileId: profil,
          bookId: book.id,
          level: level,
          kind: SeriesKind.discovery,
          index: index,
        ),
      );
      if (serie == null) continue;
      for (final question in serie.questions) {
        ajouter(question);
      }
    }
  }
}

Future<void> _completerPalierA(
  _Contexte ctx,
  int graine,
  void Function(Question? question) ajouter,
  List<Question> retenues,
) async {
  for (final patron in [
    PatternId.fillBlankChoice,
    PatternId.fillBlankTyped,
    PatternId.chapter,
    PatternId.verseEnding,
    PatternId.nextVerse,
  ]) {
    if (retenues.length >= questionsPalierA) return;
    await _completerPatron(
      ctx,
      patron,
      graine,
      ajouter,
      retenues,
      plafond: questionsPalierA,
      compterTotal: true,
    );
  }
}

Future<void> _completerPatron(
  _Contexte ctx,
  PatternId patron,
  int graine,
  void Function(Question? question) ajouter,
  List<Question> retenues, {
  int plafond = questionsPalierBParPatron,
  bool compterTotal = false,
}) async {
  bool assez() => compterTotal
      ? retenues.length >= plafond
      : _compte(retenues, patron) >= plafond;

  for (final allocation in ctx.allocations) {
    if (assez()) return;
    final poids = patternWeightsForRow(allocation.gridRow)[patron] ?? 0;
    if (poids <= 0 && allocation.gridRow != 10) continue;
    final annotations = {
      for (final a in await ctx.corpus.levelAnnotations(
        ctx.book.id,
        allocation.level,
      ))
        a.verseId: a,
    };
    if (patron == PatternId.order) {
      for (var seed = 1; seed <= 400 && !assez(); seed++) {
        ajouter(
          generateOrder(
            bookEvents: ctx.events,
            hasTierB: ctx.book.hasTierB,
            gridRow: allocation.gridRow,
            seed: graine * 1000 + seed,
            corpusVersion: ctx.corpusVersion,
            allowedKeyVerseIds: annotations.keys.toSet(),
          ),
        );
      }
      continue;
    }
    final ids = annotations.keys.toList()..sort();
    final debut = ids.isEmpty ? 0 : graine % ids.length;
    for (var i = 0; i < ids.length && !assez(); i++) {
      final id = ids[(debut + i) % ids.length];
      final verse = ctx.verseById[id];
      final annotation = annotations[id];
      if (verse == null || annotation == null) continue;
      ajouter(
        _generer(
          patron: patron,
          verse: verse,
          annotation: annotation,
          gridRow: allocation.gridRow,
          seed: graine * 1000 + i + allocation.level,
          contextVerseIds: _contexte(
            verse: verse,
            ctx: ctx,
            gridRow: allocation.gridRow,
            sensitive: annotation.sensitiveOutOfContext,
          ),
          ctx: ctx,
        ),
      );
    }
  }

  // ORDRE : le budget d'un niveau ne suffit pas toujours à 30 questions
  // distinctes. On tire alors sur les événements de tout le livre.
  if (patron == PatternId.order && !assez()) {
    for (final row in [4, 8, 10]) {
      for (var seed = 1; seed <= 800 && !assez(); seed++) {
        ajouter(
          generateOrder(
            bookEvents: ctx.events,
            hasTierB: ctx.book.hasTierB,
            gridRow: row,
            seed: graine * 10000 + row * 1000 + seed,
            corpusVersion: ctx.corpusVersion,
          ),
        );
      }
    }
  }
}

Question? _generer({
  required PatternId patron,
  required Verse verse,
  required VerseAnnotation annotation,
  required int gridRow,
  required int seed,
  required List<String> contextVerseIds,
  required _Contexte ctx,
}) {
  switch (patron) {
    case PatternId.fillBlankChoice:
      return generateFillBlankChoice(
        verse: verse,
        annotation: annotation,
        book: ctx.book,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: ctx.corpusVersion,
        bookCandidates: ctx.bookCandidates,
        contextVerseIds: contextVerseIds,
        pericopes: ctx.pericopes,
      );
    case PatternId.fillBlankTyped:
      return generateFillBlankTyped(
        verse: verse,
        annotation: annotation,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: ctx.corpusVersion,
        contextVerseIds: contextVerseIds,
        properNames: ctx.properNames,
      );
    case PatternId.chapter:
      if (ctx.versets.isRepeated(verse)) return null;
      return generateChapter(
        verse: verse,
        book: ctx.book,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: ctx.corpusVersion,
        contextVerseIds: contextVerseIds,
      );
    case PatternId.episode:
      if (annotation.excludedFromEpisode) return null;
      if (ctx.versets.isRepeated(verse)) return null;
      return generateEpisode(
        verse: verse,
        bookPericopes: ctx.pericopes,
        closeVerseIds: ctx.versets.closeTo(verse),
        gridRow: gridRow,
        seed: seed,
        corpusVersion: ctx.corpusVersion,
        contextVerseIds: contextVerseIds,
      );
    case PatternId.who:
      return _qui(verse, gridRow, seed, contextVerseIds, ctx);
    case PatternId.trueFalse:
      if (annotation.sensitiveOutOfContext) return null;
      return _vraiFaux(verse, gridRow, seed, contextVerseIds, ctx);
    case PatternId.verseEnding:
      return generateVerseEnding(
        verse: verse,
        book: ctx.versets,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: ctx.corpusVersion,
        contextVerseIds: contextVerseIds,
        contextTexts: _textes(contextVerseIds, ctx),
      );
    case PatternId.nextVerse:
      // Seulement les versets d'avant : ceux d'après donneraient la réponse.
      final rang = ctx.versets.ordinalOf(verse.id) ?? 0;
      final avant = [
        for (final id in contextVerseIds)
          if ((ctx.versets.ordinalOf(id) ?? 0) < rang) id,
      ];
      if (annotation.sensitiveOutOfContext &&
          avant.length < sensitiveMinContext) {
        return null;
      }
      return generateNextVerse(
        verse: verse,
        book: ctx.versets,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: ctx.corpusVersion,
        contextVerseIds: avant,
      );
    case PatternId.order:
      return null;
    case PatternId.intruder:
    case PatternId.bankMcq:
    case PatternId.bankTrueFalse:
    case PatternId.bankMatch:
    case PatternId.bankOrder:
    case PatternId.bankFillFact:
      // Intrus : généré ailleurs ; patrons banque : hors relecture corpus_tools.
      return null;
  }
}

List<String> _textes(List<String> ids, _Contexte ctx) => [
  for (final id in ids) ?ctx.verseById[id]?.text,
];

Question? _qui(
  Verse verse,
  int gridRow,
  int seed,
  List<String> contextVerseIds,
  _Contexte ctx,
) {
  for (final speech in ctx.speakers) {
    if (speech.verseId != verse.id) continue;
    final entity = ctx.entities[speech.entityId];
    if (entity == null) continue;
    final q = generateWho(
      verse: verse,
      kind: WhoKind.speaker,
      correct: entity,
      bookOccurrences: ctx.whoOccs,
      gridRow: gridRow,
      seed: seed,
      corpusVersion: ctx.corpusVersion,
      contextVerseIds: contextVerseIds,
      contextTexts: _textes(contextVerseIds, ctx),
      pericopes: ctx.pericopes,
      start: speech.start,
      end: speech.end,
    );
    if (q != null) return q;
  }
  for (final mention in ctx.mentions) {
    if (mention.verseId != verse.id) continue;
    final entity = ctx.entities[mention.entityId];
    if (entity == null) continue;
    final q = generateWho(
      verse: verse,
      kind: WhoKind.mention,
      correct: entity,
      bookOccurrences: ctx.whoOccs,
      gridRow: gridRow,
      seed: seed,
      corpusVersion: ctx.corpusVersion,
      contextVerseIds: contextVerseIds,
      pericopes: ctx.pericopes,
      start: mention.start,
      end: mention.end,
    );
    if (q != null) return q;
  }
  return null;
}

Question? _vraiFaux(
  Verse verse,
  int gridRow,
  int seed,
  List<String> contextVerseIds,
  _Contexte ctx,
) {
  for (final speech in ctx.speakers) {
    if (speech.verseId != verse.id) continue;
    final entity = ctx.entities[speech.entityId];
    if (entity == null) continue;
    final q = generateTrueFalse(
      verse: verse,
      sensitiveOutOfContext: false,
      subject: TrueFalseSubject.speaker,
      correct: entity,
      bookOccurrences: ctx.whoOccs,
      gridRow: gridRow,
      seed: seed,
      corpusVersion: ctx.corpusVersion,
      contextVerseIds: contextVerseIds,
      pericopes: ctx.pericopes,
      sameRoleEntityIds: {
        for (final s in ctx.speakers)
          if (s.entityId != speech.entityId) s.entityId,
      },
      start: speech.start,
      end: speech.end,
    );
    if (q != null) return q;
  }
  for (final mention in ctx.mentions) {
    if (mention.verseId != verse.id) continue;
    final entity = ctx.entities[mention.entityId];
    if (entity == null) continue;
    final q = generateTrueFalse(
      verse: verse,
      sensitiveOutOfContext: false,
      subject: TrueFalseSubject.mention,
      correct: entity,
      bookOccurrences: ctx.whoOccs,
      gridRow: gridRow,
      seed: seed,
      corpusVersion: ctx.corpusVersion,
      contextVerseIds: contextVerseIds,
      pericopes: ctx.pericopes,
      sameRoleEntityIds: {
        for (final m in ctx.mentions)
          if (m.entityId != mention.entityId) m.entityId,
      },
      start: mention.start,
      end: mention.end,
    );
    if (q != null) return q;
  }
  return null;
}

List<String> _contexte({
  required Verse verse,
  required _Contexte ctx,
  required int gridRow,
  required bool sensitive,
}) {
  final settings = gridRowSettings(gridRow);
  var radius = settings.contextRadius;
  if (sensitive && radius < sensitiveMinContext) {
    radius = sensitiveMinContext;
  }
  if (radius <= 0) return const [];
  final i = ctx.ordinalOf[verse.id];
  if (i == null) return const [];
  final out = <String>[];
  for (var d = 1; d <= radius; d++) {
    if (i - d >= 0) out.add(ctx.allVerses[i - d].id);
    if (i + d < ctx.allVerses.length) out.add(ctx.allVerses[i + d].id);
  }
  out.sort((a, b) => ctx.ordinalOf[a]!.compareTo(ctx.ordinalOf[b]!));
  return out;
}

/// Ligne CSV d'une question, classement et commentaire vides.
LigneQuestion ligneQuestion(String livre, Question question) {
  final passage = [
    for (final segment in question.passage)
      switch (segment) {
        TextSegment(:final text) => text,
        BlankSegment() => '____',
      },
  ].join();
  final (choix, bonne) = switch (question.answerKey) {
    ChoiceAnswerKey(:final choices, :final correctIndex) => (
      [for (final c in choices) c.label].join(' | '),
      choices[correctIndex].label,
    ),
    TypingAnswerKey(:final blanks) => (
      '',
      [for (final b in blanks) b.acceptedForms.first].join(' | '),
    ),
    OrderingAnswerKey(:final items, :final correctOrder) => (
      items.join(' | '),
      [for (final i in correctOrder) items[i]].join(' | '),
    ),
    TrueFalseAnswerKey(:final isTrue) => (
      'Vrai | Faux',
      isTrue ? 'Vrai' : 'Faux',
    ),
    MatchingAnswerKey(
      :final left,
      :final right,
      :final correctRightIndices,
    ) => (
      [
        for (var i = 0; i < left.length; i++) '${left[i]} / ${right[i]}',
      ].join(' | '),
      [
        for (var i = 0; i < left.length; i++)
          '${left[i]} ↔ ${right[correctRightIndices[i]]}',
      ].join(' | '),
    ),
  };
  return (
    livre: livre,
    patron: question.patternId.name,
    niveau: '${question.gridRow}',
    fingerprint: question.fingerprint,
    verset: question.passageVerseId ?? question.supportVerseIds.join(' '),
    enonce: question.prompt,
    passage: passage,
    choix: choix,
    bonneReponse: bonne,
    classement: '',
    commentaire: '',
  );
}

String questionsEnCsv(List<LigneQuestion> lignes) {
  final b = StringBuffer('\uFEFF')
    ..writeln(enteteQuestions.map(_champ).join(separateurQuestions));
  for (final l in lignes) {
    b.writeln(
      [
        l.livre,
        l.patron,
        l.niveau,
        l.fingerprint,
        l.verset,
        l.enonce,
        l.passage,
        l.choix,
        l.bonneReponse,
        l.classement,
        l.commentaire,
      ].map(_champ).join(separateurQuestions),
    );
  }
  return b.toString();
}

String _champ(String texte) => texte.contains(RegExp('[";\n\r]'))
    ? '"${texte.replaceAll('"', '""')}"'
    : texte;

/// Lit un CSV de relecture. Lève [FormatException] si l'en-tête est faux.
List<LigneQuestion> lireQuestionsCsv(String contenu) {
  final texte = contenu.startsWith('\uFEFF') ? contenu.substring(1) : contenu;
  final lignes = _lignesCsv(texte);
  if (lignes.isEmpty) {
    throw const FormatException('CSV vide');
  }
  if (lignes.first.join(separateurQuestions) !=
      enteteQuestions.join(separateurQuestions)) {
    throw FormatException('en-tête inattendu : ${lignes.first.join(';')}');
  }
  return [
    for (final champs in lignes.skip(1))
      if (champs.any((c) => c.isNotEmpty))
        (
          livre: champs[0],
          patron: champs[1],
          niveau: champs[2],
          fingerprint: champs[3],
          verset: champs[4],
          enonce: champs[5],
          passage: champs[6],
          choix: champs[7],
          bonneReponse: champs[8],
          classement: champs.length > 9 ? champs[9] : '',
          commentaire: champs.length > 10 ? champs[10] : '',
        ),
  ];
}

List<List<String>> _lignesCsv(String texte) {
  final lignes = <List<String>>[];
  var champs = <String>[];
  final courant = StringBuffer();
  var guillemets = false;
  for (var i = 0; i < texte.length; i++) {
    final c = texte[i];
    if (guillemets) {
      if (c == '"') {
        if (i + 1 < texte.length && texte[i + 1] == '"') {
          courant.write('"');
          i++;
        } else {
          guillemets = false;
        }
      } else {
        courant.write(c);
      }
    } else if (c == '"') {
      guillemets = true;
    } else if (c == ';') {
      champs.add(courant.toString());
      courant.clear();
    } else if (c == '\n') {
      champs.add(courant.toString());
      courant.clear();
      lignes.add(champs);
      champs = <String>[];
    } else if (c != '\r') {
      courant.write(c);
    }
  }
  if (courant.isNotEmpty || champs.isNotEmpty) {
    champs.add(courant.toString());
    lignes.add(champs);
  }
  return lignes;
}

/// Taux de relecture, par livre et par patron.
class RapportQuestions {
  const RapportQuestions(this.lignes);

  final List<LigneRapportQuestions> lignes;

  String texte() {
    final b = StringBuffer()
      ..writeln(
        'livre;patron;questions;relues;ok;mineure;bloquante;taux_bloquant',
      );
    for (final l in lignes) {
      b.writeln(
        [
          l.livre,
          l.patron,
          '${l.questions}',
          '${l.relues}',
          '${l.ok}',
          '${l.mineure}',
          '${l.bloquante}',
          l.relues == 0 ? '' : (l.bloquante / l.relues).toStringAsFixed(3),
        ].join(';'),
      );
    }
    return b.toString();
  }
}

class LigneRapportQuestions {
  const LigneRapportQuestions({
    required this.livre,
    required this.patron,
    required this.questions,
    required this.relues,
    required this.ok,
    required this.mineure,
    required this.bloquante,
  });

  final String livre;
  final String patron;
  final int questions;
  final int relues;
  final int ok;
  final int mineure;
  final int bloquante;
}

RapportQuestions rapportQuestions(List<LigneQuestion> lignes) {
  final groupes = <String, List<LigneQuestion>>{};
  for (final ligne in lignes) {
    final cle = '${ligne.livre}\t${ligne.patron}';
    (groupes[cle] ??= []).add(ligne);
  }
  final cles = groupes.keys.toList()..sort();
  return RapportQuestions([
    for (final cle in cles)
      _ligneRapport(
        groupes[cle]!.first.livre,
        groupes[cle]!.first.patron,
        groupes[cle]!,
      ),
  ]);
}

LigneRapportQuestions _ligneRapport(
  String livre,
  String patron,
  List<LigneQuestion> lignes,
) {
  var ok = 0;
  var mineure = 0;
  var bloquante = 0;
  var relues = 0;
  for (final ligne in lignes) {
    final classement = ligne.classement.trim();
    if (classement.isEmpty) continue;
    if (!classementsQuestions.contains(classement)) {
      throw FormatException(
        '${ligne.fingerprint} : classement inconnu « $classement »',
      );
    }
    relues++;
    switch (classement) {
      case 'ok':
        ok++;
      case 'mineure':
        mineure++;
      case 'bloquante':
        bloquante++;
    }
  }
  return LigneRapportQuestions(
    livre: livre,
    patron: patron,
    questions: lignes.length,
    relues: relues,
    ok: ok,
    mineure: mineure,
    bloquante: bloquante,
  );
}

class _Contexte {
  _Contexte({
    required this.corpus,
    required this.book,
    required this.corpusVersion,
    required this.allocations,
    required this.allVerses,
    required this.verseById,
    required this.ordinalOf,
    required this.bookCandidates,
    required this.versets,
    required this.pericopes,
    required this.entities,
    required this.speakers,
    required this.mentions,
    required this.events,
    required this.properNames,
    required this.whoOccs,
  });

  final CorpusRepository corpus;
  final Book book;
  final String corpusVersion;
  final List<LevelAllocation> allocations;
  final List<Verse> allVerses;
  final Map<String, Verse> verseById;
  final Map<String, int> ordinalOf;
  final List<DistractorCandidate> bookCandidates;
  final BookVerseChoices versets;
  final List<Pericope> pericopes;
  final Map<String, Entity> entities;
  final List<SpeakerAnnotation> speakers;
  final List<Mention> mentions;
  final List<StoryEvent> events;
  final List<ProperName> properNames;
  final List<WhoEntityOccurrence> whoOccs;

  static Future<_Contexte> charger(CorpusRepository corpus, Book book) async {
    final allVerses = <Verse>[];
    for (final chapitre in await corpus.chapters(book.id)) {
      allVerses.addAll(await corpus.chapterVerses(book.id, chapitre.number));
    }
    final verseById = {for (final v in allVerses) v.id: v};
    final ordinalOf = {
      for (var i = 0; i < allVerses.length; i++) allVerses[i].id: i,
    };
    final entities = {for (final e in await corpus.entities(book.id)) e.id: e};
    final speakers = await corpus.speakers(book.id);
    final mentions = await corpus.mentions(book.id);
    final annotations = await loadAnnotations(corpus, allVerses);
    return _Contexte(
      corpus: corpus,
      book: book,
      corpusVersion: (await corpus.manifest()).corpusVersion,
      allocations: await corpus.levelAllocations(book.id),
      allVerses: allVerses,
      verseById: verseById,
      ordinalOf: ordinalOf,
      bookCandidates: await buildDistractorPool(
        corpus,
        book.id,
        annotations: annotations,
      ),
      versets: BookVerseChoices.of(allVerses, annotations),
      pericopes: await corpus.pericopes(book.id),
      entities: entities,
      speakers: speakers,
      mentions: singleReferentMentions(mentions),
      events: await corpus.storyEvents(book.id),
      properNames: await corpus.properNames(),
      whoOccs: [
        for (final s in speakers)
          if (entities[s.entityId] != null && ordinalOf.containsKey(s.verseId))
            WhoEntityOccurrence(
              entity: entities[s.entityId]!,
              verseId: s.verseId,
              chapter: verseById[s.verseId]!.chapter,
              ordinal: ordinalOf[s.verseId]!,
            ),
        for (final m in mentions)
          if (entities[m.entityId] != null && ordinalOf.containsKey(m.verseId))
            WhoEntityOccurrence(
              entity: entities[m.entityId]!,
              verseId: m.verseId,
              chapter: verseById[m.verseId]!.chapter,
              ordinal: ordinalOf[m.verseId]!,
            ),
      ],
    );
  }
}
