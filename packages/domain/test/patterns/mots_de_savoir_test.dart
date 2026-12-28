// #229 : on ne masque que des mots qu'il faut connaître.
library;

import 'package:domain/domain.dart';
import 'package:domain/generator/patterns/fill_blank_shared.dart';
import 'package:test/test.dart';

Verse _verse(String text) => Verse(
  id: 'Mark.1.1',
  bookId: 'Mark',
  chapter: 1,
  number: 1,
  text: text,
  normalizedText: normaliser(text),
);

/// Un masquable par mot donné, à sa première position (ou à la n-ième).
VerseAnnotation _ann(Verse v, List<String> words, {int occurrence = 0}) {
  final out = <MaskableWord>[];
  for (final w in words) {
    var start = v.text.indexOf(w);
    for (var i = 0; i < occurrence; i++) {
      start = v.text.indexOf(w, start + 1);
    }
    out.add(
      MaskableWord(
        start: start,
        end: start + w.length - 1,
        category: MaskableCategory.other,
        score: 1,
      ),
    );
  }
  return VerseAnnotation(
    verseId: v.id,
    eligible: true,
    maskableWords: out,
    notoriety: 0,
    difficulty: 0,
  );
}

List<String> _forms(Verse v, List<MaskableWord> ws) => [
  for (final w in ws) formOf(v, w),
];

