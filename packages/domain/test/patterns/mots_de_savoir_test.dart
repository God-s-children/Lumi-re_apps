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

  test('aucun mot banal ne reste dans la liste comme forme non normalisée', () {
    for (final m in motsBanals) {
      expect(m, normaliser(m), reason: m);
    }
  });
}
