/// Le garde-fou de vérité des questions (décision D24).
///
/// Le générateur (tests de référence, GEN-11), les doublures de test et
/// l'application peuvent l'appeler : une question qui a un problème ne doit
/// jamais être montrée.
library;

import '../text/normaliser.dart';
import 'corpus.dart';
import 'question.dart';

/// Les problèmes d'une question ; une liste vide si elle est correcte.
///
/// Avec [verses] (les versets par identifiant), vérifie aussi la règle de
/// vérité : le passage, une fois ses trous remplis par la bonne réponse,
/// redonne **exactement** le texte du verset.
List<String> questionProblems(Question q, {Map<String, Verse>? verses}) {
  final problems = <String>[];
  void problem(String message) => problems.add(message);

  if (q.gridRow < 1 || q.gridRow > 10) {
    problem('gridRow ${q.gridRow} hors de 1..10');
  }
  if (q.prompt.trim().isEmpty) problem('énoncé vide');
  if (q.supportVerseIds.isEmpty) problem('aucun verset support');
  if (q.supportVerseIds.toSet().length != q.supportVerseIds.length) {
    problem('verset support en double');
  }
  if (q.contextVerseIds.any(q.supportVerseIds.contains)) {
    problem('un verset de contexte est aussi un verset support');
  }
  if (q.answerMode != q.patternId.answerMode) {
    problem(
      'mode ${q.answerMode.name} incompatible avec le patron '
      '${q.patternId.name}',
    );
  }

  // Le passage : texte exact et trous.
  final blanks = [
    for (final s in q.passage)
      if (s case BlankSegment(:final blankIndex)) blankIndex,
  ];
  final hideBankPassage =
      q.patternId == PatternId.bankMcq ||
      q.patternId == PatternId.bankTrueFalse ||
      q.patternId == PatternId.bankMatch;
  if (q.patternId == PatternId.order || q.patternId == PatternId.bankOrder) {
    if (q.passage.isNotEmpty || q.passageVerseId != null) {
      problem('le patron order n\'affiche pas de passage');
    }
  } else if (hideBankPassage && q.passage.isEmpty) {
    // QCM / VF / paires de la banque : le verset est montré au retour.
  } else {
    if (q.passage.isEmpty || q.passageVerseId == null) {
      problem('passage manquant');
    }
    if (q.passageVerseId != null &&
        !q.supportVerseIds.contains(q.passageVerseId)) {
      problem('le verset du passage n\'est pas un verset support');
    }
  }
  if (q.patternId.hasBlanks) {
    if (blanks.isEmpty) problem('aucun trou');
    final expected = [for (var i = 0; i < blanks.length; i++) i];
    if (!_sameList(blanks, expected)) {
      problem('trous mal numérotés : $blanks');
    }
  } else if (blanks.isNotEmpty) {
    problem('trou dans un patron sans trou');
  }
  for (final s in q.passage) {
    if (s case TextSegment(:final text) when text.isEmpty) {
      problem('morceau de texte vide');
    }
  }

  // La bonne réponse, et elle seule.
  List<String>? fill;
  switch (q.answerKey) {
    case ChoiceAnswerKey(:final choices, :final correctIndex):
      if (choices.length < 2) problem('moins de 2 choix');
      if (correctIndex < 0 || correctIndex >= choices.length) {
        problem('correctIndex $correctIndex hors des choix');
      }
      final partCount = q.patternId.hasBlanks ? blanks.length : 1;
      for (final c in choices) {
        if (c.parts.length != partCount) {
          problem('le choix « ${c.label} » a ${c.parts.length} parties');
        }
        if (c.parts.any((p) => p.trim().isEmpty)) problem('choix vide');
      }
      // Deux choix identiques une fois normalisés rendraient la question
      // ambiguë : il n'y a qu'une bonne réponse.
      final normalized = {for (final c in choices) normaliser(c.label)};
      if (normalized.length != choices.length) {
        problem('deux choix identiques');
      }
      if (correctIndex >= 0 && correctIndex < choices.length) {
        fill = choices[correctIndex].parts;
      }
    case TypingAnswerKey(blanks: final keys):
      if (keys.length != blanks.length) {
        problem('${keys.length} réponses pour ${blanks.length} trous');
      }
      for (final b in keys) {
        if (b.acceptedForms.isEmpty ||
            b.acceptedForms.any((f) => f.trim().isEmpty)) {
          problem('trou sans forme acceptée');
        }
      }
      if (keys.every((b) => b.acceptedForms.isNotEmpty)) {
        fill = [for (final b in keys) b.acceptedForms.first];
      }
    case OrderingAnswerKey(:final items, :final correctOrder):
      if (items.length < 3 || items.length > 5) {
        problem('${items.length} éléments à ordonner (3 à 5 attendus)');
      }
      final sorted = [...correctOrder]..sort();
      if (!_sameList(sorted, [for (var i = 0; i < items.length; i++) i])) {
        problem('correctOrder n\'est pas une permutation des éléments');
      }
      if (items.toSet().length != items.length) {
        problem('deux éléments identiques');
      }
      // Générateur v10 : un verset clé par élément. Banque préparée : les
      // supports couvrent la référence, pas un événement chacun.
      if (q.patternId != PatternId.bankOrder &&
          items.length != q.supportVerseIds.length + q.contextVerseIds.length) {
        problem('un verset clé par élément attendu');
      }
    case TrueFalseAnswerKey():
      break;
    case MatchingAnswerKey(
      :final left,
      :final right,
      :final correctRightIndices,
    ):
      if (left.length < 2 || right.length < 2) {
        problem('moins de 2 paires');
      }
      if (left.length != right.length ||
          left.length != correctRightIndices.length) {
        problem('paires gauche/droite incohérentes');
      }
      final sorted = [...correctRightIndices]..sort();
      if (!_sameList(sorted, [for (var i = 0; i < right.length; i++) i])) {
        problem('correctRightIndices n\'est pas une permutation');
      }
      if (left.toSet().length != left.length ||
          right.toSet().length != right.length) {
        problem('deux libellés identiques dans les paires');
      }
  }

  // Règle de vérité : le texte affiché est celui du verset, mot pour mot.
  // Banque préparée : la vérité est validée hors ligne (validate_bank.py) ;
  // le passage peut être un extrait / hint sans reconstruire tout le verset.
  if (verses != null &&
      q.passageVerseId != null &&
      !q.patternId.isPreparedBank) {
    final verse = verses[q.passageVerseId];
    if (verse == null) {
      problem('verset ${q.passageVerseId} introuvable');
    } else if (fill != null || !q.patternId.hasBlanks) {
      final rebuilt = StringBuffer();
      for (final s in q.passage) {
        switch (s) {
          case TextSegment(:final text):
            rebuilt.write(text);
          case BlankSegment(:final blankIndex):
            final r = fill;
            rebuilt.write(
              r != null && blankIndex < r.length ? r[blankIndex] : '',
            );
        }
      }
      // Le début du verset, complété par la bonne fin.
      if (q.patternId == PatternId.verseEnding && fill != null) {
        rebuilt.writeAll(fill);
      }
      final shown = rebuilt.toString();
      // QUI locuteur : le passage peut être la parole seule (extrait exact
      // Segond), sans l'amorce narrative — toujours du texte du verset.
      final whoSpeechExcerpt =
          q.patternId == PatternId.who &&
          shown.isNotEmpty &&
          verse.text.contains(shown);
      if (shown != verse.text && !whoSpeechExcerpt) {
        problem(
          'le passage ne redonne pas le texte exact de ${verse.id} : '
          '« $shown »',
        );
      }
    }
  }
  if (verses != null && q.patternId == PatternId.nextVerse) {
    final shown = verses[q.passageVerseId];
    final next = shown == null
        ? null
        : verses['${shown.bookId}.${shown.chapter}.${shown.number + 1}'];
    if (fill == null || next == null || fill.join() != next.text) {
      problem('la bonne réponse n\'est pas le verset suivant');
    }
    if (next != null && q.contextVerseIds.contains(next.id)) {
      problem('le contexte montre le verset suivant');
    }
  }
  if (verses != null) {
    for (final id in [...q.supportVerseIds, ...q.contextVerseIds]) {
      if (!verses.containsKey(id)) problem('verset $id introuvable');
    }
  }
  return problems;
}

bool _sameList(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
