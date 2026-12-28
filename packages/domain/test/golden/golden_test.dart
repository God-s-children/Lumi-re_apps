// LUM-052 : tests de référence du générateur (GEN-11).
@Tags(['golden'])
library;

import 'dart:convert';

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'golden_io.dart';
import 'golden_support.dart';

void main() {
  late Book book;
  late String corpusVersion;
  late List<DistractorCandidate> pool;
  late BookVerseChoices choices;
  late List<Pericope> pericopes;
  late List<SpeakerAnnotation> speakers;
  late List<Mention> mentions;
  late Map<String, Entity> entities;
  late List<StoryEvent> events;
  late List<WhoEntityOccurrence> whoOccs;
  late Map<String, Verse> verseById;
  late Map<String, VerseAnnotation> annotations;

  setUpAll(() async {
    final corpus = goldenCorpus();
    book = (await corpus.book('Demo'))!;
    corpusVersion = (await corpus.manifest()).corpusVersion;
    pool = await buildDistractorPool(corpus, 'Demo');
    pericopes = await corpus.pericopes('Demo');
    speakers = await corpus.speakers('Demo');
    mentions = await corpus.mentions('Demo');
    entities = {for (final e in await corpus.entities('Demo')) e.id: e};
    events = await corpus.storyEvents('Demo');
    final verses = <Verse>[];
    for (final ch in await corpus.chapters('Demo')) {
      verses.addAll(await corpus.chapterVerses('Demo', ch.number));
    }
    verseById = {for (final v in verses) v.id: v};
    annotations = {};
    for (final v in verses) {
      final a = await corpus.annotation(v.id);
      if (a != null) annotations[v.id] = a;
    }
    choices = BookVerseChoices.of(verses, annotations);
    final ordinalOf = {for (var i = 0; i < verses.length; i++) verses[i].id: i};
    whoOccs = [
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
    ];
  });

  for (final pattern in PatternId.values.where((p) => !p.isPreparedBank)) {
    test(
      '${pattern.name} : $generatorGoldenCount questions déterministes',
      () async {
        final a = await buildGolden(pattern);
        final b = await buildGolden(pattern);
        expect(a.generatorVersion, generatorVersion);
        expect(a.entries, hasLength(generatorGoldenCount));
        expect(a.toJson(), b.toJson());

        for (final entry in a.entries) {
          final again = regenerateEntry(
            entry,
            pattern,
            book: book,
            corpusVersion: corpusVersion,
            pool: pool,
            choices: choices,
            pericopes: pericopes,
            speakers: speakers,
            mentions: mentions,
            entities: entities,
            events: events,
            whoOccs: whoOccs,
            verseById: verseById,
            annotations: annotations,
          );
          expect(
            again,
            entry.question,
            reason: '${entry.verseId}#${entry.seed}',
          );
        }
      },
    );

    test('${pattern.name} : conforme au JSON versionné', () {
      final text = readGoldenFile(pattern.name);
      if (text == null) {
        // Chrome / absence de fichier : couvert par le test déterministe.
        return;
      }
      final golden = GoldenFile.fromJson(
        jsonDecode(text) as Map<String, dynamic>,
      );
      expect(golden.generatorVersion, generatorVersion);
      expect(golden.patternId, pattern);
      expect(golden.entries, hasLength(generatorGoldenCount));
      for (final entry in golden.entries) {
        final again = regenerateEntry(
          entry,
          pattern,
          book: book,
          corpusVersion: corpusVersion,
          pool: pool,
          choices: choices,
          pericopes: pericopes,
          speakers: speakers,
          mentions: mentions,
          entities: entities,
          events: events,
          whoOccs: whoOccs,
          verseById: verseById,
          annotations: annotations,
        );
        expect(again, entry.question, reason: 'fichier ${entry.seed}');
      }
    });
  }
}
