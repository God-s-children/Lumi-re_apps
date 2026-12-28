/// Corpus synthétique pour LUM-050 (séries de découverte).
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';

const discoveryFixtureVersion = 'discovery-fixture-1';

/// Vocabulaire distinct pour les mots masquables / distracteurs.
const _lexicon = [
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
  'epee',
  'bouclier',
  'casque',
  'sandale',
  'ceinture',
  'manteau',
  'tunique',
  'anneau',
];

const _entities = [
  Entity(id: 'PERS:jesus', type: 'PERS', displayName: 'Jésus'),
  Entity(id: 'PERS:pierre', type: 'PERS', displayName: 'Pierre'),
  Entity(id: 'PERS:jean', type: 'PERS', displayName: 'Jean'),
  Entity(id: 'PERS:jacques', type: 'PERS', displayName: 'Jacques'),
  Entity(id: 'PERS:marie', type: 'PERS', displayName: 'Marie'),
  Entity(id: 'PERS:andre', type: 'PERS', displayName: 'André'),
  Entity(id: 'GROUPE:disciples', type: 'GROUPE', displayName: 'Les disciples'),
  Entity(id: 'GROUPE:foule', type: 'GROUPE', displayName: 'La foule'),
];

/// Livre synthétique avec assez de versets pour une série complète.
///
/// [gridRow] : ligne de grille du niveau 1 (et unique si [levelCount] == 1).
/// [hasTierB] : active QUI / VF / EPISODE / ORDRE.
InMemoryCorpus discoveryCorpus({
  int gridRow = 1,
  bool hasTierB = true,
  int levelCount = 10,
  int verseCount = 30,
  int chapterCount = 6,
  bool sensitiveFirst = false,

  /// Le premier verset du chapitre 2 répète celui du chapitre 1.
  bool repeatedText = false,

  /// Chaque nom désigne deux personnes dans son verset.
  bool sameName = false,

  /// Sans paroles, « Qui… » et vrai/faux portent sur les noms.
  bool speeches = true,

  /// Versets écartés de « De quel épisode ? ».
  bool Function(String verseId)? excludedFromEpisode,
}) {
  assert(verseCount >= 5);
  assert(chapterCount >= 1);

  final bookId = hasTierB ? 'Demo' : 'Solo';
  final chaptersCount = chapterCount < verseCount ? chapterCount : verseCount;

  final verses = <Verse>[];
  final annotations = <VerseAnnotation>[];
  final speakers = <SpeakerAnnotation>[];
  final mentions = <Mention>[];
  final events = <StoryEvent>[];
  final pericopes = <Pericope>[];

  var lex = 0;
  String nextWord() {
    // Un mot n'apparaît qu'une fois dans le livre : sinon il serait
    // visible dans les versets de contexte et jamais masqué (#229).
    final tour = lex ~/ _lexicon.length;
    final w = '${_lexicon[lex % _lexicon.length]}${tour == 0 ? '' : tour}';
    lex++;
    return w;
  }

  for (var i = 0; i < verseCount; i++) {
    if (repeatedText && i == 1) lex = 0;
    final ch = (i % chaptersCount) + 1;
    final n = (i ~/ chaptersCount) + 1;
    final id = '$bookId.$ch.$n';
    final w1 = nextWord();
    final w2 = nextWord();
    final w3 = nextWord();
    final w4 = nextWord();
    // Noms bibliques injectés pour que l'intrus trouve des présents/absents.
    // Indexé sur le tour de lexique pour rester identique si `repeatedText`.
    const presents = ['Abraham', 'Moïse', 'David', 'Égypte', 'Israël'];
    final present = presents[(lex - 1) % presents.length];
    final text =
        'Voici le $w1 et le $w2, avec le $w3 près du $w4 ; '
        '$present est nommé dans le récit.';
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

    MaskableWord mw(
      String form, {
      MaskableCategory category = MaskableCategory.other,
    }) {
      final start = text.indexOf(form);
      return MaskableWord(
        start: start,
        end: start + form.length - 1,
        category: category,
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
        sensitiveOutOfContext: sensitiveFirst && i == 0,
        excludedFromEpisode: excludedFromEpisode?.call(id) ?? false,
        // Nom propre biblique : requis pour TROU_CHOIX / TROU_LIBRE (v10).
        maskableWords: [
          mw(w1),
          mw(w2),
          mw(w3),
          mw(w4),
          mw(present, category: MaskableCategory.properName),
        ],
      ),
    );

    if (hasTierB) {
      // Uniquement des PERS : assez de distracteurs du même type (QUI / VF).
      final pers = [
        for (final e in _entities)
          if (e.type == 'PERS') e,
      ];
      final entity = pers[i % pers.length];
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
      final mentionForm = w1;
      final mStart = text.indexOf(mentionForm);
      for (final e in [entity, if (sameName) pers[(i + 1) % pers.length]]) {
        mentions.add(
          Mention(
            verseId: id,
            start: mStart,
            end: mStart + mentionForm.length - 1,
            form: mentionForm,
            entityId: e.id,
          ),
        );
      }
    }
  }

  // Ordre canonique : par chapitre puis numéro.
  verses.sort((a, b) {
    final c = a.chapter.compareTo(b.chapter);
    return c != 0 ? c : a.number.compareTo(b.number);
  });

  if (hasTierB) {
    // Une séquence ORDRE sur les 12 premiers versets.
    final keyCount = verseCount < 12 ? verseCount : 12;
    for (var i = 0; i < keyCount; i++) {
      final v = verses[i];
      final label = v.text.split(' ').take(4).join(' ');
      events.add(
        StoryEvent(
          id: 'EVT:suite-$i',
          bookId: bookId,
          sequence: 'suite-demo',
          rank: i + 1,
          label: label,
          keyVerseId: v.id,
          verseIds: [v.id],
        ),
      );
    }

    // Péricopes de 3–4 versets.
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
  }

  final chapters = [
    for (var ch = 1; ch <= chaptersCount; ch++)
      Chapter(
        bookId: bookId,
        number: ch,
        verseCount: verses.where((v) => v.chapter == ch).length,
      ),
  ];

  return InMemoryCorpus(
    manifest: const CorpusManifest(
      corpusVersion: discoveryFixtureVersion,
      checksum:
          '0000000000000000000000000000000000000000000000000000000000000000',
      allocationVersion: discoveryFixtureVersion,
    ),
    categories: [
      Category(
        id: 'test',
        name: 'Test',
        testament: Testament.newTestament,
        rank: 1,
      ),
    ],
    books: [
      Book(
        id: bookId,
        rank: 1,
        shortName: bookId,
        longName: 'Livre $bookId',
        nominalForm: 'le livre $bookId',
        genitiveForm: 'du livre $bookId',
        testament: Testament.newTestament,
        categoryId: 'test',
        chapterCount: chaptersCount,
        levelCount: levelCount,
        hasTierB: hasTierB,
      ),
    ],
    chapters: chapters,
    verses: verses,
    annotations: annotations,
    levelAllocations: [
      LevelAllocation(
        bookId: bookId,
        level: 1,
        gridRow: gridRow,
        verseCount: verseCount,
      ),
      for (var level = 2; level <= levelCount; level++)
        LevelAllocation(
          bookId: bookId,
          level: level,
          gridRow: level <= 10 ? level : 10,
          verseCount: 0,
        ),
    ],
    entities: hasTierB ? _entities : const [],
    speakers: speeches ? speakers : const [],
    mentions: mentions,
    storyEvents: events,
    pericopes: pericopes,
    // Lexique minimal pour INTRUS (noms absents du texte synthétique).
    properNames: const [
      ProperName(
        normalizedForm: 'abraham',
        canonicalForm: 'Abraham',
        type: 'personne',
      ),
      ProperName(
        normalizedForm: 'moise',
        canonicalForm: 'Moïse',
        type: 'personne',
      ),
      ProperName(
        normalizedForm: 'david',
        canonicalForm: 'David',
        type: 'personne',
      ),
      ProperName(
        normalizedForm: 'salomon',
        canonicalForm: 'Salomon',
        type: 'personne',
      ),
      ProperName(
        normalizedForm: 'elie',
        canonicalForm: 'Élie',
        type: 'personne',
      ),
      ProperName(
        normalizedForm: 'egypt',
        canonicalForm: 'Égypte',
        type: 'lieu',
      ),
      ProperName(
        normalizedForm: 'babylone',
        canonicalForm: 'Babylone',
        type: 'lieu',
      ),
      ProperName(
        normalizedForm: 'nineve',
        canonicalForm: 'Ninive',
        type: 'lieu',
      ),
      ProperName(
        normalizedForm: 'canaan',
        canonicalForm: 'Canaan',
        type: 'lieu',
      ),
      ProperName(
        normalizedForm: 'israel',
        canonicalForm: 'Israël',
        type: 'peuple',
      ),
      ProperName(
        normalizedForm: 'philistins',
        canonicalForm: 'Philistins',
        type: 'peuple',
      ),
      ProperName(
        normalizedForm: 'egyptiens',
        canonicalForm: 'Égyptiens',
        type: 'peuple',
      ),
    ],
  );
}

SeriesRequest discoveryRequest({
  required String bookId,
  int level = 1,
  int index = 0,
  List<String> seenVerseIds = const [],
  String seriesId = 'series-1',
  String profileId = 'profile-1',
}) => SeriesRequest(
  seriesId: seriesId,
  profileId: profileId,
  bookId: bookId,
  level: level,
  kind: SeriesKind.discovery,
  index: index,
  seenVerseIds: seenVerseIds,
);
