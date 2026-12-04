// LUM-015 : contrôle d'intégrité et versification.
import 'dart:io';

import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/usfm/raw_verse.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Référence factice : Marc limité à 2 chapitres de 3 versets.
const reference = ReferenceVersification({
  'Mark': [3, 3],
});

/// Clés des anomalies concernant Marc (les 65 autres livres sont absents du
/// corpus factice).
Set<String> clesMarc(List<Anomalie> anomalies) => {
  for (final a in anomalies)
    if (a.cle.contains('Mark')) a.cle,
};

void main() {
  group('corpus factice', () {
    test('verset vide, doublon et chapitre manquant sont rejetés', () {
      final anomalies = verifierCorpus(const [
        RawVerse('MRK', 1, 1, 'Commencement.'),
        RawVerse('MRK', 1, 2, ''),
        RawVerse('MRK', 1, 3, 'Une voix.'),
        RawVerse('MRK', 1, 3, 'Une voix.'),
      ], reference);
      expect(
        clesMarc(anomalies),
        containsAll([
          'verset-vide:Mark.1.2',
          'doublon:Mark.1.3',
          'chapitre-manquant:Mark.2',
          'chapitres:Mark',
        ]),
      );
    });

    test('lacune, nombre de versets et chapitre en trop', () {
      final anomalies = verifierCorpus(const [
        RawVerse('MRK', 1, 1, 'a'),
        RawVerse('MRK', 1, 3, 'c'),
        RawVerse('MRK', 2, 1, 'a'),
        RawVerse('MRK', 2, 2, 'b'),
        RawVerse('MRK', 2, 3, 'c'),
        RawVerse('MRK', 3, 1, 'a'),
      ], reference);
      expect(
        clesMarc(anomalies),
        containsAll([
          'lacune:Mark.1.2',
          'versets:Mark.1',
          'chapitre-en-trop:Mark.3',
        ]),
      );
    });

    test('caractère hors liste et livre inconnu', () {
      final anomalies = verifierCorpus(const [
        RawVerse('MRK', 1, 1, 'Verset 7'),
        RawVerse('TOB', 1, 1, 'Tobie'),
      ], reference);
      final cles = anomalies.map((a) => a.cle);
      expect(cles, contains('caractere:U+0037:Mark.1.1'));
      expect(cles, contains('livre-inconnu:TOB'));
    });

    test('un livre absent est signalé', () {
      final cles = verifierCorpus(const [], reference).map((a) => a.cle);
      expect(cles, contains('livre-manquant:Gen'));
      expect(cles, contains('livre-manquant:Rev'));
    });

    test('ponctuation de la Segond autorisée', () {
      final anomalies = verifierCorpus(const [
        RawVerse('MRK', 1, 1, 'L’Éternel: «Œuvre»… — [oui]; (non)! “je suis”?'),
      ], reference);
      expect(anomalies.where((a) => a.cle.startsWith('caractere')), isEmpty);
    });
  });

  group('justifications', () {
    late Directory dossier;
    setUp(() => dossier = Directory.systemTemp.createTempSync('versif'));
    tearDown(() => dossier.deleteSync(recursive: true));

    test('seules les clés de la section « Anomalies acceptées » comptent', () {
      final md = File(p.join(dossier.path, 'versification.md'))
        ..writeAsStringSync('''
# Versification

| `pas-ici:Mark.1` | hors section |

## Anomalies acceptées

| Clé | Justification |
| --- | --- |
| `lacune:Mark.1.2` | verset absent de l'édition 1910 |

## Autre section

| `pas-ici-non-plus:Mark.2` | hors section |
''');
      expect(lireAnomaliesAcceptees(md), {'lacune:Mark.1.2'});
    });

    test('une anomalie justifiée ne fait pas échouer', () {
      const resultat = ResultatVerification(
        anomalies: [Anomalie('lacune:Mark.1.2', 'Mark.1.2 manque')],
        acceptees: {'lacune:Mark.1.2', 'doublon:Mark.9.9'},
        nombreVersets: 2,
      );
      expect(resultat.ok, isTrue);
      expect(resultat.justificationsInutiles, ['doublon:Mark.9.9']);
      expect(resultat.rapport(), contains('Anomalies non justifiées : 0'));
    });

    test('une anomalie non justifiée fait échouer', () {
      const resultat = ResultatVerification(
        anomalies: [Anomalie('doublon:Mark.1.3', 'Mark.1.3 en double')],
        acceptees: {},
        nombreVersets: 4,
      );
      expect(resultat.ok, isFalse);
      expect(resultat.rapport(), contains('`doublon:Mark.1.3`'));
    });
  });

  group('Segond 1910 du dépôt', () {
    final racine = trouverRacine(Directory.current);
    final reference = ReferenceVersification.lire(
      File(
        p.join(racine.path, 'data', 'source', 'versification_reference.txt'),
      ),
    );

    test('la référence suit la section 3.4 f : 66 livres, 1 189 chapitres', () {
      expect(
        reference.versetsParChapitre.keys.toSet(),
        codesLivres.map((l) => l.osis).toSet(),
      );
      for (final livre in codesLivres) {
        expect(
          reference.versetsParChapitre[livre.osis],
          hasLength(livre.chapitres),
          reason: livre.osis,
        );
      }
      expect(codesLivres.fold<int>(0, (s, l) => s + l.chapitres), 1189);
      expect(livreDepuisOsis('Joel').chapitres, 3);
      expect(livreDepuisOsis('Mal').chapitres, 4);
      expect(reference.versetsParChapitre['3John'], [15]);
    });

    test('aucune anomalie non justifiée (critère de LUM-015)', () {
      final resultat = verifierDepot(racine);
      expect(resultat.nombreVersets, 31170);
      expect(
        resultat.nonJustifiees,
        isEmpty,
        reason: resultat.nonJustifiees.join('\n'),
      );
      expect(resultat.justificationsInutiles, isEmpty);
    });

    test('deux exécutions donnent le même rapport', () {
      expect(verifierDepot(racine).rapport(), verifierDepot(racine).rapport());
    });
  });
}
