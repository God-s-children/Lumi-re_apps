/// La question : l'objet commun au générateur, au validateur, à
/// l'interface et aux encouragements (section 8, « Jeu »).
///
/// Règles de vérité (décision D24) :
/// - le passage affiché est le texte **exact** d'un verset de la Segond ;
///   seuls des mots entiers peuvent y être masqués, jamais modifiés ;
/// - une question a **une seule** bonne réponse, et elle est vérifiable dans
///   le texte ;
/// - la réponse est juste ou fausse, sans demi-mesure.
///
/// [questionProblems] (question_checks.dart) vérifie ces règles.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'question.freezed.dart';
part 'question.g.dart';

/// Les patrons de question (section 9, D26). Entre parenthèses, le nom de la
/// feuille de route.
@JsonEnum(fieldRename: FieldRename.snake)
enum PatternId {
  /// Verset à trou, réponse parmi des choix A, B, C, D… (`TROU_CHOIX`).
  fillBlankChoice,

  /// Verset à trou, réponse tapée (`TROU_LIBRE`).
  fillBlankTyped,

  /// « Dans quel chapitre se trouve ce verset ? » (`CHAPITRE`).
  chapter,

  /// « De quel épisode ce verset est-il tiré ? » (`EPISODE`, palier B).
  episode,

  /// Remettre des événements dans l'ordre du récit (`ORDRE`, palier B).
  order,

  /// « Qui a dit… ? », « Qui est désigné ici ? » (`QUI`, palier B).
  who,

  /// Vrai ou faux, sur une affirmation à propos d'un verset affiché tel quel
  /// (`VF`, palier B).
  trueFalse,

  /// Le début d'un verset, et sa vraie fin parmi celles d'autres versets
  /// (`SUITE`, D26).
  verseEnding,

  /// Le verset qui vient juste après celui affiché (`SUIVANT`, D26).
  nextVerse,

  /// « Lequel de ces personnages / lieux n'apparaît PAS… ? » (`INTRUS`).
  intruder,

  /// Banque préparée — QCM (`mcq`).
  bankMcq,

  /// Banque préparée — vrai/faux (`true_false`).
  bankTrueFalse,

  /// Banque préparée — paires (`match_pairs`).
  bankMatch,

  /// Banque préparée — ordre (`order_events`).
  bankOrder,

  /// Banque préparée — trou factuel (`fill_fact`).
  bankFillFact;

  /// Le mode de réponse de ce patron.
  AnswerMode get answerMode => switch (this) {
    fillBlankChoice ||
    chapter ||
    episode ||
    who ||
    verseEnding ||
    nextVerse ||
    intruder ||
    bankMcq ||
    bankFillFact => AnswerMode.choice,
    fillBlankTyped => AnswerMode.typing,
    order || bankOrder => AnswerMode.ordering,
    trueFalse || bankTrueFalse => AnswerMode.trueFalse,
    bankMatch => AnswerMode.matching,
  };

  /// Vrai si le passage contient des trous.
  bool get hasBlanks =>
      this == fillBlankChoice || this == fillBlankTyped || this == bankFillFact;

  /// Question issue de la banque préparée.
  bool get isPreparedBank =>
      this == bankMcq ||
      this == bankTrueFalse ||
      this == bankMatch ||
      this == bankOrder ||
      this == bankFillFact;
}

/// La façon de répondre, qui décide de l'écran de question.
@JsonEnum(fieldRename: FieldRename.snake)
enum AnswerMode {
  /// Un bouton par choix (A, B, C, D…).
  choice,

  /// Un champ de saisie par trou.
  typing,

  /// Une liste à remettre dans l'ordre (boutons monter et descendre,
  /// CLI-06).
  ordering,

  /// Deux boutons, Vrai et Faux.
  trueFalse,

  /// Associer des paires gauche / droite (`match_pairs`).
  matching,
}

