/// Patron INTRUS : connaissance biblique sans appui sur le français.
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../text/normaliser.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';

/// Types de noms retenus pour l'intrus (alignés sur `proper_names.type`).
const _typesUtiles = {'personne', 'lieu', 'peuple', 'PERS', 'LIEU', 'PEUPLE'};

String _typeLabel(String type) {
  final t = type.toLowerCase();
  if (t == 'lieu' || t == 'place') return 'lieux';
  if (t == 'peuple' || t == 'people') return 'peuples';
  return 'personnages';
}

/// Vrai si la forme normalisée du nom apparaît dans au moins un texte.
bool _nameInBook(ProperName name, List<String> normalizedTexts) {
  final needle = ' ${name.normalizedForm} ';
  for (final t in normalizedTexts) {
    if (t.contains(needle)) return true;
  }
  return false;
}

/// Génère une question [PatternId.intruder], ou `null` si le livre n'a pas
/// assez de noms propres contrastés.
///
/// Affiche un verset du livre et demande lequel des choix **n'apparaît pas**
/// dans le livre (connaissance du récit, pas de la grammaire du verset).
Question? generateIntruder({
  required Verse verse,
  required Book book,
  required List<ProperName> lexicon,
  required List<String> bookVerseTexts,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],
}) {
  final settings = gridRowSettings(gridRow);
  final need = settings.choiceCount;
  if (need < 2) return null;

  final normalizedTexts = [
    for (final t in bookVerseTexts) ' ${normaliser(t)} ',
  ];
  final byType = <String, List<ProperName>>{};
  for (final n in lexicon) {
    if (!_typesUtiles.contains(n.type) &&
        !_typesUtiles.contains(n.type.toUpperCase())) {
      // Accepte aussi les libellés français du corpus embarqué.
      final tl = n.type.toLowerCase();
      if (tl != 'personne' && tl != 'lieu' && tl != 'peuple') continue;
    }
    (byType[n.type.toLowerCase()] ??= []).add(n);
  }
  // Normalise les clés.
  final personnes = byType['personne'] ?? byType['pers'] ?? const <ProperName>[];
  final lieux = byType['lieu'] ?? const <ProperName>[];
  final peuples = byType['peuple'] ?? const <ProperName>[];

  final rng = Prng(seed);
  final typeOrder = rng.shuffle(['personne', 'lieu', 'peuple']);
  for (final typeKey in typeOrder) {
    final pool = switch (typeKey) {
      'lieu' => lieux,
      'peuple' => peuples,
      _ => personnes,
    };
    if (pool.length < need) continue;

    final inBook = <ProperName>[];
    final outBook = <ProperName>[];
    final seenNorm = <String>{};
    for (final n in pool) {
      if (!seenNorm.add(n.normalizedForm)) continue;
      if (_nameInBook(n, normalizedTexts)) {
        inBook.add(n);
      } else {
        outBook.add(n);
      }
    }
    if (inBook.length < need - 1 || outBook.isEmpty) continue;

    final intruder = rng.shuffle(outBook).first;
    final distractors = rng.shuffle(inBook).take(need - 1).toList();
    if (distractors.length < need - 1) continue;

    final all = [intruder, ...distractors];
    final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
    final choices = [
      for (final i in order) Choice(parts: [all[i].canonicalForm]),
    ];
    final correctIndex = order.indexOf(0);

    final prompt =
        'Lequel de ces ${_typeLabel(typeKey)} n’apparaît PAS '
        'dans ${book.nominalForm} ?';
    final passage = [PassageSegment.text(verse.text)];
    final answerKey = AnswerKey.choice(
      choices: choices,
      correctIndex: correctIndex,
    );
    final fingerprint = questionFingerprint(
      generatorVersion: generatorVersion,
      patternId: PatternId.intruder,
      supportVerseIds: [verse.id],
      prompt: prompt,
      passage: passage,
      answerKey: answerKey,
    );

    return Question(
      fingerprint: fingerprint,
      patternId: PatternId.intruder,
      gridRow: gridRow,
      prompt: prompt,
      passage: passage,
      passageVerseId: verse.id,
      contextVerseIds: contextVerseIds,
      supportVerseIds: [verse.id],
      answerKey: answerKey,
      seed: seed,
      generatorVersion: generatorVersion,
      corpusVersion: corpusVersion,
    );
  }
  return null;
}

/// Variante épisode (palier B) : l'intrus n'apparaît pas dans la péricope.
Question? generateIntruderInEpisode({
  required Verse verse,
  required Book book,
  required List<String> episodeTexts,
  required List<ProperName> lexicon,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],
}) {
  final settings = gridRowSettings(gridRow);
  final need = settings.choiceCount;
  if (need < 2 || episodeTexts.isEmpty) return null;

  final normalizedTexts = [
    for (final t in episodeTexts) ' ${normaliser(t)} ',
  ];
  final personnes = [
    for (final n in lexicon)
      if (n.type.toLowerCase() == 'personne' || n.type == 'PERS') n,
  ];
  if (personnes.length < need) return null;

  final inEp = <ProperName>[];
  final outEp = <ProperName>[];
  final seen = <String>{};
  for (final n in personnes) {
    if (!seen.add(n.normalizedForm)) continue;
    if (_nameInBook(n, normalizedTexts)) {
      inEp.add(n);
    } else {
      outEp.add(n);
    }
  }
  if (inEp.length < need - 1 || outEp.isEmpty) return null;

  final rng = Prng(seed);
  final intruder = rng.shuffle(outEp).first;
  final distractors = rng.shuffle(inEp).take(need - 1).toList();
  if (distractors.length < need - 1) return null;

  final all = [intruder, ...distractors];
  final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
  final choices = [
    for (final i in order) Choice(parts: [all[i].canonicalForm]),
  ];
  final correctIndex = order.indexOf(0);

  // Ne spoile pas le titre dans l'énoncé : on pointe le passage affiché.
  const prompt =
      'Lequel de ces personnages n’apparaît PAS dans l’épisode de ce passage ?';
  final passage = [PassageSegment.text(verse.text)];
  final answerKey = AnswerKey.choice(
    choices: choices,
    correctIndex: correctIndex,
  );
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.intruder,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.intruder,
    gridRow: gridRow,
    prompt: prompt,
    passage: passage,
    passageVerseId: verse.id,
    contextVerseIds: contextVerseIds,
    supportVerseIds: [verse.id],
    answerKey: answerKey,
    seed: seed,
    generatorVersion: generatorVersion,
    corpusVersion: corpusVersion,
  );
}
