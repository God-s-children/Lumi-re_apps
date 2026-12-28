/// Le validateur des réponses (LUM-063, VAL-05 à 07), sur les briques de
/// LUM-060 (saisie), LUM-061 (distance) et LUM-062 (noms propres).
library;

import '../model/answer.dart';
import '../model/question.dart';
import '../ports/answer_validator.dart';
import 'distance.dart';
import 'proper_names.dart';
import 'typed_input.dart';

/// [AnswerValidator] par comparaison lexicale (section 10).
///
/// - Choix, remise en ordre, vrai ou faux : simple comparaison.
/// - Saisie : chaque trou est évalué séparément ; la réponse n'est juste
///   que si tous les trous le sont (D24). L'ordre des mots d'un trou est
///   ignoré en sévérité souple, exigé en normale et stricte.
/// - Garde-fous, à toutes les sévérités : une négation ajoutée ou absente,
///   ou un nom propre en trop, rendent le trou faux.
class LexicalAnswerValidator implements AnswerValidator {
  const LexicalAnswerValidator(this.properNames);

  /// Le lexique des noms propres du corpus (VAL-04).
  final ProperNameLexicon properNames;

  @override
  ValidationResult validate(Question question, UserAnswer answer) {
    final references = question.supportVerseIds;
    switch ((question.answerKey, answer)) {
      case (
        ChoiceAnswerKey(:final choices, :final correctIndex),
        ChoiceUserAnswer(:final choiceIndex),
      ):
        final ok = choiceIndex == correctIndex;
        return ValidationResult(
          status: _status(ok),
          expectedAnswer: choices[correctIndex].label,
          correctBlanks: List.filled(question.blankCount, ok),
          referenceVerseIds: references,
        );
      case (
        OrderingAnswerKey(:final items, :final correctOrder),
        OrderingUserAnswer(:final order),
      ):
        return ValidationResult(
          status: _status(_sameList(order, correctOrder)),
          expectedAnswer: [for (final i in correctOrder) items[i]].join(' → '),
          referenceVerseIds: references,
        );
      case (
        TrueFalseAnswerKey(:final isTrue),
        TrueFalseUserAnswer(:final value),
      ):
        return ValidationResult(
          status: _status(value == isTrue),
          expectedAnswer: isTrue ? 'Vrai' : 'Faux',
          referenceVerseIds: references,
        );
      case (
        TypingAnswerKey(:final blanks, :final severity),
        TypingUserAnswer(blanks: final typed),
      ):
        final results = [
          for (var i = 0; i < blanks.length; i++)
            evaluateBlank(
              i < typed.length ? typed[i] : '',
              blanks[i].acceptedForms,
              severity,
            ),
        ];
        return ValidationResult(
          status: _status(results.every((r) => r.correct)),
          expectedAnswer: [for (final b in blanks) b.acceptedForms.first]
              .join(' … '),
          correctBlanks: [for (final r in results) r.correct],
          missingWords: _distinct([for (final r in results) ...r.missing]),
          extraWords: _distinct([for (final r in results) ...r.extra]),
          referenceVerseIds: references,
        );
      case (
        MatchingAnswerKey(
          :final left,
          :final right,
          :final correctRightIndices,
        ),
        MatchingUserAnswer(:final rightIndices),
      ):
        final ok = _sameList(rightIndices, correctRightIndices);
        return ValidationResult(
          status: _status(ok),
          expectedAnswer: [
            for (var i = 0; i < left.length; i++)
              '${left[i]} ↔ ${right[correctRightIndices[i]]}',
          ].join(' ; '),
          referenceVerseIds: references,
        );
      default:
        throw ArgumentError(
          'réponse ${answer.runtimeType} pour une question en mode '
          '${question.answerMode.name}',
        );
    }
  }

  /// Évalue la saisie [typed] d'un trou contre ses [acceptedForms] : juste
  /// si l'une des formes correspond. Sinon, le retour décrit l'écart avec
  /// la première forme (le texte du verset).
  BlankResult evaluateBlank(
    String typed,
    List<String> acceptedForms,
    Severity severity,
  ) {
    final input = TypedInput(typed);
    BlankResult? first;
    for (final form in acceptedForms) {
      final r = _compare(input, TypedInput(form), severity);
      if (r.correct) return r;
      first ??= r;
    }
    return first ?? const BlankResult(correct: false);
  }

