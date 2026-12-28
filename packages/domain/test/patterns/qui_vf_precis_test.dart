// LUM-047, LUM-049 (revue de 50 questions, LUM-094) : chaque question porte
// sur une parole ou un mot précis du verset, et Jésus, Dieu et le
// Saint-Esprit ne sont jamais opposés l'un à l'autre.
library;

import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const jesus = Entity(id: 'PERS:jesus', type: 'PERS', displayName: 'Jésus');
  const dieu = Entity(id: 'PERS:dieu', type: 'PERS', displayName: 'Dieu');
  const esprit = Entity(
    id: 'PERS:saint-esprit',
    type: 'PERS',
    displayName: 'le Saint-Esprit',
  );
  const pierre = Entity(
    id: 'PERS:simon-pierre',
    type: 'PERS',
    displayName: 'Simon Pierre',
  );
  const jeanBaptiste = Entity(
    id: 'PERS:jean-baptiste',
    type: 'PERS',
    displayName: 'Jean-Baptiste',
  );
  const jeanApotre = Entity(
    id: 'PERS:jean-apotre',
    type: 'PERS',
    displayName: 'Jean, fils de Zébédée',
  );
  const jacques = Entity(
    id: 'PERS:jacques-fils-de-zebedee',
    type: 'PERS',
    displayName: 'Jacques, fils de Zébédée',
  );
  const andre = Entity(id: 'PERS:andre', type: 'PERS', displayName: 'André');
  const jerusalem = Entity(
    id: 'LIEU:jerusalem',
    type: 'LIEU',
    displayName: 'Jérusalem',
  );

  Verse verse(String id, String text) {
    final parts = id.split('.');
    return Verse(
      id: id,
      bookId: parts[0],
      chapter: int.parse(parts[1]),
      number: int.parse(parts[2]),
      text: text,
      normalizedText: normaliser(text),
    );
  }

  WhoEntityOccurrence occ(Entity e, String verseId, int ordinal) =>
      WhoEntityOccurrence(
        entity: e,
        verseId: verseId,
        chapter: int.parse(verseId.split('.')[1]),
        ordinal: ordinal,
      );

  // Jésus, Dieu et le Saint-Esprit sont partout dans le livre : ils seraient
  // des distracteurs tout trouvés.
  final occurrences = [
    occ(jesus, 'Mark.7.27', 300),
    occ(dieu, 'Mark.7.8', 280),
    occ(esprit, 'Mark.3.29', 120),
    occ(pierre, 'Mark.8.29', 330),
    occ(jeanBaptiste, 'Mark.1.4', 4),
    occ(jeanApotre, 'Mark.1.19', 19),
    occ(jacques, 'Mark.1.19', 19),
    occ(andre, 'Mark.1.16', 16),
    occ(jerusalem, 'Mark.11.15', 400),
  ];

  const parole =
      'Laisse d’abord les enfants se rassasier; car il n’est pas bien de '
      'prendre le pain des enfants, et de le jeter aux petits chiens.';
  final v727 = verse('Mark.7.27', parole);

  group('nom complet écrit dans le verset (LUM-094)', () {
    bool ecrit(String texte, String mot, Entity e) {
      final debut = texte.indexOf(mot);
      return fullNameWritten(texte, debut, debut + mot.length - 1, e);
    }

    test('reconnu autour du mot cité seulement', () {
      const appel = 'il vit Jacques, fils de Zébédée, et Jean, son frère';
      expect(ecrit(appel, 'Jacques', jacques), isTrue);
      expect(ecrit(appel, 'Jean', jeanApotre), isFalse);
      const fils = 'Les fils de Zébédée, Jacques et Jean, s’approchèrent';
      expect(ecrit(fils, 'Jacques', jacques), isFalse);
      // Un autre « Jean » porte son nom complet plus loin.
      const deux = 'Jean parla à Jean, fils de Zébédée';
      expect(ecrit(deux, 'Jean', jeanApotre), isFalse);
      // Le mot cité peut être à la fin du nom, et un mot ne se coupe pas.
      const porcius = Entity(
        id: 'PERS:f',
        type: 'PERS',
        displayName: 'Porcius Festus',
      );
      expect(
        ecrit('il eut Porcius Festus pour successeur', 'Festus', porcius),
        isTrue,
      );
      expect(ecrit('Simon Pierrette', 'Simon', pierre), isFalse);
    });

    test('ni « Qui est désigné par » ni « Vrai ou faux »', () {
      const alphee = Entity(
        id: 'PERS:jacques-fils-dalphee',
        type: 'PERS',
        displayName: 'Jacques, fils d’Alphée',
      );
      final pool = [...occurrences, occ(alphee, 'Mark.3.18', 100)];
      (Question?, Question?) questions(String id, String texte, int seed) {
        final v = verse(id, texte);
        final debut = texte.indexOf('Jacques');
        final fin = debut + 'Jacques'.length - 1;
        return (
          generateWho(
            verse: v,
            kind: WhoKind.mention,
            correct: jacques,
            bookOccurrences: pool,
            gridRow: 2,
            seed: seed,
            corpusVersion: 't',
            start: debut,
            end: fin,
          ),
          generateTrueFalse(
            verse: v,
            sensitiveOutOfContext: false,
            subject: TrueFalseSubject.mention,
            correct: jacques,
            bookOccurrences: pool,
            gridRow: 2,
            seed: seed,
            corpusVersion: 't',
            start: debut,
            end: fin,
          ),
        );
      }

      for (var seed = 0; seed < 20; seed++) {
        final (qui, vf) = questions(
          'Mark.1.19',
          'il vit Jacques, fils de Zébédée, et Jean, son frère',
          seed,
        );
        expect(qui, isNull);
        expect(vf, isNull);
      }
      final (qui, vf) = questions(
        'Mark.13.3',
        'Et Pierre, Jacques, Jean et André lui firent cette question:',
        1,
      );
      expect(qui, isNotNull);
      expect(vf, isNotNull);
    });
  });

  group('Jésus, Dieu et le Saint-Esprit', () {
    test('vrai/faux : jamais « c’est Dieu qui dit… » quand Jésus parle', () {
      var faux = 0;
      for (var seed = 0; seed < 300; seed++) {
        final q = generateTrueFalse(
          verse: v727,
          sensitiveOutOfContext: false,
          subject: TrueFalseSubject.speaker,
          correct: jesus,
          bookOccurrences: occurrences,
          gridRow: 9,
          seed: seed,
          corpusVersion: 't',
          start: 0,
          end: parole.length - 1,
        );
        if (q == null) continue;
        if ((q.answerKey as TrueFalseAnswerKey).isTrue) continue;
        faux++;
        expect(q.prompt, isNot(contains('Dieu qui')));
        expect(q.prompt, isNot(contains('Saint-Esprit')));
      }
      expect(faux, greaterThan(50));
    });

    test('QUI : ni Dieu ni le Saint-Esprit parmi les choix quand Jésus '
        'parle', () {
      for (var seed = 0; seed < 200; seed++) {
        final q = generateWho(
          verse: v727,
          kind: WhoKind.speaker,
          correct: jesus,
          bookOccurrences: occurrences,
          gridRow: 9,
          seed: seed,
          corpusVersion: 't',
          start: 0,
          end: parole.length - 1,
        );
        if (q == null) continue;
        final noms = [
          for (final c in (q.answerKey as ChoiceAnswerKey).choices) c.label,
        ];
        expect(noms, contains('Jésus'));
        expect(noms, isNot(contains('Dieu')));
        expect(noms, isNot(contains('le Saint-Esprit')));
      }
    });

    test('Israël et les Juifs ne sont pas opposés non plus', () {
      const israel = Entity(
        id: 'PEUPLE:israel',
        type: 'PEUPLE',
        displayName: 'Israël',
      );
      const juifs = Entity(
        id: 'PEUPLE:juifs',
        type: 'PEUPLE',
        displayName: 'les Juifs',
      );
      expect(notOpposable(juifs, israel), isTrue);
      expect(notOpposable(israel, jesus), isFalse);
    });

    test('quand Pierre parle, Jésus et Dieu restent des distracteurs '
        'possibles', () {
      expect(notOpposable(pierre, jesus), isFalse);
      expect(notOpposable(dieu, jesus), isTrue);
      expect(notOpposable(esprit, dieu), isTrue);
    });
  });

  group('la question cite la parole ou le mot', () {
    test('vrai/faux sur une parole : « c’est X qui dit « … » »', () {
      final q = generateTrueFalse(
        verse: v727,
        sensitiveOutOfContext: false,
        subject: TrueFalseSubject.speaker,
        correct: jesus,
        bookOccurrences: occurrences,
        gridRow: 5,
        seed: 3,
        corpusVersion: 't',
        start: 0,
        end: parole.length - 1,
      )!;
      expect(q.prompt, startsWith('Vrai ou faux : c’est '));
      expect(q.prompt, endsWith('qui dit cette parole.'));
      expect(q.prompt, isNot(contains('«')));
    });

    test('une apposition se ferme par une virgule avant « qui »', () {
      var vu = false;
      for (var seed = 1; seed <= 40 && !vu; seed++) {
        final q = generateTrueFalse(
          verse: v727,
          sensitiveOutOfContext: false,
          subject: TrueFalseSubject.speaker,
          correct: jacques,
          bookOccurrences: [occ(jesus, 'Mark.7.27', 300)],
          gridRow: 5,
          seed: seed,
          corpusVersion: 't',
          start: 0,
          end: parole.length - 1,
        );
        if (q != null && q.prompt.contains('Jacques')) {
          expect(
            q.prompt,
            contains('c’est Jacques, fils de Zébédée, qui dit cette parole.'),
          );
          vu = true;
        }
      }
      expect(vu, isTrue, reason: 'aucune affirmation « vraie » sur 40 graines');
      expect(
        nameBeforeQui('Jacques, fils de Zébédée'),
        'Jacques, fils de Zébédée,',
      );
      expect(nameBeforeQui('Jésus'), 'Jésus');
    });

    test('la parole est citée sans la virgule qui la suit', () {
      const t = 'Ne l’en empêchez pas, car il n’est personne qui...';
      const p = 'Ne l’en empêchez pas,';
      final q = generateTrueFalse(
        verse: verse('Mark.9.39', t),
        sensitiveOutOfContext: false,
        subject: TrueFalseSubject.speaker,
        correct: jesus,
        bookOccurrences: occurrences,
        gridRow: 5,
        seed: 3,
        corpusVersion: 't',
        start: 0,
        end: p.length - 1,
      )!;
      expect(q.prompt, endsWith('qui dit cette parole.'));
      expect(quoteForPrompt('péchés: '), 'péchés');
      expect(endsSentence('Combien avez-vous de pains?'), isTrue);
      expect(endsSentence('Ne l’en empêchez pas'), isFalse);
    });

    const texte = 'Jean parut dans le désert, baptisant et prêchant.';
    final v14 = verse('Mark.1.4', texte);

    test('QUI sur une mention : le mot est dans l’énoncé', () {
      final q = generateWho(
        verse: v14,
        kind: WhoKind.mention,
        correct: jeanBaptiste,
        bookOccurrences: occurrences,
        gridRow: 2,
        seed: 1,
        corpusVersion: 't',
        start: 0,
        end: 3,
      )!;
      expect(q.prompt, 'Qui est désigné par « Jean » dans ce verset ?');
    });

    test('le mot est dans le nom de la réponse : un autre choix le '
        'contient aussi (#229)', () {
      for (var seed = 0; seed < 40; seed++) {
        final q = generateWho(
          verse: v14,
          kind: WhoKind.mention,
          correct: jeanBaptiste,
          bookOccurrences: occurrences,
          gridRow: 1,
          seed: seed,
          corpusVersion: 't',
          start: 0,
          end: 3,
        )!;
        final choix = (q.answerKey as ChoiceAnswerKey).choices.map(
          (c) => c.label,
        );
        expect(choix, contains('Jean, fils de Zébédée'));
      }
    });

    test('pluriel et précision : ce qui compte comme le même nom (#229)', () {
      const galileens = Entity(
        id: 'PEUPLE:galileens',
        type: 'PEUPLE',
        displayName: 'les Galiléens',
      );
      const jonas = Entity(
        id: 'PERS:jonas-pere-de-pierre',
        type: 'PERS',
        displayName: 'Jonas, père de Simon Pierre',
      );
      expect(formInName('Galiléen', galileens), isTrue);
      const juda = Entity(id: 'PERS:juda', type: 'PERS', displayName: 'Juda');
      expect(isNamesake('Judas', juda), isFalse);
      expect(isNamesake('Simon', jonas), isFalse);
      expect(isNamesake('Simon', pierre), isTrue);
    });

    test('aucun homonyme dans le livre : ni « Qui… », ni vrai/faux (#229)', () {
      final sansHomonyme = [
        for (final o in occurrences)
          if (o.entity.id != jeanApotre.id) o,
      ];
      for (var seed = 0; seed < 20; seed++) {
        expect(
          generateWho(
            verse: v14,
            kind: WhoKind.mention,
            correct: jeanBaptiste,
            bookOccurrences: sansHomonyme,
            gridRow: 1,
            seed: seed,
            corpusVersion: 't',
            start: 0,
            end: 3,
          ),
          isNull,
        );
        expect(
          generateTrueFalse(
            verse: v14,
            sensitiveOutOfContext: false,
            subject: TrueFalseSubject.mention,
            correct: jeanBaptiste,
            bookOccurrences: sansHomonyme,
            gridRow: 5,
            seed: seed,
            corpusVersion: 't',
            start: 0,
            end: 3,
          ),
          isNull,
        );
      }
    });

    test('vrai/faux : l’affirmation fausse nomme un homonyme (#229)', () {
      final faux = <String>{};
      for (var seed = 0; seed < 40; seed++) {
        final q = generateTrueFalse(
          verse: v14,
          sensitiveOutOfContext: false,
          subject: TrueFalseSubject.mention,
          correct: jeanBaptiste,
          bookOccurrences: occurrences,
          gridRow: 5,
          seed: seed,
          corpusVersion: 't',
          start: 0,
          end: 3,
        )!;
        if (!(q.answerKey as TrueFalseAnswerKey).isTrue) faux.add(q.prompt);
      }
      expect(faux, hasLength(1));
      expect(faux.single, contains('Jean, fils de Zébédée'));
    });

    test('vrai/faux sur une mention : « « Jean » désigne X »', () {
      final q = generateTrueFalse(
        verse: v14,
        sensitiveOutOfContext: false,
        subject: TrueFalseSubject.mention,
        correct: jeanBaptiste,
        bookOccurrences: occurrences,
        gridRow: 5,
        seed: 2,
        corpusVersion: 't',
        start: 0,
        end: 3,
      )!;
      expect(q.prompt, startsWith('Vrai ou faux : dans ce verset, « Jean » '));
      expect(q.prompt, isNot(contains('est désigné')));
    });

    test('un lieu : « Quel lieu… »', () {
      const t = 'Ils montèrent à la ville sainte.';
      final q = generateWho(
        verse: verse('Mark.11.15', t),
        kind: WhoKind.mention,
        correct: jerusalem,
        bookOccurrences: [
          ...occurrences,
          occ(
            const Entity(
              id: 'LIEU:bethanie',
              type: 'LIEU',
              displayName: 'Béthanie',
            ),
            'Mark.11.1',
            390,
          ),
          occ(
            const Entity(
              id: 'LIEU:jericho',
              type: 'LIEU',
              displayName: 'Jéricho',
            ),
            'Mark.10.46',
            380,
          ),
        ],
        gridRow: 1,
        seed: 1,
        corpusVersion: 't',
        start: t.indexOf('la ville sainte'),
        end: t.indexOf('la ville sainte') + 'la ville sainte'.length - 1,
      )!;
      expect(
        q.prompt,
        'Quel lieu est désigné par « la ville sainte » dans ce verset ?',
      );
    });

    test('le mot est le nom de la réponse à l’article près : pas de '
        'question (« Galilée », « la Galilée »)', () {
      const galilee = Entity(
        id: 'LIEU:galilee',
        type: 'LIEU',
        displayName: 'la Galilée',
      );
      expect(formIsDisplayName('Galilée', galilee), isTrue);
      expect(
        formIsDisplayName(
          'Juifs',
          const Entity(
            id: 'PEUPLE:juifs',
            type: 'PEUPLE',
            displayName: 'les Juifs',
          ),
        ),
        isTrue,
      );
      expect(
        formIsDisplayName(
          'Esprit',
          const Entity(
            id: 'PERS:saint-esprit',
            type: 'PERS',
            displayName: 'le Saint-Esprit',
          ),
        ),
        isFalse,
      );
      expect(formIsDisplayName('Lazare', galilee), isFalse);
    });

    test('le mot est déjà le nom de la réponse : pas de question', () {
      const t = 'Ils arrivèrent à Jérusalem.';
      final debut = t.indexOf('Jérusalem');
      final v = verse('Mark.11.15', t);
      expect(
        generateWho(
          verse: v,
          kind: WhoKind.mention,
          correct: jerusalem,
          bookOccurrences: occurrences,
          gridRow: 1,
          seed: 1,
          corpusVersion: 't',
          start: debut,
          end: debut + 'Jérusalem'.length - 1,
        ),
        isNull,
      );
      expect(
        generateTrueFalse(
          verse: v,
          sensitiveOutOfContext: false,
          subject: TrueFalseSubject.mention,
          correct: jerusalem,
          bookOccurrences: occurrences,
          gridRow: 5,
          seed: 1,
          corpusVersion: 't',
          start: debut,
          end: debut + 'Jérusalem'.length - 1,
        ),
        isNull,
      );
    });
  });
}
