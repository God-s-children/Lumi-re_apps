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
      expect(q.prompt, endsWith('qui dit « $parole ».'));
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
