/// La réponse de l'utilisateur et son résultat (section 8, « Jeu »).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'answer.freezed.dart';
part 'answer.g.dart';

/// Le résultat d'une réponse : juste ou fausse, sans « partiel »
/// (décision D24). Une réponse à plusieurs trous n'est juste que si tous les
/// trous sont justes ; le détail par trou reste dans [ValidationResult].
@JsonEnum(fieldRename: FieldRename.snake)
enum AnswerStatus { correct, incorrect }

/// Ce que l'utilisateur a répondu, selon le mode de la question.
@Freezed(unionKey: 'mode', unionValueCase: FreezedUnionCase.snake)
sealed class UserAnswer with _$UserAnswer {
  /// L'indice du choix touché (0 pour A, 1 pour B…).
  const factory UserAnswer.choice({required int choiceIndex}) =
      ChoiceUserAnswer;

  /// Le texte tapé, un par trou, dans l'ordre des trous.
  const factory UserAnswer.typing({required List<String> blanks}) =
      TypingUserAnswer;

  /// Les indices des éléments affichés, dans l'ordre choisi par
  /// l'utilisateur.
  const factory UserAnswer.ordering({required List<int> order}) =
      OrderingUserAnswer;

  /// Vrai ou faux.
  const factory UserAnswer.trueFalse({required bool value}) =
      TrueFalseUserAnswer;

  /// Pour chaque entrée de gauche, l'indice choisi dans la liste de droite.
  const factory UserAnswer.matching({required List<int> rightIndices}) =
      MatchingUserAnswer;

  factory UserAnswer.fromJson(Map<String, dynamic> json) =>
      _$UserAnswerFromJson(json);
}

/// Le retour affiché après une réponse (VAL-07).
@freezed
abstract class ValidationResult with _$ValidationResult {
  const factory ValidationResult({
    required AnswerStatus status,

    /// La bonne réponse, telle qu'elle est affichée (par exemple « mer »).
    required String expectedAnswer,

    /// Pour une question à trous : juste ou faux, trou par trou.
    @Default(<bool>[]) List<bool> correctBlanks,

    /// Mots attendus qui manquent dans la saisie.
    @Default(<String>[]) List<String> missingWords,

    /// Mots en trop qui changent le sens (une négation, un autre nom).
    @Default(<String>[]) List<String> extraWords,

    /// Versets à afficher en entier avec leur référence, pour apprendre.
    required List<String> referenceVerseIds,
  }) = _ValidationResult;

  factory ValidationResult.fromJson(Map<String, dynamic> json) =>
      _$ValidationResultFromJson(json);
}
