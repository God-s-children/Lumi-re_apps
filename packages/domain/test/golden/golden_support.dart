/// Génération des questions de référence (LUM-052 / GEN-11).
library;

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';

import '../series/discovery_fixture.dart';

/// Métadonnées d'un fichier golden.
class GoldenFile {
  GoldenFile({
    required this.generatorVersion,
    required this.patternId,
    required this.bookId,
    required this.entries,
  });

  factory GoldenFile.fromJson(Map<String, dynamic> json) => GoldenFile(
    generatorVersion: json['generatorVersion'] as String,
    patternId: PatternId.values.byName(json['patternId'] as String),
    bookId: json['bookId'] as String,
    entries: [
      for (final e in json['entries'] as List<dynamic>)
        GoldenEntry.fromJson(e as Map<String, dynamic>),
    ],
  );

  final String generatorVersion;
  final PatternId patternId;
  final String bookId;
  final List<GoldenEntry> entries;

  Map<String, dynamic> toJson() => {
    'generatorVersion': generatorVersion,
    'patternId': patternId.name,
    'bookId': bookId,
    'entries': [for (final e in entries) e.toJson()],
  };
}

class GoldenEntry {
  GoldenEntry({
    required this.seed,
    required this.gridRow,
    required this.verseId,
    required this.question,
  });

  factory GoldenEntry.fromJson(Map<String, dynamic> json) => GoldenEntry(
    seed: json['seed'] as int,
    gridRow: json['gridRow'] as int,
    verseId: json['verseId'] as String,
    question: Question.fromJson(json['question'] as Map<String, dynamic>),
  );

  final int seed;
  final int gridRow;
  final String verseId;
  final Question question;

  Map<String, dynamic> toJson() => {
    'seed': seed,
    'gridRow': gridRow,
    'verseId': verseId,
    'question': question.toJson(),
  };
}

/// Nom de fichier pour un patron.
String goldenFileName(PatternId pattern) => '${pattern.name}.json';

/// Corpus figé pour les goldens (palier A + B, assez de distracteurs).
InMemoryCorpus goldenCorpus() => discoveryCorpus(
  gridRow: 1,
  verseCount: 40,
  hasTierB: true,
  chapterCount: 6,
);

/// Produit [generatorGoldenCount] questions pour [pattern].
Future<GoldenFile> buildGolden(PatternId pattern) async {
  final corpus = goldenCorpus();
  final book = (await corpus.book('Demo'))!;
  final pool = await buildDistractorPool(corpus, 'Demo');
  final version = (await corpus.manifest()).corpusVersion;
  final pericopes = await corpus.pericopes('Demo');
  final speakers = await corpus.speakers('Demo');
  final mentions = await corpus.mentions('Demo');
  final entities = {for (final e in await corpus.entities('Demo')) e.id: e};
  final events = await corpus.storyEvents('Demo');
  final verses = <Verse>[];
  for (final ch in await corpus.chapters('Demo')) {
    verses.addAll(await corpus.chapterVerses('Demo', ch.number));
  }
  final ordinalOf = {for (var i = 0; i < verses.length; i++) verses[i].id: i};
  final annotations = <String, VerseAnnotation>{};
  for (final v in verses) {
    final a = await corpus.annotation(v.id);
    if (a != null) annotations[v.id] = a;
  }
  final whoOccs = <WhoEntityOccurrence>[
    for (final s in speakers)
      if (entities[s.entityId] != null && ordinalOf.containsKey(s.verseId))
        WhoEntityOccurrence(
          entity: entities[s.entityId]!,
          verseId: s.verseId,
          chapter: verses.firstWhere((v) => v.id == s.verseId).chapter,
          ordinal: ordinalOf[s.verseId]!,
        ),
    for (final m in mentions)
      if (entities[m.entityId] != null && ordinalOf.containsKey(m.verseId))
        WhoEntityOccurrence(
          entity: entities[m.entityId]!,
          verseId: m.verseId,
          chapter: verses.firstWhere((v) => v.id == m.verseId).chapter,
          ordinal: ordinalOf[m.verseId]!,
        ),
  ];

  final choices = BookVerseChoices.of(verses, annotations);

  final entries = <GoldenEntry>[];
  var seed = 1;
  var guard = 0;
  while (entries.length < generatorGoldenCount && guard < 20000) {
    guard++;
    final v = verses[seed % verses.length];
    final a = annotations[v.id];
    final gridRow = _gridRowFor(pattern, seed);
    seed++;
    if (a == null) continue;
    final q = _generate(
      pattern: pattern,
      verse: v,
      annotation: a,
      book: book,
      gridRow: gridRow,
      seed: seed - 1,
      corpusVersion: version,
      pool: pool,
      choices: choices,
      pericopes: pericopes,
      speakers: speakers,
      mentions: mentions,
      entities: entities,
      events: events,
      whoOccs: whoOccs,
    );
    if (q == null) continue;
    entries.add(
      GoldenEntry(seed: seed - 1, gridRow: gridRow, verseId: v.id, question: q),
    );
  }
  if (entries.length < generatorGoldenCount) {
    throw StateError(
      'Patron ${pattern.name} : ${entries.length}/$generatorGoldenCount '
      'questions (guard=$guard)',
    );
  }
  return GoldenFile(
    generatorVersion: generatorVersion,
    patternId: pattern,
    bookId: 'Demo',
    entries: entries,
  );
}