/// Tolérance du validateur sur une réponse tapée (VAL-03). Elle ne change
/// que les fautes de frappe tolérées : un autre mot, un autre nom ou une
/// négation inversée sont toujours faux.
@JsonEnum(fieldRename: FieldRename.snake)
enum Severity { lenient, normal, strict }

/// Un morceau du passage affiché : du texte exact du verset, ou un trou.
@Freezed(unionKey: 'kind', unionValueCase: FreezedUnionCase.snake)
sealed class PassageSegment with _$PassageSegment {
  /// Texte exact du verset, sans aucune modification.
  const factory PassageSegment.text(String text) = TextSegment;

  /// Un trou ; [blankIndex] commence à 0, dans l'ordre de lecture.
  const factory PassageSegment.blank(int blankIndex) = BlankSegment;

  factory PassageSegment.fromJson(Map<String, dynamic> json) =>
      _$PassageSegmentFromJson(json);
}

/// Un choix proposé (A, B, C, D…).
@freezed
abstract class Choice with _$Choice {
  const Choice._();

  const factory Choice({
    /// Le texte du choix ; pour un verset à plusieurs trous, un texte par
    /// trou, dans l'ordre des trous.
    required List<String> parts,
  }) = _Choice;

  factory Choice.fromJson(Map<String, dynamic> json) => _$ChoiceFromJson(json);

  /// Le texte affiché sur le bouton.
  String get label => parts.join(' … ');
}

/// Un trou à remplir en tapant la réponse.
@freezed
abstract class Blank with _$Blank {
  const factory Blank({
    /// Les formes acceptées. La première est **exactement** le texte masqué
    /// du verset ; les suivantes sont des variantes du lexique (par exemple
    /// une autre graphie d'un nom propre, VAL-04).
    required List<String> acceptedForms,
  }) = _Blank;

  factory Blank.fromJson(Map<String, dynamic> json) => _$BlankFromJson(json);
}

/// La bonne réponse d'une question, selon son mode.
@Freezed(unionKey: 'mode', unionValueCase: FreezedUnionCase.snake)
sealed class AnswerKey with _$AnswerKey {
  const AnswerKey._();

  /// Les choix, dans l'ordre d'affichage (A, B, C, D…), et l'indice du seul
  /// choix juste.
  const factory AnswerKey.choice({
    required List<Choice> choices,
    required int correctIndex,
  }) = ChoiceAnswerKey;

  /// Un trou par élément de [blanks], dans l'ordre des trous du passage.
  const factory AnswerKey.typing({
    required List<Blank> blanks,
    required Severity severity,
  }) = TypingAnswerKey;

  /// Les éléments dans l'ordre d'affichage (mélangés), et
  /// [correctOrder] : les indices de [items] dans l'ordre du récit.
  const factory AnswerKey.ordering({
    required List<String> items,
    required List<int> correctOrder,
  }) = OrderingAnswerKey;

  /// Vrai si l'affirmation de la question est vraie.
  const factory AnswerKey.trueFalse({required bool isTrue}) =
      TrueFalseAnswerKey;

  /// Paires à associer : [left] fixe, [right] dans l'ordre d'affichage
  /// (mélangé), [correctRightIndices]`[i]` = indice dans [right] qui
  /// correspond à [left]`[i]`.
  const factory AnswerKey.matching({
    required List<String> left,
    required List<String> right,
    required List<int> correctRightIndices,
  }) = MatchingAnswerKey;

  factory AnswerKey.fromJson(Map<String, dynamic> json) =>
      _$AnswerKeyFromJson(json);

  /// Le mode de réponse correspondant.
  AnswerMode get mode => switch (this) {
    ChoiceAnswerKey() => AnswerMode.choice,
    TypingAnswerKey() => AnswerMode.typing,
    OrderingAnswerKey() => AnswerMode.ordering,
    TrueFalseAnswerKey() => AnswerMode.trueFalse,
    MatchingAnswerKey() => AnswerMode.matching,
  };
}

