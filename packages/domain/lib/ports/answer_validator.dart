import '../model/answer.dart';
import '../model/question.dart';

/// Le validateur des réponses (section 10, Dev B, LUM-060 à LUM-063).
///
/// Il ne relit pas le corpus : tout ce qu'il lui faut est dans la
/// [Question] (bonne réponse, formes acceptées, sévérité). Il est pur et
/// déterministe.
///
/// La réponse est juste ou fausse (décision D24) : une réponse à plusieurs
/// trous n'est juste que si tous les trous le sont. Un nom confondu ou une
/// négation inversée sont toujours faux (VAL-04, VAL-06).
abstract interface class AnswerValidator {
  /// Corrige [answer] ; lève une [ArgumentError] si son mode ne correspond
  /// pas à celui de [question].
  ValidationResult validate(Question question, UserAnswer answer);
}