/// Régénère une entrée ; `null` si le générateur ne produit plus la question.
Question? regenerateEntry(
  GoldenEntry entry,
  PatternId pattern, {
  required Book book,
  required String corpusVersion,
  required List<DistractorCandidate> pool,
  required BookVerseChoices choices,
  required List<Pericope> pericopes,
  required List<SpeakerAnnotation> speakers,
  required List<Mention> mentions,
  required Map<String, Entity> entities,
  required List<StoryEvent> events,
  required List<WhoEntityOccurrence> whoOccs,
  required Map<String, Verse> verseById,
  required Map<String, VerseAnnotation> annotations,
}) {
  final v = verseById[entry.verseId];
  final a = annotations[entry.verseId];
  if (v == null || a == null) return null;
  return _generate(
    pattern: pattern,
    verse: v,
    annotation: a,
    book: book,
    gridRow: entry.gridRow,
    seed: entry.seed,
    corpusVersion: corpusVersion,
    pool: pool,
    choices: choices,
    pericopes: pericopes,
    speakers: speakers,
    mentions: mentions,
    entities: entities,
    events: events,
    whoOccs: whoOccs,
  );
}

int _gridRowFor(PatternId pattern, int seed) => switch (pattern) {
  PatternId.fillBlankChoice => 1 + (seed % 3),
  PatternId.fillBlankTyped => 4 + (seed % 3),
  PatternId.chapter => 1 + (seed % 3),
  PatternId.episode => 3,
  PatternId.order || PatternId.bankOrder => 4,
  PatternId.who => 2,
  PatternId.trueFalse || PatternId.bankTrueFalse => 5,
  PatternId.verseEnding => 1 + (seed % 3),
  PatternId.nextVerse => 5,
  PatternId.intruder ||
  PatternId.bankMcq ||
  PatternId.bankFillFact ||
  PatternId.bankMatch => 2,
};

