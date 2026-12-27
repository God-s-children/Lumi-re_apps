// D26 (#229) : « la suite du verset » et « le verset suivant ».
library;

import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  Verse verse(int chapter, int number, String text) => Verse(
    id: 'Solo.$chapter.$number',
    bookId: 'Solo',
    chapter: chapter,
    number: number,
    text: text,
    normalizedText: normaliser(text),
  );

  const lieux = [
    'la maison', 'le champ', 'la ville', 'le désert', 'la montagne', //
    'le fleuve', 'la vallée', 'le temple', 'la porte', 'le jardin',
  ];
  const actes = [
    'parla longtemps au peuple', 'rompit le pain', 'chanta un cantique', //
    'leva les yeux vers le ciel', 'fit asseoir la foule',
    'appela ses serviteurs', 'pleura devant tous', 'bénit les enfants',
    'écouta les anciens', 'ouvrit le livre',
  ];
  final versets = [
    for (var c = 1; c <= 2; c++)
      for (var n = 1; n <= 10; n++)
        verse(
          c,
          n,
          'Le jour $c$n il vint vers ${lieux[n - 1]}, '
          'et il ${actes[(n + c) % 10]} pendant la nuit $c$n.',
        ),
  ];
  final parId = {for (final v in versets) v.id: v};

  BookVerseChoices livre({
    List<Verse>? textes,
    Set<String> ecartes = const {},
    Set<String> sensibles = const {},
  }) => BookVerseChoices(
    verses: textes ?? versets,
    ineligibleIds: ecartes,
    sensitiveIds: sensibles,
  );

  List<String> choix(Question q) => [
    for (final c in (q.answerKey as ChoiceAnswerKey).choices) c.label,
  ];
  String bonne(Question q) =>
      choix(q)[(q.answerKey as ChoiceAnswerKey).correctIndex];

  group('coupure d’un verset', () {
    List<String> fins(String texte) => [
      for (final c in livre().cutsOf(verse(9, 1, texte))) c.ending,
    ];

    test('à une ponctuation, 4 mots au moins de chaque côté', () {
      expect(fins('Il vint, et il parla longtemps au peuple.'), isEmpty);
      expect(fins('Il vint à la maison, et partit.'), isEmpty);
      expect(fins('Il vint à la maison, et il parla longtemps.'), [
        'et il parla longtemps.',
      ]);
    });

    test('jamais une fin de plus de 20 mots', () {
      final longue = List.filled(21, 'mot').join(' ');
      expect(fins('Il vint à la maison, $longue.'), isEmpty);
    });

    test('jamais une indication entre parenthèses', () {
      expect(
        fins('Il chanta pour le peuple. (Sur le mode des plaintes.)'),
        isEmpty,
      );
    });
  });

  group('suite du verset', () {
    test('le début et la bonne fin redonnent le verset ; les autres fins '
        'viennent du livre', () {
      for (final v in versets) {
        for (var row = 1; row <= 10; row++) {
          final q = generateVerseEnding(
            verse: v,
            book: livre(),
            gridRow: row,
            seed: row * 31 + v.number,
            corpusVersion: 't',
          )!;
          expect(questionProblems(q, verses: parId), isEmpty);
          final debut = (q.passage.single as TextSegment).text;
          expect('$debut${bonne(q)}', v.text);
          expect(choix(q), hasLength(gridRowSettings(row).choiceCount));
          expect(choix(q).toSet(), hasLength(choix(q).length));
          for (final c in choix(q)) {
            expect(versets.any((x) => x.text.endsWith(c)), isTrue);
          }
        }
      }
    });

    test('même graine, même question', () {
      Question? poser() => generateVerseEnding(
        verse: versets[3],
        book: livre(),
        gridRow: 2,
        seed: 5,
        corpusVersion: 't',
      );
      expect(poser(), poser());
    });

    test('la fin se lit dans le contexte : pas de question', () {
      final v = versets.first;
      expect(
        generateVerseEnding(
          verse: v,
          book: livre(),
          gridRow: 1,
          seed: 1,
          corpusVersion: 't',
          contextTexts: ['Ils dirent: ${v.text}'],
        ),
        isNull,
      );
    });

    test('jamais la fin d’un verset écarté ou sensible', () {
      final exclus = {for (final v in versets.skip(10)) v.id};
      for (final l in [livre(ecartes: exclus), livre(sensibles: exclus)]) {
        for (var seed = 0; seed < 20; seed++) {
          final q = generateVerseEnding(
            verse: versets.first,
            book: l,
            gridRow: 1,
            seed: seed,
            corpusVersion: 't',
          )!;
          for (final c in choix(q)) {
            expect(versets.take(10).any((x) => x.text.endsWith(c)), isTrue);
          }
        }
      }
    });
  });

  group('verset suivant', () {
    test('la réponse est le verset suivant, les autres sont du livre', () {
      for (final v in versets.where((v) => v.number < 10)) {
        for (var row = 1; row <= 10; row++) {
          final q = generateNextVerse(
            verse: v,
            book: livre(),
            gridRow: row,
            seed: row,
            corpusVersion: 't',
          )!;
          expect(questionProblems(q, verses: parId), isEmpty);
          expect(bonne(q), parId['Solo.${v.chapter}.${v.number + 1}']!.text);
          expect(choix(q), isNot(contains(v.text)));
          expect(q.supportVerseIds, [v.id]);
          for (final c in choix(q)) {
            expect(versets.map((x) => x.text), contains(c));
          }
        }
      }
    });

    test('dernier verset du chapitre : pas de question', () {
      expect(livre().nextOf(versets[9]), isNull);
      expect(livre().nextOf(versets[19]), isNull);
    });

    test(
      'suivant trop long, écarté ou présent deux fois : pas de question',
      () {
        final long = verse(1, 2, 'Il marcha ${'encore ' * 40}.');
        expect(
          livre(textes: [versets[0], long, ...versets.skip(2)])
              .nextOf(versets[0]),
          isNull,
        );
        expect(livre(ecartes: {'Solo.1.2'}).nextOf(versets[0]), isNull);
        final double = verse(3, 1, versets[1].text);
        expect(livre(textes: [...versets, double]).nextOf(versets[0]), isNull);
      },
    );

    test('le suivant est dans le contexte : pas de question', () {
      expect(
        generateNextVerse(
          verse: versets[0],
          book: livre(),
          gridRow: 5,
          seed: 1,
          corpusVersion: 't',
          contextVerseIds: ['Solo.1.2'],
        ),
        isNull,
      );
    });
  });
}
