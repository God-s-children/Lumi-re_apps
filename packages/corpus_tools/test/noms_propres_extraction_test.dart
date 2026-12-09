// LUM-021 : extraction automatique des noms propres candidats.
import 'dart:io';

import 'package:corpus_tools/annotation/noms_propres.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

Map<String, CandidatNomPropre> extraire(
  List<String> textes, {
  Set<String> motsVides = const {},
}) => {
  for (final c in extraireCandidats([
    for (var i = 0; i < textes.length; i++) ('Test.1.${i + 1}', textes[i]),
  ], motsVides: motsVides))
    c.forme: c,
};

void main() {
  group('texte factice', () {
    test('« Dieu » en début de phrase seulement n’est pas retenu, '
        '« Jérusalem » au milieu d’une phrase l’est', () {
      final c = extraire(['Dieu parla. Puis il monta à Jérusalem.']);
      expect(c.keys, ['Jérusalem']);
      expect(c['Jérusalem']!.occurrences, 1);
      expect(c['Jérusalem']!.exempleId, 'Test.1.1');
    });

    test('début de phrase après ! ? : … et après un guillemet', () {
      final c = extraire([
        'Silence! Tais-toi? Il dit: Va. Oh!… Que faire? « Lève-toi ».',
      ]);
      expect(c, isEmpty);
    });

    test('après une virgule ou une apostrophe, la majuscule compte', () {
      final c = extraire(['les enfants d’Israël, Moïse et Aaron']);
      expect(c.keys.toSet(), {'Israël', 'Moïse', 'Aaron'});
    });

    test('noms composés gardés entiers', () {
      final c = extraire(['par Jésus-Christ, à Beth-Schémesch']);
      expect(c.keys.toSet(), {'Jésus-Christ', 'Beth-Schémesch'});
    });

    test('colonnes d’aide : minuscule et mot vide', () {
      final c = extraire(
        ['une pierre, Pierre répondit', 'cherche, Car je viens'],
        motsVides: {'car'},
      );
      expect(c['Pierre']!.enMinuscule, 1);
      expect(c['Pierre']!.suggestion, startsWith('aussi en minuscule'));
      expect(c['Car']!.motVide, isTrue);
      expect(c['Car']!.suggestion, startsWith('mot vide'));
    });

    test('variantes d’orthographe : accents et pluriel', () {
      final c = extraire([
        'le roi Saül, puis Saul de Tarse, les Lévites, un Lévite, et Nathan',
      ]);
      expect(c['Saül']!.variantesOrthographe, ['Saul']);
      expect(c['Saul']!.variantesOrthographe, ['Saül']);
      expect(c['Lévite']!.variantesOrthographe, ['Lévites']);
      expect(c['Lévites']!.variantesOrthographe, ['Lévite']);
      expect(c['Nathan']!.variantesOrthographe, isEmpty);
    });

    test('variantes proches : une lettre, 6 lettres ou plus', () {
      final c = extraire(['avec Barsabas, Barsabbas, Aaron, Arnon, Nathanaël']);
      expect(c['Barsabas']!.variantes, ['Barsabbas']);
      expect(c['Barsabbas']!.variantes, ['Barsabas']);
      expect(c['Aaron']!.variantes, isEmpty, reason: 'moins de 6 lettres');
      expect(c['Nathanaël']!.variantes, isEmpty);
    });

    test('distance d’édition', () {
      expect(distanceEdition('Saül', 'Saul', 2), 1);
      expect(distanceEdition('Nathan', 'Nathanaël', 2), 3);
      expect(distanceEdition('Jean', 'Jean', 2), 0);
    });

    test('CSV : en-tête et champs avec virgule entre guillemets', () {
      final csv = candidatsEnCsv(
        extraireCandidats([('Gen.2.8', 'un jardin en Éden, du côté')]),
      );
      final lignes = csv.trim().split('\n');
      expect(lignes.first, startsWith('forme,occurrences,en_minuscule'));
      expect(lignes[1], startsWith('Éden,1,0,nom propre probable,,,Gen.2.8,'));
      expect(lignes[1], endsWith('"un jardin en Éden, du côté"'));
    });
  });

  test('Segond 1910 : liste candidate produite pour les 66 livres', () {
    final racine = trouverRacine(Directory.current);
    final fichiers = Directory(
      p.join(racine.path, 'data', 'source', 'fraLSG', 'usfm'),
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm'));
    final versets = [
      for (final f in fichiers)
        for (final v in lireFichierUsfm(f)) (idDepuisRawVerse(v), v.texte),
    ];
    final motsVides = lireLexique(
      File(p.join(racine.path, 'data', 'lexiques', 'mots_vides.txt')),
    );
    final candidats = {
      for (final c in extraireCandidats(versets, motsVides: motsVides))
        c.forme: c,
    };
    final livres = candidats.values
        .map((c) => c.exempleId.split('.').first)
        .toSet();

    expect(versets, hasLength(31170));
    expect(candidats.keys, containsAll(['Israël', 'Jérusalem', 'Moïse']));
    expect(candidats['Israël']!.suggestion, 'nom propre probable');
    expect(candidats['Saül']!.variantesOrthographe, contains('Saul'));
    expect(candidats['Et']!.motVide, isTrue);
    expect(livres.length, greaterThan(60));
  });
}
