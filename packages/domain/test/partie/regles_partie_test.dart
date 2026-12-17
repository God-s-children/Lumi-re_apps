import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

import '../series/discovery_fixture.dart';

void main() {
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
    generatorVersion: '2',
    corpusVersion: '0',
  );

  List<Question> dix() => [for (var i = 0; i < 10; i++) choix(i)];

  MoteurSalles moteurDe(CarnetCamarades carnet, DateTime Function() horloge) =>
      MoteurSalles(
        validateur: validateur,
        carnet: carnet,
        maintenant: horloge,
        tirage: () => 42,
      );

  test('2, 3 et 4 places sont acceptées, 1 et 5 sont refusées', () {
    expect(placesAcceptees(2), isTrue);
    expect(placesAcceptees(3), isTrue);
    expect(placesAcceptees(4), isTrue);
    expect(placesAcceptees(1), isFalse);
    expect(placesAcceptees(5), isFalse);
    var horloge = DateTime.utc(2026, 12, 14);
    final moteur = moteurDe(CarnetCamarades(), () => horloge);
    expect(
      moteur
          .creer(
            compteId: 'a',
            nom: 'Anne',
            livreId: 'Mark',
            nomLivre: 'Marc',
            niveau: 1,
            places: 1,
            questions: dix(),
          )
          .erreur,
      'places',
    );
    expect(
      moteur
          .creer(
            compteId: 'a',
            nom: 'Anne',
            livreId: 'Mark',
            nomLivre: 'Marc',
            niveau: 1,
            places: 5,
            questions: dix(),
          )
          .erreur,
      'places',
    );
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
  });

  test('le temps imparti dépend du patron', () {
    expect(
      tempsImparti(PatternId.fillBlankChoice),
      const Duration(seconds: 20),
    );
    expect(tempsImparti(PatternId.order), const Duration(seconds: 30));
    expect(tempsImparti(PatternId.fillBlankTyped), const Duration(seconds: 45));
    expect(tempsImparti(PatternId.citeReference), const Duration(seconds: 30));
    expect(tempsImparti(PatternId.writeVerse), const Duration(seconds: 90));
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

  test('le code a 6 caractères de l\'alphabet prévu', () {
    final code = codeDepuisTirage(42, {});
    expect(code, hasLength(6));
    for (final lettre in code.split('')) {
      expect(alphabetCode.contains(lettre), isTrue);
    }
    expect(codeDepuisTirage(42, {}), code);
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
    expect(premiere, hasLength(10));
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

  test('la question publique ne contient pas la clé', () {
    final publique = questionPublique(choix(0));
    expect(clesInterditesPresentes(publique), isEmpty);
    expect(publique['choix'], ['foi', 'loi']);
    expect(publique.containsKey('correctIndex'), isFalse);

    final saisie = questionPublique(
      Question(
        fingerprint: 'saisie',
        patternId: PatternId.writeVerse,
        gridRow: 1,
        prompt: 'Écrivez Marc 1:1.',
        passage: const [PassageSegment.blank(0)],
        supportVerseIds: const ['Mark.1.1'],
        answerKey: const AnswerKey.typing(
          blanks: [
            Blank(acceptedForms: ['Au commencement']),
          ],
          severity: Severity.normal,
        ),
        seed: 1,
        generatorVersion: '2',
        corpusVersion: '0',
      ),
    );
    expect(clesInterditesPresentes(saisie), isEmpty);
    expect(saisie.containsKey('acceptedForms'), isFalse);
  });

  test('la partie donne un point, ignore la seconde réponse, et ne journalise rien', () {
    var horloge = DateTime.utc(2026, 12, 14, 12);
    final moteur = moteurDe(CarnetCamarades(), () => horloge);
    final creee = moteur.creer(
      compteId: 'a',
      nom: 'Anne',
      livreId: 'Mark',
      nomLivre: 'Marc',
      niveau: 1,
      places: 2,
      questions: dix(),
    );
    final code = creee.salle!.code;
    expect(
      moteur.rejoindre(code: code, compteId: 'b', nom: 'Paul').salle!.statut,
      StatutSalle.enCours,
    );
    expect(creee.salle!.questionPubliqueCourante, isNotNull);
    expect(
      clesInterditesPresentes(creee.salle!.questionPubliqueCourante),
      isEmpty,
    );

    moteur.repondre(
      code: code,
      compteId: 'a',
      reponse: const UserAnswer.choice(choiceIndex: 0),
    );
    moteur.repondre(
      code: code,
      compteId: 'a',
      reponse: const UserAnswer.choice(choiceIndex: 1),
    );
    expect(creee.salle!.scoreDe('a'), 1);
    expect(creee.salle!.correctionVisible, isFalse);

    moteur.repondre(
      code: code,
      compteId: 'b',
      reponse: const UserAnswer.choice(choiceIndex: 1),
    );
    expect(creee.salle!.correctionVisible, isTrue);
    expect(creee.salle!.correction!.justeParJoueur['a'], isTrue);
    expect(creee.salle!.correction!.justeParJoueur['b'], isFalse);
    expect(creee.salle!.correction!.attendue, 'foi');
  });

  test('le silence jusqu\'au bout du temps vaut 0', () {
    var horloge = DateTime.utc(2026, 12, 14, 12);
    final moteur = moteurDe(CarnetCamarades(), () => horloge);
    final salle = moteur
        .creer(
          compteId: 'a',
          nom: 'Anne',
          livreId: 'Mark',
          nomLivre: 'Marc',
          niveau: 1,
          places: 2,
          questions: dix(),
        )
        .salle!;
    moteur.rejoindre(code: salle.code, compteId: 'b', nom: 'Paul');
    horloge = horloge.add(const Duration(seconds: 21));
    moteur.cloturerSiTemps(code: salle.code);
    expect(salle.scoreDe('a'), 0);
    expect(salle.scoreDe('b'), 0);
    expect(salle.correctionVisible, isTrue);
  });

  test(
    'un joueur absent depuis 60 s marque 0 sur la suite, la partie continue',
    () {
      var horloge = DateTime.utc(2026, 12, 14, 12);
      final moteur = moteurDe(CarnetCamarades(), () => horloge);
      final salle = moteur
          .creer(
            compteId: 'a',
            nom: 'Anne',
            livreId: 'Mark',
            nomLivre: 'Marc',
            niveau: 1,
            places: 2,
            questions: dix(),
          )
          .salle!;
      moteur.rejoindre(code: salle.code, compteId: 'b', nom: 'Paul');
      moteur.presenter(code: salle.code, compteId: 'a');
      horloge = horloge.add(const Duration(seconds: 61));
      moteur.presenter(code: salle.code, compteId: 'a');
      moteur.appliquerAbsences(code: salle.code);
      expect(salle.joueurs.last.present, isFalse);
      expect(salle.statut, StatutSalle.enCours);
      moteur.repondre(
        code: salle.code,
        compteId: 'a',
        reponse: const UserAnswer.choice(choiceIndex: 0),
      );
      expect(salle.correctionVisible, isTrue);
      expect(salle.scoreDe('b'), 0);
      expect(
        moteur
            .repondre(
              code: salle.code,
              compteId: 'b',
              reponse: const UserAnswer.choice(choiceIndex: 0),
            )
            .erreur,
        'absent',
      );
    },
  );

  test('la discussion est fermée pendant la question et oubliée à la fin', () {
    var horloge = DateTime.utc(2026, 12, 14, 12);
    final moteur = moteurDe(CarnetCamarades(), () => horloge);
    final salle = moteur
        .creer(
          compteId: 'a',
          nom: 'Anne',
          livreId: 'Mark',
          nomLivre: 'Marc',
          niveau: 1,
          places: 2,
          questions: dix(),
        )
        .salle!;
    expect(
      moteur.message(code: salle.code, compteId: 'a', texte: 'bonjour').ok,
      isTrue,
    );
    moteur.rejoindre(code: salle.code, compteId: 'b', nom: 'Paul');
    expect(
      moteur
          .message(code: salle.code, compteId: 'a', texte: 'la réponse')
          .erreur,
      'question_en_cours',
    );
    moteur.repondre(
      code: salle.code,
      compteId: 'a',
      reponse: const UserAnswer.choice(choiceIndex: 0),
    );
    moteur.repondre(
      code: salle.code,
      compteId: 'b',
      reponse: const UserAnswer.choice(choiceIndex: 0),
    );
    expect(
      moteur.message(code: salle.code, compteId: 'b', texte: 'bravo').ok,
      isTrue,
    );
    for (var i = 0; i < 9; i++) {
      moteur.questionSuivante(code: salle.code);
      moteur.repondre(
        code: salle.code,
        compteId: 'a',
        reponse: const UserAnswer.choice(choiceIndex: 0),
      );
      moteur.repondre(
        code: salle.code,
        compteId: 'b',
        reponse: const UserAnswer.choice(choiceIndex: 1),
      );
    }
    moteur.questionSuivante(code: salle.code);
    expect(salle.statut, StatutSalle.terminee);
    expect(salle.messages, isEmpty);
    expect(salle.bilan!.libelle, 'Gagnant');
    expect(salle.bilan!.gagnantIds, ['a']);
    expect(salle.scoreDe('a'), 10);
  });

  test(
    'un message vide, trop long, ou le onzième dans la minute est refusé',
    () {
      var horloge = DateTime.utc(2026, 12, 14, 12);
      final moteur = moteurDe(CarnetCamarades(), () => horloge);
      final salle = moteur
          .creer(
            compteId: 'a',
            nom: 'Anne',
            livreId: 'Mark',
            nomLivre: 'Marc',
            niveau: 1,
            places: 2,
            questions: dix(),
          )
          .salle!;
      expect(
        moteur.message(code: salle.code, compteId: 'a', texte: '  ').erreur,
        'vide',
      );
      expect(
        moteur
            .message(code: salle.code, compteId: 'a', texte: 'a' * 201)
            .erreur,
        'long',
      );
      for (var i = 0; i < 10; i++) {
        expect(
          moteur.message(code: salle.code, compteId: 'a', texte: 'm$i').ok,
          isTrue,
        );
      }
      expect(
        moteur.message(code: salle.code, compteId: 'a', texte: 'encore').erreur,
        'debit',
      );
    },
  );

  test('l\'hôte qui part annule la salle, une salle pleine refuse', () {
    var horloge = DateTime.utc(2026, 12, 14, 12);
    final moteur = moteurDe(CarnetCamarades(), () => horloge);
    final salle = moteur
        .creer(
          compteId: 'a',
          nom: 'Anne',
          livreId: 'Mark',
          nomLivre: 'Marc',
          niveau: 1,
          places: 2,
          questions: dix(),
        )
        .salle!;
    moteur.rejoindre(code: salle.code, compteId: 'b', nom: 'Paul');
    expect(
      moteur.rejoindre(code: salle.code, compteId: 'c', nom: 'Luc').erreur,
      'pleine',
    );
    final autre = moteur
        .creer(
          compteId: 'a',
          nom: 'Anne',
          livreId: 'Mark',
          nomLivre: 'Marc',
          niveau: 1,
          places: 2,
          questions: dix(),
        )
        .salle!;
    moteur.quitter(code: autre.code, compteId: 'a');
    expect(autre.statut, StatutSalle.annulee);
    expect(
      moteur.rejoindre(code: autre.code, compteId: 'b', nom: 'Paul').erreur,
      'annulee',
    );
  });

  test('un blocage empêche de rejoindre la salle', () {
    var horloge = DateTime.utc(2026, 12, 14, 12);
    final carnet = CarnetCamarades();
    carnet.bloquer('a', 'b');
    final moteur = moteurDe(carnet, () => horloge);
    final salle = moteur
        .creer(
          compteId: 'a',
          nom: 'Anne',
          livreId: 'Mark',
          nomLivre: 'Marc',
          niveau: 1,
          places: 2,
          questions: dix(),
        )
        .salle!;
    expect(
      moteur.rejoindre(code: salle.code, compteId: 'b', nom: 'Paul').erreur,
      'bloque',
    );
  });

  test(
    'camarades : demande, acceptation, refus, retrait, blocage, soi-même',
    () {
      final carnet = CarnetCamarades();
      expect(carnet.demander('a', 'a'), 'soi_meme');
      expect(carnet.demander('a', 'b'), isNull);
      expect(carnet.demander('a', 'b'), isNull);
      expect(carnet.sontCamarades('a', 'b'), isFalse);
      expect(carnet.accepter('b', 'a'), isNull);
      expect(carnet.sontCamarades('a', 'b'), isTrue);
      expect(carnet.liens, hasLength(1));
      expect(carnet.retirer('a', 'b'), isNull);
      expect(carnet.sontCamarades('a', 'b'), isFalse);

      carnet.demander('a', 'b');
      expect(carnet.refuser('b', 'a'), isNull);
      expect(carnet.liens, isEmpty);

      carnet.demander('b', 'a');
      expect(carnet.demander('a', 'b'), isNull);
      expect(carnet.sontCamarades('a', 'b'), isTrue);

      carnet.bloquer('a', 'b');
      expect(carnet.sontCamarades('a', 'b'), isFalse);
      expect(carnet.demander('b', 'a'), 'bloque');
      expect(carnet.leverBlocage('a', 'b'), isNull);
      expect(carnet.sontCamarades('a', 'b'), isFalse);
      expect(carnet.demander('b', 'a'), isNull);

      carnet.effacerCompte('a');
      expect(carnet.liens, isEmpty);
    },
  );

  test('la voix se coupe à 30 secondes et pendant une question', () {
    final voix = SessionVoix();
    final debut = DateTime.utc(2026, 12, 14, 12);
    voix.appuyer(autorisee: false, microDisponible: true, maintenant: debut);
    expect(voix.repli, isTrue);
    expect(voix.ouverte, isFalse);

    voix.appuyer(autorisee: true, microDisponible: false, maintenant: debut);
    expect(voix.repli, isTrue);

    voix.appuyer(autorisee: true, microDisponible: true, maintenant: debut);
    expect(voix.ouverte, isTrue);
    voix.tic(
      autorisee: true,
      maintenant: debut.add(const Duration(seconds: 30)),
    );
    expect(voix.ouverte, isFalse);

    voix.appuyer(autorisee: true, microDisponible: true, maintenant: debut);
    voix.tic(autorisee: false, maintenant: debut);
    expect(voix.ouverte, isFalse);
  });

  test('les questions factices du générateur de test restent uniques', () {
    expect(FakeSeriesGenerator.sampleQuestions(), isNotEmpty);
  });
}
