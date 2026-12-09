// LUM-011 : extraits USFM écrits à la main, un par règle du parseur.
import 'package:corpus_tools/usfm/raw_verse.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:test/test.dart';

/// Lit des lignes USFM et renvoie les versets sous la forme
/// « LIVRE chapitre:verset texte ».
List<String> lire(List<String> lignes) =>
    parseUsfm(lignes.join('\n')).map((v) => v.toString()).toList();

/// Vérifie que la lecture échoue à la [ligne] donnée.
Matcher echoueLigne(int ligne) =>
    throwsA(isA<UsfmException>().having((e) => e.ligne, 'ligne', ligne));

void main() {
  test('lit livre, chapitre et versets', () {
    final versets = parseUsfm(
      [
        r'\id MRK Louis Segond',
        r'\c 1',
        r'\p',
        r'\v 1 Un.',
        r'\v 2 Deux.',
      ].join('\n'),
    );
    expect(versets, const [
      RawVerse('MRK', 1, 1, 'Un.'),
      RawVerse('MRK', 1, 2, 'Deux.'),
    ]);
  });

  test('un verset sur plusieurs lignes est recollé', () {
    expect(
      lire([r'\id PSA', r'\c 1', r'\q1', r'\v 1 Heureux', r'\q1 l’homme']),
      ['PSA 1:1 Heureux l’homme'],
    );
  });

  test('plusieurs versets sur une même ligne', () {
    expect(
      lire([r'\id JHN', r'\c 11', r'\p \v 35 Jésus pleura. \v 36 Suite.']),
      ['JHN 11:35 Jésus pleura.', 'JHN 11:36 Suite.'],
    );
  });

  test('une référence croisée au milieu du verset est ignorée', () {
    expect(
      lire([
        r'\id JHN',
        r'\c 3',
        r'\v 16 Car \x a \xo 3.16 \xt Ro 5:8.\x*Dieu a tant aimé',
      ]),
      ['JHN 3:16 Car Dieu a tant aimé'],
    );
  });

  test('une note de bas de page est ignorée', () {
    expect(
      lire([
        r'\id GEN',
        r'\c 1',
        r'\v 1 Au commencement\f + \fr 1.1 \ft Note.\f*, Dieu créa',
      ]),
      ['GEN 1:1 Au commencement, Dieu créa'],
    );
  });

  test('\\w avec attributs : seul le mot est gardé', () {
    expect(
      lire([
        r'\id MRK',
        r'\c 1',
        r'\v 1 \w Commencement|strong="G746"\w* \w de|strong="G3588"\w* '
            r'\w l|strong="G3588"\w*’\w Évangile|strong="G2098"\w*.',
      ]),
      ['MRK 1:1 Commencement de l’Évangile.'],
    );
  });

  test('\\wj et \\+w imbriqués : balises retirées, texte gardé', () {
    expect(
      lire([
        r'\id JHN',
        r'\c 3',
        r'\v 16 \wj \+w Car|strong="G1063"\+w* \+w Dieu|strong="G2316"\+w*,\wj* '
            r'\x o \xo 3.16 \xt Lu 19:10.\x*\wj \+w afin|strong="G2443"\+w*\wj*',
      ]),
      ['JHN 3:16 Car Dieu, afin'],
    );
  });

  test('\\qs (Pause) fait partie du verset', () {
    expect(
      lire([
        r'\id PSA',
        r'\c 3',
        r'\q1',
        r'\v 3 Plus de salut! \qs — Pause.\qs*',
      ]),
      ['PSA 3:3 Plus de salut! — Pause.'],
    );
  });

  test('titres de section, références de section et \\b sont ignorés', () {
    expect(
      lire([
        r'\id MRK',
        r'\c 1',
        r'\s1 Prédication de Jean-Baptiste',
        r'\r V. 1-8: cf. Mt 3:1-12.',
        r'\p',
        r'\v 1 Commencement.',
        r'\b',
        r'\ms1 LIVRE PREMIER',
        r'\mr (2 S 23:1.)',
        r'\q1 Suite du verset.',
      ]),
      ['MRK 1:1 Commencement. Suite du verset.'],
    );
  });

  test('une ligne qui commence par \\wj ou une note continue le verset', () {
    expect(
      lire([
        r'\id MRK',
        r'\c 1',
        r'\v 15 Il disait:',
        r'\wj Le temps est accompli,\wj*',
        r'\x a \xo 1.15 \xt Ga 4:4.\x*repentez-vous.',
      ]),
      ['MRK 1:15 Il disait: Le temps est accompli, repentez-vous.'],
    );
  });

  test('l’introduction avant le premier \\c est ignorée', () {
    expect(
      lire([
        r'\id EXO',
        r'\h EXODE',
        r'\mt1 EXODE',
        r'\imt1 INTRODUCTION',
        r'\ip Le terme \it «Exode»\it* signifie «sortie».',
        r'\tr',
        r'\tc1 1. la sortie',
        r'\ie',
        r'\c 1',
        r'\p',
        r'\v 1 Voici les noms.',
      ]),
      ['EXO 1:1 Voici les noms.'],
    );
  });

  test('un marqueur inconnu dans un verset fait échouer, avec sa ligne', () {
    expect(
      () => parseUsfm(
        [r'\id GEN', r'\c 1', r'\v 1 texte \zz bizarre'].join('\n'),
      ),
      echoueLigne(3),
    );
  });

  test('un marqueur de paragraphe inconnu fait échouer', () {
    expect(
      () => parseUsfm([r'\id GEN', r'\c 1', r'\v 1 a', r'\zz b'].join('\n')),
      echoueLigne(4),
    );
  });

  test('du texte hors d’un verset fait échouer', () {
    expect(
      () => parseUsfm([r'\id GEN', r'\c 1', r'\p texte perdu'].join('\n')),
      echoueLigne(3),
    );
  });

  test('un numéro de verset illisible fait échouer', () {
    expect(
      () => parseUsfm([r'\id GEN', r'\c 1', r'\v 1a texte'].join('\n')),
      echoueLigne(3),
    );
  });

  test('une note non fermée fait échouer', () {
    expect(
      () =>
          parseUsfm([r'\id GEN', r'\c 1', r'\v 1 a \x a \xt Ro 5.'].join('\n')),
      throwsA(isA<UsfmException>()),
    );
  });

  test('un fichier sans \\id fait échouer', () {
    expect(() => parseUsfm(r'\c 1'), throwsA(isA<UsfmException>()));
  });

  test('le message d’erreur donne le fichier et la ligne', () {
    expect(
      () => parseUsfm(
        [r'\id GEN', r'\c 1', r'\v 1 \zz'].join('\n'),
        fichier: '02-GEN.usfm',
      ),
      throwsA(
        isA<UsfmException>().having(
          (e) => e.toString(),
          'message',
          allOf(contains('02-GEN.usfm'), contains('ligne 3'), contains(r'\zz')),
        ),
      ),
    );
  });
}
