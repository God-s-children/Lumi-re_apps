// Réponses types pour les tests de la session de série.
import 'package:domain/domain.dart';

/// La bonne réponse de [q].
UserAnswer bonneReponse(Question q) => switch (q.answerKey) {
  ChoiceAnswerKey(:final correctIndex) => UserAnswer.choice(
    choiceIndex: correctIndex,
  ),
  TypingAnswerKey(:final blanks) => UserAnswer.typing(
    blanks: [for (final b in blanks) b.acceptedForms.first],
  ),
  OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
    order: correctOrder,
  ),
  TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(value: isTrue),
  MatchingAnswerKey(:final correctRightIndices) => UserAnswer.matching(
    rightIndices: correctRightIndices,
  ),
};
