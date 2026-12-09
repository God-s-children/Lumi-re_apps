// LUM-053 : mesure GEN-10 sur l'appareil / émulateur / Chrome.
import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('générateur : série ≤ 300 ms, question ≤ 50 ms', (tester) async {
    final corpus = _fixtureCorpus();
    final gen = DiscoverySeriesGenerator(corpus);

    SeriesRequest req(int index) => SeriesRequest(
      seriesId: 'perf-$index',
      profileId: 'perf',
      bookId: 'Demo',
      level: 1,
      kind: SeriesKind.discovery,
      index: index,
    );

    await gen.buildSeries(req(0)); // warm-up

    var worstSeries = 0;
    var worstPerQuestion = 0.0;
    for (var i = 1; i <= 10; i++) {
      final sample = await measureSeriesGeneration(gen, req(i));
      expect(sample, isNotNull);
      if (sample!.elapsedMicros > worstSeries) {
        worstSeries = sample.elapsedMicros;
      }
      if (sample.perQuestionMicros > worstPerQuestion) {
        worstPerQuestion = sample.perQuestionMicros;
      }
    }

    // ignore: avoid_print
    print(
      'perf mobile : pire série=${(worstSeries / 1000).toStringAsFixed(1)} ms, '
      'pire moy/question=${(worstPerQuestion / 1000).toStringAsFixed(2)} ms',
    );

    expect(worstSeries, lessThanOrEqualTo(maxSeriesGenerationMicros));
    expect(
      worstPerQuestion,
      lessThanOrEqualTo(maxQuestionGenerationMicros.toDouble()),
    );
  });
}

/// Mini-corpus en mémoire (même esprit que le fixture domaine LUM-050).
InMemoryCorpus _fixtureCorpus() {
  const bookId = 'Demo';
  const words = [
    'maison',
    'chemin',
    'soleil',
    'pierre',
    'nuage',
    'fleuve',
    'temple',
    'huile',
    'sable',
    'montagne',
    'vallee',
    'jardin',
    'porte',
    'lampe',
    'table',
    'pain',
    'fruit',
    'arbre',
    'rocher',
    'source',
    'navire',
    'ancre',
    'voile',
    'filet',
    'brebis',
    'berger',
    'troupeau',
    'olive',
    'raisin',
    'ble',
    'orge',
    'miel',
    'lait',
    'farine',
    'sel',
    'encens',
    'parchemin',
    'sceptre',
    'couronne',
    'armure',
  ];
  final entities = const [
    Entity(id: 'PERS:jesus', type: 'PERS', displayName: 'Jésus'),
    Entity(id: 'PERS:pierre', type: 'PERS', displayName: 'Pierre'),
    Entity(id: 'PERS:jean', type: 'PERS', displayName: 'Jean'),
    Entity(id: 'PERS:jacques', type: 'PERS', displayName: 'Jacques'),
    Entity(id: 'PERS:marie', type: 'PERS', displayName: 'Marie'),
    Entity(id: 'PERS:andre', type: 'PERS', displayName: 'André'),
  ];

  final verses = <Verse>[];
  final annotations = <VerseAnnotation>[];
  final speakers = <SpeakerAnnotation>[];
  final mentions = <Mention>[];
  final events = <StoryEvent>[];
  final pericopes = <Pericope>[];
  var lex = 0;
  String next() => words[lex++ % words.length];

  for (var i = 0; i < 30; i++) {
    final ch = (i % 6) + 1;
    final n = (i ~/ 6) + 1;
    final id = '$bookId.$ch.$n';
    final w1 = next();
    final w2 = next();
    final w3 = next();
    final w4 = next();
    final text =
        'Voici le $w1 et le $w2 avec le $w3 près du $w4 dans le récit.';
    verses.add(
      Verse(
        id: id,
        bookId: bookId,
        chapter: ch,
        number: n,
        text: text,
        normalizedText: normaliser(text),
      ),
    );
    MaskableWord mw(String form) {
      final start = text.indexOf(form);
      return MaskableWord(
        start: start,
        end: start + form.length - 1,
        category: MaskableCategory.other,
        score: 0.8,
      );
    }

    annotations.add(
      VerseAnnotation(
        verseId: id,
        eligible: true,
        notoriety: 0.4,
        difficulty: 0.4,
        level: 1,
        maskableWords: [mw(w1), mw(w2), mw(w3), mw(w4)],
      ),
    );
    final entity = entities[i % entities.length];
    const quote = 'Voici';
    final qStart = text.indexOf(quote);
    speakers.add(
      SpeakerAnnotation(
        verseId: id,
        start: qStart,
        end: qStart + quote.length - 1,
        entityId: entity.id,
      ),
    );
    final mStart = text.indexOf(w1);
    mentions.add(
      Mention(
        verseId: id,
        start: mStart,
        end: mStart + w1.length - 1,
        form: w1,
        entityId: entity.id,
      ),
    );
  }
  verses.sort((a, b) {
    final c = a.chapter.compareTo(b.chapter);
    return c != 0 ? c : a.number.compareTo(b.number);
  });
  for (var i = 0; i < 12; i++) {
    final v = verses[i];
    events.add(
      StoryEvent(
        id: 'EVT:suite-$i',
        bookId: bookId,
        sequence: 'suite-demo',
        rank: i + 1,
        label: v.text.split(' ').take(4).join(' '),
        keyVerseId: v.id,
        verseIds: [v.id],
      ),
    );
  }
  for (var i = 0; i < verses.length; i += 4) {
    final end = (i + 3 < verses.length) ? i + 3 : verses.length - 1;
    pericopes.add(
      Pericope(
        id: 'PER:bloc-$i',
        bookId: bookId,
        title: 'Épisode ${i ~/ 4 + 1}',
        firstVerseId: verses[i].id,
        lastVerseId: verses[end].id,
      ),
    );
  }

  return InMemoryCorpus(
    manifest: const CorpusManifest(
      corpusVersion: 'perf-fixture-1',
      checksum:
          '0000000000000000000000000000000000000000000000000000000000000000',
      allocationVersion: 'perf-fixture-1',
    ),
    categories: const [
      Category(
        id: 'test',
        name: 'Test',
        testament: Testament.newTestament,
        rank: 1,
      ),
    ],
    books: const [
      Book(
        id: bookId,
        rank: 1,
        shortName: 'Demo',
        longName: 'Livre Demo',
        nominalForm: 'le livre Demo',
        genitiveForm: 'du livre Demo',
        testament: Testament.newTestament,
        categoryId: 'test',
        chapterCount: 6,
        levelCount: 10,
        hasTierB: true,
      ),
    ],
    chapters: [
      for (var ch = 1; ch <= 6; ch++)
        Chapter(
          bookId: bookId,
          number: ch,
          verseCount: verses.where((v) => v.chapter == ch).length,
        ),
    ],
    verses: verses,
    annotations: annotations,
    levelAllocations: const [
      LevelAllocation(bookId: bookId, level: 1, gridRow: 1, verseCount: 30),
    ],
    entities: entities,
    speakers: speakers,
    mentions: mentions,
    storyEvents: events,
    pericopes: pericopes,
  );
}