void main() {
  group('knowledgeWords', () {
    test('écarte les verbes et mots banals (« Dieu a ____ croître »)', () {
      final v = _verse('Mais Dieu a fait croître la semence.');
      final ws = knowledgeWords(v, _ann(v, ['fait', 'croître', 'semence']));
      expect(_forms(v, ws), ['croître', 'semence']);
    });

    test('écarte les interjections', () {
      final v = _verse('Ô Jérusalem, Jérusalem!');
      final ws = knowledgeWords(v, _ann(v, ['Ô']));
      expect(ws, isEmpty);
    });

    test('écarte un mot visible ailleurs dans le verset', () {
      final v = _verse('Jésus dit à Pierre : Pierre, suis-moi.');
      final ws = knowledgeWords(v, _ann(v, ['Jésus', 'Pierre']));
      expect(_forms(v, ws), ['Jésus']);
    });

    test('le pluriel visible compte comme la même forme', () {
      final v = _verse('Le disciple appela les disciples.');
      final ws = knowledgeWords(v, _ann(v, ['disciple']));
      expect(ws, isEmpty);
    });

    test('écarte un mot visible dans les versets de contexte', () {
      final v = _verse('Et Jésus monta dans la barque.');
      final ann = _ann(v, ['Jésus', 'barque']);
      final ws = knowledgeWords(v, ann, contextTexts: ['Jésus vit la foule.']);
      expect(_forms(v, ws), ['barque']);
    });

    test('écarte une forme élidée (« jusqu’ »)', () {
      final v = _verse('Il marcha jusqu’au soir près du Jourdain.');
      final ws = knowledgeWords(v, _ann(v, ['jusqu', 'Jourdain']));
      expect(_forms(v, ws), ['Jourdain']);
    });
  });

  group('leftWordBefore', () {
    test('mot précédent, élision et début de verset', () {
      const t = 'La parole de l’Éternel vint à Élie.';
      expect(leftWordBefore(t, t.indexOf('parole')), 'la');
      expect(leftWordBefore(t, t.indexOf('Éternel')), "l'");
      expect(leftWordBefore(t, t.indexOf('Élie')), 'a');
      expect(leftWordBefore(t, 0), '');
    });
  });

  group('compatibleAvecGauche', () {
    test('après une élision, voyelle ou h seulement', () {
      expect(compatibleAvecGauche("l'", 'homme', 'Éternel'), isTrue);
      expect(compatibleAvecGauche("l'", 'ange', 'Éternel'), isTrue);
      expect(compatibleAvecGauche("l'", 'roi', 'Éternel'), isFalse);
    });

    test('devant un mot élidable, pas de voyelle', () {
      expect(compatibleAvecGauche('le', 'roi', 'peuple'), isTrue);
      expect(compatibleAvecGauche('le', 'ange', 'peuple'), isFalse);
      expect(compatibleAvecGauche('de', 'Israël', 'Juda'), isFalse);
    });

    test('après un déterminant, même nombre que la bonne réponse', () {
      expect(compatibleAvecGauche('les', 'brebis', 'disciples'), isTrue);
      expect(compatibleAvecGauche('les', 'barque', 'disciples'), isFalse);
      expect(compatibleAvecGauche('la', 'mer', 'barque'), isTrue);
      expect(compatibleAvecGauche('la', 'foules', 'barque'), isFalse);
    });

    test('sans contrainte après un mot ordinaire', () {
      expect(compatibleAvecGauche('vers', 'Jérusalem', 'Galilée'), isTrue);
    });
  });

  group('trous réservés aux noms propres', () {
    test('un titre divin ne produit plus de trou', () {
      final v = _verse('Béni soit l’Éternel, dit le peuple.');
      final start = v.text.indexOf('Éternel');
      final q = generateFillBlankChoice(
        verse: v,
        annotation: VerseAnnotation(
          verseId: v.id,
          eligible: true,
          maskableWords: [
            MaskableWord(
              start: start,
              end: start + 'Éternel'.length - 1,
              category: MaskableCategory.divineTitle,
              score: 1,
            ),
          ],
          notoriety: 0,
          difficulty: 0,
        ),
        book: const Book(
          id: 'Mark',
          rank: 41,
          testament: Testament.newTestament,
          categoryId: 'evangiles',
          shortName: 'Marc',
          longName: 'Évangile selon Marc',
          nominalForm: "l'Évangile selon Marc",
          genitiveForm: "de l'Évangile selon Marc",
          chapterCount: 16,
          levelCount: 10,
        ),
        gridRow: 1,
        seed: 1,
        corpusVersion: 'test',
        bookCandidates: [
          DistractorCandidate(
            verseId: 'Mark.2.1',
            chapter: 2,
            ordinal: 40,
            form: 'Dieu',
            category: MaskableCategory.divineTitle,
          ),
        ],
      );
      expect(q, isNull);
    });

    test('un nom propre ne propose que des noms propres', () {
      final v = _verse('Jésus dit à Pierre et à Jean.');
      final start = v.text.indexOf('Pierre');
      final q = generateFillBlankChoice(
        verse: v,
        annotation: VerseAnnotation(
          verseId: v.id,
          eligible: true,
          maskableWords: [
            MaskableWord(
              start: start,
              end: start + 'Pierre'.length - 1,
              category: MaskableCategory.properName,
              score: 1,
            ),
          ],
          notoriety: 0,
          difficulty: 0,
        ),
        book: const Book(
          id: 'Mark',
          rank: 41,
          testament: Testament.newTestament,
          categoryId: 'evangiles',
          shortName: 'Marc',
          longName: 'Évangile selon Marc',
          nominalForm: "l'Évangile selon Marc",
          genitiveForm: "de l'Évangile selon Marc",
          chapterCount: 16,
          levelCount: 10,
        ),
        gridRow: 1,
        seed: 1,
        corpusVersion: 'test',
        bookCandidates: [
          for (final t in [
            ('Jean', MaskableCategory.properName),
            ('Jacques', MaskableCategory.properName),
            ('André', MaskableCategory.properName),
            ('dit', MaskableCategory.other),
            ('homme', MaskableCategory.other),
          ])
            DistractorCandidate(
              verseId: 'Mark.2.1',
              chapter: 2,
              ordinal: 40,
              form: t.$1,
              category: t.$2,
            ),
        ],
      );
      expect(q, isNotNull);
      final key = q!.answerKey as ChoiceAnswerKey;
      final labels = {for (final c in key.choices) c.label};
      expect(labels.contains('dit'), isFalse);
      expect(labels.contains('homme'), isFalse);
      expect(labels, contains('Pierre'));
    });
  });

  group('leurres du même type (D26)', () {
    DistractorCandidate c(
      String form,
      MaskableCategory category,
      String verseId, [
      Map<String, Set<String>> types = const {},
    ]) => DistractorCandidate(
      verseId: verseId,
      chapter: 1,
      ordinal: 1,
      form: form,
      category: category,
      kinds: kindsOf(normaliser(form), category, types),
    );

    Set<String> choix(String texte, String mot, List<DistractorCandidate> l) {
      final v = _verse(texte);
      final start = texte.indexOf(mot);
      final q = generateFillBlankChoice(
        verse: v,
        annotation: VerseAnnotation(
          verseId: v.id,
          eligible: true,
          maskableWords: [
            MaskableWord(
              start: start,
              end: start + mot.length - 1,
              category: l.first.category,
              score: 1,
            ),
          ],
          notoriety: 0,
          difficulty: 0,
        ),
        book: const Book(
          id: 'Mark',
          rank: 41,
          shortName: 'Marc',
          longName: 'Évangile selon Marc',
          nominalForm: 'l’Évangile selon Marc',
          genitiveForm: 'de l’Évangile selon Marc',
          testament: Testament.newTestament,
          categoryId: 'evangiles',
          chapterCount: 1,
          levelCount: 1,
        ),
        gridRow: 1,
        seed: 3,
        corpusVersion: 'test',
        bookCandidates: l,
      )!;
      return {
        for (final x in (q.answerKey as ChoiceAnswerKey).choices)
          x.parts.single,
      };
    }

    test('un lieu avec des lieux, pas avec des personnes', () {
      const types = {
        'capernaum': {'lieu'},
        'sidon': {'lieu'},
        'tyr': {'lieu'},
        'jericho': {'lieu'},
        'pierre': {'personne'},
        'andre': {'personne'},
      };
      const nom = MaskableCategory.properName;
      final vus = choix('Il vint à Capernaüm.', 'Capernaüm', [
        c('Capernaüm', nom, 'Mark.1.1', types),
        for (final f in ['Pierre', 'André', 'Sidon', 'Tyr', 'Jéricho'])
          c(f, nom, 'Mark.1.2', types),
      ]);
      expect({'Capernaüm', 'Sidon', 'Tyr', 'Jéricho'}.containsAll(vus), isTrue);
    });

    test('un nombre ne produit plus de trou (réservé aux noms propres)', () {
      final v = _verse('Il vint le troisième jour.');
      final start = v.text.indexOf('troisième');
      final q = generateFillBlankChoice(
        verse: v,
        annotation: VerseAnnotation(
          verseId: v.id,
          eligible: true,
          maskableWords: [
            MaskableWord(
              start: start,
              end: start + 'troisième'.length - 1,
              category: MaskableCategory.number,
              score: 1,
            ),
          ],
          notoriety: 0,
          difficulty: 0,
        ),
        book: const Book(
          id: 'Mark',
          rank: 41,
          shortName: 'Marc',
          longName: 'Évangile selon Marc',
          nominalForm: 'l’Évangile selon Marc',
          genitiveForm: 'de l’Évangile selon Marc',
          testament: Testament.newTestament,
          categoryId: 'evangiles',
          chapterCount: 1,
          levelCount: 1,
        ),
        gridRow: 1,
        seed: 3,
        corpusVersion: 'test',
        bookCandidates: [
          c('troisième', MaskableCategory.number, 'Mark.1.1'),
          c('quatrième', MaskableCategory.number, 'Mark.1.2'),
        ],
      );
      expect(q, isNull);
    });

    test('un nombre n’a pas de pluriel (« les six », « les sept »)', () {
      expect(accordeAvecGauche('les', 'sept', 'six'), isFalse);
      expect(accordeAvecGauche('les', 'sept', 'six', nombre: true), isTrue);
    });
  });

  test('aucun mot banal ne reste dans la liste comme forme non normalisée', () {
    for (final m in motsBanals) {
      expect(m, normaliser(m), reason: m);
    }
  });
}
