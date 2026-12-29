/// Contrôle qualité d'une banque préparée (pilote Marc).
///
/// Signale les questions trop faciles ou hors règles : réponse visible,
/// référence dans l'énoncé, trou hors D26, verset inéligible ou sensible,
/// tutoiement, distracteurs faibles, doublons.
library;

import '../text/normaliser.dart';
import 'prepared_question.dart';

/// Verset du corpus, avec les drapeaux utiles au contrôle.
class BankVerseInfo {
  const BankVerseInfo({
    required this.id,
    required this.text,
    required this.eligible,
    required this.sensitive,
    this.level,
  });

  final String id;
  final String text;
  final bool eligible;
  final bool sensitive;
  final int? level;
}

const _divineTitles = {'dieu', 'eternel', 'seigneur'};

const _familiarImperatives = {
  'associe',
  'relie',
  'remets',
  'mets',
  'choisis',
  'complete',
  'dis',
  'indique',
  'trouve',
  'lis',
  'reponds',
  'classe',
};

final _playerTu = RegExp(
  r"(^|[^A-Za-zÀ-ÿ])(tu|toi|ton|ta|tes|te)([^A-Za-zÀ-ÿ]|$)",
  caseSensitive: false,
);

final _referenceInPrompt = RegExp(
  r'(marc\s+\d+|chapitre\s+\d+|\b\d+[.:]\d+)',
  caseSensitive: false,
);

/// Problèmes d'une banque. Liste vide si tout est conforme.
List<String> preparedBankProblems({
  required List<PreparedQuestion> questions,
  required Map<String, BankVerseInfo> verses,
  required Set<String> properNames,
  required Set<String> numbers,
  Set<String> otherBookNames = const {},
  bool hideKnowledgePassage = true,
}) {
  final problems = <String>[];
  final prompts = <String, String>{};
  final normalizedPrompts = <String, String>{};

  for (final q in questions) {
    final pref = q.id;
    void flag(String message) => problems.add('$pref: $message');

    if (q.difficulty < 1 || q.difficulty > 10) {
      flag('difficulty ${q.difficulty} hors de 1..10');
    }

    final startId = '${q.bookId}.${q.chapter}.${q.verseStart}';
    final start = verses[startId];
    if (start == null) {
      flag('verset $startId absent du corpus');
    } else {
      if (!start.eligible) {
        flag('verset support $startId inéligible');
      }
      if (start.sensitive) {
        flag('verset support $startId sensible');
      }
      if (start.level != null && q.difficulty != start.level) {
        flag('difficulty ${q.difficulty} ≠ niveau ${start.level} de $startId');
      }
    }

    if (_referenceInPrompt.hasMatch(q.prompt)) {
      flag('référence ou chapitre dans l\'énoncé');
    }
    if (q.type == 'mcq' && !q.prompt.contains('?')) {
      flag('l\'énoncé d\'un QCM doit être une question');
    }
    if (q.type == 'true_false' && !q.prompt.startsWith('Vrai ou faux')) {
      flag('un vrai/faux commence par « Vrai ou faux »');
    }
    if (q.type == 'fill_fact' && !q.prompt.contains('____')) {
      flag('un trou doit montrer l\'emplacement de la réponse');
    }

    final promptSansCitations = _sansCitations(q.prompt);
    // Le trou cite le verset : le « tu » du texte n'est pas celui du joueur.
    if (q.type != 'fill_fact' && _playerTu.hasMatch(promptSansCitations)) {
      flag('tutoiement dans l\'énoncé');
    }
    final first = normaliser(promptSansCitations).split(' ').first;
    if (_familiarImperatives.contains(first)) {
      flag('impératif familier « $first » (vouvoiement attendu)');
    }

    final answers = _reponsesVisibles(q);
    final shown = _passageMontre(q, verses, hideKnowledgePassage);
    for (final answer in answers) {
      if (answer.trim().isEmpty) continue;
      if (_contientReponse(q.prompt, answer)) {
        flag('la réponse « $answer » apparaît dans l\'énoncé');
      }
      if (shown != null && _contientReponse(shown, answer)) {
        flag('la réponse « $answer » apparaît dans le verset affiché');
      }
    }

    if (q.type == 'fill_fact') {
      final answer = answers.isEmpty ? '' : answers.first;
      _controlerTrou(
        flag: flag,
        answer: answer,
        verse: start,
        properNames: properNames,
        numbers: numbers,
      );
    }

    if (q.type == 'mcq' || q.type == 'fill_fact') {
      final choices = [
        for (final c in (q.payload['choices'] as List? ?? const []))
          c as String,
      ];
      final index = q.payload['answer'];
      if (choices.length == 4 && index is int && index >= 0 && index < 4) {
        _controlerDistracteurs(
          flag: flag,
          correct: choices[index],
          choices: choices,
          otherBookNames: otherBookNames,
        );
      }
    }

    final promptKey = q.prompt.trim();
    if (prompts.containsKey(promptKey)) {
      flag('énoncé en double de ${prompts[promptKey]}');
    } else {
      prompts[promptKey] = q.id;
    }
    final norm = normaliser(q.prompt);
    for (final entry in normalizedPrompts.entries) {
      if (_proche(norm, entry.key)) {
        flag('énoncé trop proche de ${entry.value}');
        break;
      }
    }
    normalizedPrompts.putIfAbsent(norm, () => q.id);
  }

  final fills = questions.where((q) => q.type == 'fill_fact').length;
  if (questions.isNotEmpty && fills / questions.length > 0.15 + 1e-9) {
    problems.add('fill_fact $fills/${questions.length} > 15 %');
  }
  return problems;
}