/// Une question, entièrement déterminée : la rejouer après un arrêt de
/// l'application redonne exactement la même (PROG-10).
@freezed
abstract class Question with _$Question {
  const Question._();

  const factory Question({
    /// Empreinte de la question (GEN-03) : voir [questionFingerprint].
    required String fingerprint,
    required PatternId patternId,

    /// Ligne de la grille des niveaux, de 1 à 10 (section 9).
    required int gridRow,

    /// L'énoncé, par exemple « Complétez le verset. ».
    required String prompt,

    /// Le verset affiché, découpé en texte exact et en trous. Vide pour le
    /// patron `order` ; seulement le début du verset pour `verseEnding`.
    @Default(<PassageSegment>[]) List<PassageSegment> passage,

    /// Le verset dont vient [passage] ; `null` pour le patron `order`.
    String? passageVerseId,

    /// Versets voisins affichés pour le contexte (GEN-07). Ils ne deviennent
    /// pas « vus ». Pour `order`, les versets clés d'un autre niveau : ils
    /// donneraient l'ordre, l'écran ne les montre pas.
    @Default(<String>[]) List<String> contextVerseIds,

    /// Versets sur lesquels porte la question : ils deviennent « vus » à la
    /// réponse (PROG-02), et ils sont affichés en entier, avec leur
    /// référence, après la réponse.
    required List<String> supportVerseIds,
    required AnswerKey answerKey,

    /// Graine de la question, dérivée de celle de la série (GEN-02).
    required int seed,
    required String generatorVersion,
    required String corpusVersion,

    /// Explication courte après la réponse (banque préparée) ; absente pour
    /// les patrons générés à la volée.
    String? explanation,
  }) = _Question;

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);

  /// Le mode de réponse : choix, saisie, remise en ordre ou vrai/faux.
  AnswerMode get answerMode => answerKey.mode;

  /// Nombre de trous du passage.
  int get blankCount => passage.whereType<BlankSegment>().length;
}

/// L'empreinte d'une question (GEN-03) : SHA-256, tronqué à 128 bits, en
/// 32 caractères hexadécimaux.
///
/// Elle dépend de la version du générateur, du patron, des versets supports
/// (triés), de l'énoncé, du passage et de la **bonne réponse**. Elle ne
/// dépend **ni des mauvais choix ni de l'ordre d'affichage** : la même
/// question avec d'autres distracteurs reste la même question, et n'est donc
/// pas reposée en révision (GEN-09).
String questionFingerprint({
  required String generatorVersion,
  required PatternId patternId,
  required List<String> supportVerseIds,
  required String prompt,
  required List<PassageSegment> passage,
  required AnswerKey answerKey,
}) {
  final Object answer = switch (answerKey) {
    ChoiceAnswerKey(:final choices, :final correctIndex) =>
      choices[correctIndex].parts,
    TypingAnswerKey(:final blanks, :final severity) => {
      'blanks': [for (final b in blanks) b.acceptedForms],
      'severity': severity.name,
    },
    OrderingAnswerKey(:final items, :final correctOrder) => [
      for (final i in correctOrder) items[i],
    ],
    TrueFalseAnswerKey(:final isTrue) => isTrue,
    MatchingAnswerKey(:final left, :final right, :final correctRightIndices) =>
      {
        'pairs': [
          for (var i = 0; i < left.length; i++)
            [left[i], right[correctRightIndices[i]]],
        ],
      },
  };
  final canonical = jsonEncode({
    'generator_version': generatorVersion,
    'pattern_id': patternId.name,
    'support_verse_ids': [...supportVerseIds]..sort(),
    'prompt': prompt,
    'passage': [for (final s in passage) s.toJson()],
    'answer': answer,
  });
  final hash = sha256.convert(utf8.encode(canonical)).bytes.sublist(0, 16);
  return [for (final b in hash) b.toRadixString(16).padLeft(2, '0')].join();
}