Question? _generate({
  required PatternId pattern,
  required Verse verse,
  required VerseAnnotation annotation,
  required Book book,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  required List<DistractorCandidate> pool,
  required BookVerseChoices choices,
  required List<Pericope> pericopes,
  required List<SpeakerAnnotation> speakers,
  required List<Mention> mentions,
  required Map<String, Entity> entities,
  required List<StoryEvent> events,
  required List<WhoEntityOccurrence> whoOccs,
}) {
  switch (pattern) {
    case PatternId.fillBlankChoice:
      return generateFillBlankChoice(
        verse: verse,
        annotation: annotation,
        book: book,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        bookCandidates: pool,
        pericopes: pericopes,
      );
    case PatternId.fillBlankTyped:
      return generateFillBlankTyped(
        verse: verse,
        annotation: annotation,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
      );
    case PatternId.verseEnding:
      return generateVerseEnding(
        verse: verse,
        book: choices,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
      );
    case PatternId.nextVerse:
      return generateNextVerse(
        verse: verse,
        book: choices,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
      );
    case PatternId.chapter:
      return generateChapter(
        verse: verse,
        book: book,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
      );
    case PatternId.episode:
      return generateEpisode(
        verse: verse,
        bookPericopes: pericopes,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
      );
    case PatternId.order:
      return generateOrder(
        bookEvents: events,
        hasTierB: book.hasTierB,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
      );
    case PatternId.who:
      for (final speech in speakers) {
        if (speech.verseId != verse.id) continue;
        final entity = entities[speech.entityId];
        if (entity == null) continue;
        final q = generateWho(
          verse: verse,
          kind: WhoKind.speaker,
          correct: entity,
          bookOccurrences: whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          pericopes: pericopes,
          start: speech.start,
          end: speech.end,
        );
        if (q != null) return q;
      }
      for (final mention in mentions) {
        if (mention.verseId != verse.id) continue;
        final entity = entities[mention.entityId];
        if (entity == null) continue;
        final q = generateWho(
          verse: verse,
          kind: WhoKind.mention,
          correct: entity,
          bookOccurrences: whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          pericopes: pericopes,
          start: mention.start,
          end: mention.end,
        );
        if (q != null) return q;
      }
      return null;
    case PatternId.trueFalse:
      for (final speech in speakers) {
        if (speech.verseId != verse.id) continue;
        final entity = entities[speech.entityId];
        if (entity == null) continue;
        final q = generateTrueFalse(
          verse: verse,
          sensitiveOutOfContext: annotation.sensitiveOutOfContext,
          subject: TrueFalseSubject.speaker,
          correct: entity,
          bookOccurrences: whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          pericopes: pericopes,
          sameRoleEntityIds: {
            for (final s in speakers)
              if (s.entityId != speech.entityId) s.entityId,
          },
          start: speech.start,
          end: speech.end,
        );
        if (q != null) return q;
      }
      for (final mention in mentions) {
        if (mention.verseId != verse.id) continue;
        final entity = entities[mention.entityId];
        if (entity == null) continue;
        final q = generateTrueFalse(
          verse: verse,
          sensitiveOutOfContext: annotation.sensitiveOutOfContext,
          subject: TrueFalseSubject.mention,
          correct: entity,
          bookOccurrences: whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          pericopes: pericopes,
          start: mention.start,
          end: mention.end,
        );
        if (q != null) return q;
      }
      return null;
    case PatternId.intruder:
      return generateIntruder(
        verse: verse,
        book: book,
        lexicon: const [
          ProperName(
            normalizedForm: 'pierre',
            canonicalForm: 'Pierre',
            type: 'personne',
          ),
          ProperName(
            normalizedForm: 'jean',
            canonicalForm: 'Jean',
            type: 'personne',
          ),
          ProperName(
            normalizedForm: 'moise',
            canonicalForm: 'Moïse',
            type: 'personne',
          ),
          ProperName(
            normalizedForm: 'abraham',
            canonicalForm: 'Abraham',
            type: 'personne',
          ),
          ProperName(
            normalizedForm: 'david',
            canonicalForm: 'David',
            type: 'personne',
          ),
        ],
        bookVerseTexts: [verse.text, 'Pierre et Jean étaient là.'],
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
      );
    case PatternId.bankMcq:
    case PatternId.bankTrueFalse:
    case PatternId.bankMatch:
    case PatternId.bankOrder:
    case PatternId.bankFillFact:
      return null;
  }
}
