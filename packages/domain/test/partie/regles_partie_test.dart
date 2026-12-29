import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../series/discovery_fixture.dart';

/// Règles pures de la partie entre joueurs (LUM-150). Les salons et la
/// partie en direct (LUM-151, LUM-152) auront leurs propres tests côté
/// serveur.
void main() {
  test('un message tient sur une ligne, et sans rien de visible il est vide '
      '(LUM-153)', () {
    expect(nettoyerMessage('  Bonjour\n\tà tous !  '), 'Bonjour à tous !');
    expect(nettoyerMessage('🙏🏾'), '🙏🏾');
    expect(nettoyerMessage(' \n\u200b\u00a0 '), '');
    // Un nom écrit à l'envers pour se faire passer pour un autre.
    expect(nettoyerMessage('a\u202eb\u2066c'), 'abc');
  });

  final validateur = LexicalAnswerValidator(ProperNameLexicon(const []));

  Question choix(int rang) => Question(
    fingerprint: 'fp-$rang',
    patternId: PatternId.fillBlankChoice,
    gridRow: 1,
    prompt: 'Question $rang',
    passage: const [PassageSegment.text('Au commencement.')],
    supportVerseIds: const ['Mark.1.1'],
    answerKey: const AnswerKey.choice(
      choices: [
        Choice(parts: ['foi']),
        Choice(parts: ['loi']),
      ],
      correctIndex: 0,
    ),
    seed: rang,
    generatorVersion: '3',
    corpusVersion: '0',
  );

  test('2, 3 et 4 places sont acceptées, 1 et 5 sont refusées', () {
    expect(placesAcceptees(2), isTrue);
    expect(placesAcceptees(3), isTrue);
    expect(placesAcceptees(4), isTrue);
    expect(placesAcceptees(1), isFalse);
    expect(placesAcceptees(5), isFalse);
  });

  test('une bonne réponse vaut 1, une mauvaise et le silence valent 0', () {
    final question = choix(0);
    expect(
      pointsReponse(
        validateur: validateur,
        question: question,
        reponse: const UserAnswer.choice(choiceIndex: 0),
      ),
      1,
    );
    expect(
      pointsReponse(
        validateur: validateur,
        question: question,
        reponse: const UserAnswer.choice(choiceIndex: 1),
      ),
      0,
    );
    expect(
      pointsReponse(validateur: validateur, question: question, reponse: null),
      0,
    );
    expect(pointsDe(null), 0);
  });

  test('le temps imparti dépend du patron', () {
    for (final patron in [
      PatternId.fillBlankChoice,
      PatternId.chapter,
      PatternId.episode,
      PatternId.who,
      PatternId.trueFalse,
    ]) {
      expect(
        tempsImparti(patron),
        const Duration(seconds: 20),
        reason: '$patron',
      );
    }
    expect(tempsImparti(PatternId.order), const Duration(seconds: 30));
    expect(tempsImparti(PatternId.fillBlankTyped), const Duration(seconds: 45));
  });

  test('égalité ou un seul gagnant', () {
    final egalite = classement(const [
      (compteId: 'a', nom: 'Anne', score: 2),
      (compteId: 'b', nom: 'Paul', score: 2),
    ]);
    expect(egalite.libelle, 'Égalité');
    expect(egalite.gagnantIds, ['a', 'b']);
    expect(egalite.phrase, 'Égalité : Anne, Paul');

    final unique = classement(const [
      (compteId: 'b', nom: 'Paul', score: 1),
      (compteId: 'a', nom: 'Anne', score: 3),
    ]);
    expect(unique.libelle, 'Gagnant');
    expect(unique.gagnantIds, ['a']);
    expect(unique.lignes.first.nom, 'Anne');
    expect(unique.lignes.last.rang, 2);
  });

  test('un joueur sans nouvelle depuis 60 s est absent', () {
    final vu = DateTime.utc(2026, 12, 14, 10);
    expect(estAbsent(vu, vu.add(const Duration(seconds: 59))), isFalse);
    expect(estAbsent(vu, vu.add(delaiAbsence)), isTrue);
  });

  test('le code a 6 caractères de l\'alphabet prévu, sans doublon', () {
    final code = codeDepuisTirage(42, {});
    expect(code, hasLength(6));
    for (final lettre in code.split('')) {
      expect(alphabetCode.contains(lettre), isTrue);
    }
    expect(codeDepuisTirage(42, {}), code);
    expect(codeDepuisTirage(42, {code}), isNot(code));
    expect(normaliserCode(' ab c2 '), 'ABC2');
  });

  test('une série de partie a 10 questions stables pour une graine', () async {
    final corpus = discoveryCorpus(gridRow: 1, verseCount: 20);
    final generateur = DiscoverySeriesGenerator(corpus);
    final premiere = await serieDePartie(
      generateur: generateur,
      livre: 'Demo',
      niveau: 1,
      graine: 7,
    );
    final seconde = await serieDePartie(
      generateur: generateur,
      livre: 'Demo',
      niveau: 1,
      graine: 7,
    );
    expect(premiere, isNotNull);
    expect(premiere, hasLength(questionsParPartie));
    expect(
      [for (final question in premiere!) question.fingerprint],
      [for (final question in seconde!) question.fingerprint],
    );
    final tropCourt = discoveryCorpus(gridRow: 1, verseCount: 5, levelCount: 1);
    expect(
      await serieDePartie(
        generateur: DiscoverySeriesGenerator(tropCourt),
        livre: 'Demo',
        niveau: 1,
        graine: 1,
      ),
      isNull,
    );
  });

  test('la question publique ne contient aucune clé de réponse', () {
    final publique = questionPublique(choix(0));
    expect(clesInterditesPresentes(publique), isEmpty);
    expect(publique['choix'], ['foi', 'loi']);

    Question avec(PatternId patron, AnswerKey cle) => Question(
      fingerprint: patron.name,
      patternId: patron,
      gridRow: 1,
      prompt: 'Énoncé',
      passage: const [PassageSegment.blank(0)],
      supportVerseIds: const ['Mark.1.1'],
      answerKey: cle,
      seed: 1,
      generatorVersion: '3',
      corpusVersion: '0',
    );

    final saisie = questionPublique(
      avec(
        PatternId.fillBlankTyped,
        const AnswerKey.typing(
          blanks: [
            Blank(acceptedForms: ['commencement']),
          ],
          severity: Severity.normal,
        ),
      ),
    );
    expect(clesInterditesPresentes(saisie), isEmpty);
    expect(saisie['trous'], 1);

    final ordre = questionPublique(
      avec(
        PatternId.order,
        const AnswerKey.ordering(items: ['b', 'a'], correctOrder: [1, 0]),
      ),
    );
    expect(clesInterditesPresentes(ordre), isEmpty);
    expect(ordre['elements'], ['b', 'a']);

    final vf = questionPublique(
      avec(PatternId.trueFalse, const AnswerKey.trueFalse(isTrue: true)),
    );
    expect(clesInterditesPresentes(vf), isEmpty);

    final paires = questionPublique(
      avec(
        PatternId.bankMatch,
        const AnswerKey.matching(
          left: ['Vendeurs', 'Tables'],
          right: ['Il les renverse', 'Il les chasse'],
          correctRightIndices: [1, 0],
        ),
      ),
    );
    expect(clesInterditesPresentes(paires), isEmpty);
    expect(paires['mode'], 'matching');
    expect(paires['gauche'], ['Vendeurs', 'Tables']);
    expect(paires['droite'], ['Il les renverse', 'Il les chasse']);
    expect('$paires', isNot(contains('correctRightIndices')));

    // « Quel chapitre ? » : aucun identifiant de verset, il contient le
    // numéro du chapitre.
    final chapitre = questionPublique(
      const Question(
        fingerprint: 'chapitre',
        patternId: PatternId.chapter,
        gridRow: 1,
        prompt: 'Dans quel chapitre se trouve ce verset ?',
        passage: [PassageSegment.text('Le texte du verset.')],
        passageVerseId: 'Mark.5.3',
        contextVerseIds: ['Mark.5.2'],
        supportVerseIds: ['Mark.5.3'],
        answerKey: AnswerKey.choice(
          choices: [
            Choice(parts: ['Chapitre 5']),
            Choice(parts: ['Chapitre 7']),
          ],
          correctIndex: 0,
        ),
        seed: 1,
        generatorVersion: '3',
        corpusVersion: '0',
      ),
    );
    expect(clesInterditesPresentes(chapitre), isEmpty);
    expect('$chapitre', isNot(contains('Mark.5')));

    // La graine, l'empreinte et les versets de l'ordre redonnent la clé.
    for (final cle in ['seed', 'fingerprint', 'supportVerseIds']) {
      expect(ordre, isNot(contains(cle)));
    }

    // Le contrôle trouve bien une clé cachée en profondeur.
    expect(
      clesInterditesPresentes({
        'a': [
          {'correctIndex': 0},
        ],
      }),
      ['correctIndex'],
    );
  });
}