  BlankResult _compare(
    TypedInput input,
    TypedInput expected,
    Severity severity,
  ) {
    final typedWords = input.meaningfulWords;
    final expectedWords = expected.meaningfulWords;
    // Un trou fait uniquement de mots vides : le texte entier, sans faute.
    if (expectedWords.isEmpty) {
      String joined(TypedInput t) => t.words.map((w) => w.normalized).join(' ');
      final ok = joined(input) == joined(expected);
      return BlankResult(
        correct: ok,
        missing: ok ? const [] : [expected.original.trim()],
      );
    }

    // Appariement sans ordre : chaque mot attendu prend le premier mot saisi
    // libre qui lui correspond, en préférant une correspondance exacte. On
    // garde les positions, pour vérifier l'ordre ensuite.
    final free = [for (var i = 0; i < typedWords.length; i++) i];
    final matchedPositions = <int>[];
    final missing = <InputWord>[];
    for (final e in expectedWords) {
      int? found;
      for (final i in free) {
        if (_memeMot(typedWords[i], e)) {
          found = i;
          break;
        }
      }
      found ??= free
          .where((i) => _matches(typedWords[i], e, severity))
          .firstOrNull;
      if (found == null) {
        missing.add(e);
      } else {
        free.remove(found);
        matchedPositions.add(found);
      }
    }
    final extra = [for (final i in free) typedWords[i]];

    // Garde-fous (VAL-06), à toutes les sévérités.
    final negationMismatch = !_sameSet(input.negations, expected.negations);
    final extraProperName = extra.any(
      (w) => properNames.isProperName(w.normalized),
    );

    // Ordre des mots (VAL-05) : ignoré en souple, exigé sinon.
    final inOrder =
        severity == Severity.lenient ||
        _sameList(matchedPositions, [...matchedPositions]..sort());

    return BlankResult(
      correct:
          missing.isEmpty &&
          extra.isEmpty &&
          !negationMismatch &&
          !extraProperName &&
          inOrder,
      missing: [for (final w in missing) w.display],
      // Les mots en trop (VAL-07) : tous des mots porteurs de sens, dont
      // les négations et les noms propres.
      extra: [for (final w in extra) w.display],
      negationMismatch: negationMismatch,
      wrongOrder: !inOrder,
    );
  }

  /// Un mot saisi correspond à un mot attendu : règles des noms propres
  /// (LUM-062) si c'est un nom propre, sinon fautes tolérées (LUM-061).
  bool _matches(InputWord typed, InputWord expected, Severity severity) {
    if (properNames.isProperName(expected.normalized)) {
      return properNames.accepts(typed.display, [expected.display]);
    }
    return isWithinTolerance(typed.normalized, expected.normalized, severity);
  }

  /// Correspondance exacte après normalisation. Un nom propre passe quand
  /// même par le lexique : Saul et Saül ont la même forme sans accents.
  bool _memeMot(InputWord typed, InputWord expected) {
    if (typed.normalized != expected.normalized) return false;
    if (!properNames.isProperName(expected.normalized)) return true;
    return properNames.accepts(typed.display, [expected.display]);
  }
}

/// Le résultat d'un trou.
class BlankResult {
  const BlankResult({
    required this.correct,
    this.missing = const [],
    this.extra = const [],
    this.negationMismatch = false,
    this.wrongOrder = false,
  });

  final bool correct;

  /// Mots attendus absents de la saisie (forme du verset).
  final List<String> missing;

  /// Mots saisis en trop (forme tapée).
  final List<String> extra;

  /// Une négation a été ajoutée ou oubliée.
  final bool negationMismatch;

  /// Les bons mots, mais dans le désordre (sévérité normale ou stricte).
  final bool wrongOrder;
}

AnswerStatus _status(bool ok) =>
    ok ? AnswerStatus.correct : AnswerStatus.incorrect;

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameSet<T>(Set<T> a, Set<T> b) =>
    a.length == b.length && a.containsAll(b);

List<String> _distinct(List<String> words) => {...words}.toList();