List<String> _reponsesVisibles(PreparedQuestion q) {
  switch (q.type) {
    case 'mcq':
    case 'fill_fact':
      final choices = [
        for (final c in (q.payload['choices'] as List? ?? const []))
          c as String,
      ];
      final index = q.payload['answer'];
      if (index is int && index >= 0 && index < choices.length) {
        return [choices[index]];
      }
      return const [];
    case 'true_false':
      return const [];
    case 'match_pairs':
      return [
        for (final p in (q.payload['pairs'] as List? ?? const []))
          '${(p as Map)['right']}',
      ];
    case 'order_events':
      return const [];
    default:
      return const [];
  }
}

String? _passageMontre(
  PreparedQuestion q,
  Map<String, BankVerseInfo> verses,
  bool hideKnowledgePassage,
) {
  if (q.type == 'order_events') return null;
  if (hideKnowledgePassage &&
      (q.type == 'mcq' || q.type == 'true_false' || q.type == 'match_pairs')) {
    return (q.passageHint ?? '').trim().isEmpty ? null : q.passageHint;
  }
  if (q.type == 'fill_fact') {
    final verse = verses[q.supportVerseId];
    if (verse == null) return q.passageHint;
    final answers = _reponsesVisibles(q);
    if (answers.isEmpty) return verse.text;
    final answer = answers.first;
    final idx = verse.text.indexOf(answer);
    if (idx < 0) return verse.text;
    return verse.text.replaceFirst(answer, '____');
  }
  final verse = verses[q.supportVerseId];
  return verse?.text ?? q.passageHint;
}

