// D26 : dans une partie, l'hôte peut avoir une version plus récente.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/partie/question_partie.dart';

void main() {
  test('un patron inconnu se joue avec son mode de réponse', () {
    final q = questionDepuisPublique({
      'mode': 'choice',
      'patternId': 'patronFutur',
      'prompt': 'Comment finit ce verset ?',
      'choix': ['une fin', 'une autre fin'],
    }, index: 0);
    expect(q.prompt, 'Comment finit ce verset ?');
    expect((q.answerKey as ChoiceAnswerKey).choices, hasLength(2));
  });

  test('un patron connu reste le sien', () {
    final q = questionDepuisPublique({
      'mode': 'choice',
      'patternId': 'who',
    }, index: 0);
    expect(q.patternId, PatternId.who);
  });

  test('une association garde ses paires, sans la clé', () {
    final q = questionDepuisPublique({
      'mode': 'matching',
      'patternId': 'bankMatch',
      'prompt': 'Associez chaque geste.',
      'gauche': ['Vendeurs', 'Tables'],
      'droite': ['Il les renverse', 'Il les chasse'],
    }, index: 2);
    expect(q.patternId, PatternId.bankMatch);
    final cle = q.answerKey as MatchingAnswerKey;
    expect(cle.left, ['Vendeurs', 'Tables']);
    expect(cle.right, ['Il les renverse', 'Il les chasse']);
  });
}