void _controlerTrou({
  required void Function(String) flag,
  required String answer,
  required BankVerseInfo? verse,
  required Set<String> properNames,
  required Set<String> numbers,
}) {
  final norm = normaliser(answer);
  if (norm.isEmpty) {
    flag('trou sans réponse');
    return;
  }
  if (_divineTitles.contains(norm)) {
    flag('trou sur un titre divin « $answer »');
  }
  final tokens = [
    for (final t in norm.split(RegExp(r'[^a-z0-9]+')))
      if (t.isNotEmpty) t,
  ];
  const extraNumberWords = {'un', 'une', 'deux'};
  final isNumber =
      numbers.contains(norm) ||
      (tokens.isNotEmpty &&
          tokens.any(numbers.contains) &&
          tokens.every(
            (t) => numbers.contains(t) || extraNumberWords.contains(t),
          )) ||
      RegExp(r'^\d+$').hasMatch(answer.trim());
  final isName =
      properNames.contains(norm) ||
      (answer.isNotEmpty &&
          answer[0] == answer[0].toUpperCase() &&
          answer[0] != answer[0].toLowerCase() &&
          !isNumber);
  if (!isNumber && !isName) {
    flag('trou hors nom/nombre (D26) : « $answer »');
  }
  if (answer.isNotEmpty &&
      answer[0] == answer[0].toLowerCase() &&
      answer[0] != answer[0].toUpperCase() &&
      !isNumber &&
      !properNames.contains(norm)) {
    flag('trou sur un mot en minuscule non nom : « $answer »');
  }
  if (verse != null && !verse.text.contains(answer)) {
    flag('réponse du trou absente du verset (D24) : « $answer »');
  }
}

void _controlerDistracteurs({
  required void Function(String) flag,
  required String correct,
  required List<String> choices,
  required Set<String> otherBookNames,
}) {
  final correctKind = _kind(correct);
  for (final choice in choices) {
    if (choice == correct) continue;
    final choiceKind = _kind(choice);
    final short =
        correct.trim().split(RegExp(r'\s+')).length <= 3 &&
        choice.trim().split(RegExp(r'\s+')).length <= 3;
    if (short &&
        choiceKind != correctKind &&
        correctKind != _ChoiceKind.phrase &&
        choiceKind != _ChoiceKind.phrase) {
      flag('distracteurs de type différent : « $correct » / « $choice »');
    }
    final norm = normaliser(choice);
    if (otherBookNames.contains(norm)) {
      flag('distracteurs hors Marc : « $choice »');
    }
    if (normaliser(choice) == normaliser(correct)) {
      flag('distracteurs identique à la réponse');
    }
  }
}

enum _ChoiceKind { number, name, phrase, other }

_ChoiceKind _kind(String value) {
  final trimmed = value.trim();
  final normalized = normaliser(trimmed);
  if (RegExp(r'\d').hasMatch(trimmed) ||
      normalized.endsWith('ieme') ||
      normalized == 'cents' ||
      RegExp(
        r'\b(deux|trois|quatre|cinq|six|sept|huit|neuf|dix|onze|douze|treize|quatorze|quinze|seize|vingt|trente|quarante|cinquante|soixante|cent|mille)\b',
        caseSensitive: false,
      ).hasMatch(trimmed)) {
    return _ChoiceKind.number;
  }
  if (trimmed.length > 42 || trimmed.contains(' ')) {
    if (trimmed.split(' ').length >= 4) return _ChoiceKind.phrase;
  }
  if (trimmed.isNotEmpty &&
      trimmed[0] == trimmed[0].toUpperCase() &&
      trimmed[0] != trimmed[0].toLowerCase()) {
    return _ChoiceKind.name;
  }
  return _ChoiceKind.other;
}

bool _contientReponse(String haystack, String answer) {
  final a = answer.trim();
  if (a.length < 3) return false;
  if (haystack.contains(a)) return true;
  final hn = normaliser(haystack);
  final an = normaliser(a);
  if (an.length < 3) return false;
  return hn.contains(an);
}

String _sansCitations(String text) => text
    .replaceAll(RegExp(r'«[^»]*»'), ' ')
    .replaceAll(RegExp(r'"[^"]*"'), ' ');

bool _proche(String a, String b) {
  if (a == b) return true;
  if (a.length < 24 || b.length < 24) return false;
  final sa = a.split(' ').where((w) => w.length > 3).toSet();
  final sb = b.split(' ').where((w) => w.length > 3).toSet();
  if (sa.isEmpty || sb.isEmpty) return false;
  final inter = sa.intersection(sb).length;
  final union = sa.union(sb).length;
  return union > 0 && inter / union >= 0.82;
}
