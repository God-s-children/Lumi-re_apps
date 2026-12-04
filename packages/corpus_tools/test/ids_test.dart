// LUM-012 : identifiants OSIS des versets.
import 'dart:io';

import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/usfm/raw_verse.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// `dart test` s'exécute depuis packages/corpus_tools.
final String dossierSource = p.normalize(
  p.join(Directory.current.path, '..', '..', 'data', 'source'),
);

/// Lit les 66 livres de la Segond et attribue les identifiants.
List<String> idsDuCorpus() {
  final fichiers =
      Directory(p.join(dossierSource, 'fraLSG', 'usfm'))
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.usfm'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final versets = [for (final f in fichiers) ...lireFichierUsfm(f)];
  final retires = lireIdsRetires(
    File(p.join(dossierSource, 'ids_retires.txt')),
  );
  return attribuerIds(versets, retires: retires).keys.toList();
}

void main() {
  group('table des codes', () {
    test('couvre les 66 livres, rangs 1 à 66, codes uniques', () {
      expect(codesLivres, hasLength(66));
      expect(codesLivres.map((l) => l.rang), List.generate(66, (i) => i + 1));
      expect(codesLivres.map((l) => l.usfm).toSet(), hasLength(66));
      expect(codesLivres.map((l) => l.osis).toSet(), hasLength(66));
    });

    test('exemples du document des tickets', () {
      expect(livreDepuisUsfm('GEN').osis, 'Gen');
      expect(livreDepuisUsfm('MRK').osis, 'Mark');
      expect(livreDepuisUsfm('PSA').osis, 'Ps');
      expect(livreDepuisUsfm('1JN').osis, '1John');
      expect(livreDepuisUsfm('REV').rang, 66);
      expect(livreDepuisOsis('Mark').rang, 41);
    });

    test('un code inconnu est refusé', () {
      expect(() => livreDepuisUsfm('TOB'), throwsArgumentError);
      expect(() => livreDepuisOsis('Marc'), throwsArgumentError);
    });
  });

  group('identifiants', () {
    test('format Livre.chapitre.verset', () {
      expect(idVerset('Mark', 4, 39), 'Mark.4.39');
      expect(
        idDepuisRawVerse(const RawVerse('1JN', 4, 8, 'Dieu est amour.')),
        '1John.4.8',
      );
      expect(formatIdVerset.hasMatch('Mark.4.39'), isTrue);
      expect(formatIdVerset.hasMatch('Mark.04.39'), isFalse);
      expect(formatIdVerset.hasMatch('MRK.4.39'), isFalse);
      expect(formatIdVerset.hasMatch('Mark.4'), isFalse);
    });

    test('chapitre ou verset nul refusé', () {
      expect(() => idVerset('Mark', 0, 1), throwsArgumentError);
      expect(() => idVerset('Mark', 1, 0), throwsArgumentError);
    });

    test('ordre numérique : Marc 4:39 donne 41004039', () {
      expect(ordreNumerique('Mark', 4, 39), 41004039);
      expect(ordreNumerique('Gen', 1, 1), 1001001);
      expect(ordreNumerique('Rev', 22, 21), 66022021);
    });

    test('un doublon est refusé', () {
      const v = RawVerse('MRK', 4, 39, 'Silence!');
      expect(() => attribuerIds([v, v]), throwsStateError);
    });

    test('un identifiant retiré ne peut pas être réutilisé', () {
      const v = RawVerse('MRK', 4, 39, 'Silence!');
      expect(() => attribuerIds([v], retires: {'Mark.4.39'}), throwsStateError);
    });
  });

  group('registre des identifiants retirés', () {
    test('le registre du dépôt se lit sans erreur', () {
      final registre = File(p.join(dossierSource, 'ids_retires.txt'));
      expect(registre.existsSync(), isTrue);
      expect(() => lireIdsRetires(registre), returnsNormally);
    });

    test('commentaires ignorés, ligne mal formée refusée', () {
      final dossier = Directory.systemTemp.createTempSync('ids_retires');
      addTearDown(() => dossier.deleteSync(recursive: true));
      final bon = File(p.join(dossier.path, 'bon.txt'))
        ..writeAsStringSync('# commentaire\n\nMark.16.21  raison\n');
      expect(lireIdsRetires(bon), {'Mark.16.21'});
      final mauvais = File(p.join(dossier.path, 'mauvais.txt'))
        ..writeAsStringSync('Marc 16:21\n');
      expect(() => lireIdsRetires(mauvais), throwsFormatException);
    });
  });

  group('corpus Segond 1910', () {
    test('identifiants uniques, bien formés, couvrant les 66 livres', () {
      final ids = idsDuCorpus();
      expect(ids.toSet(), hasLength(ids.length));
      for (final id in ids) {
        expect(formatIdVerset.hasMatch(id), isTrue, reason: id);
      }
      expect(
        ids.map((id) => id.split('.').first).toSet(),
        codesLivres.map((l) => l.osis).toSet(),
      );
      expect(
        ids,
        containsAll(['Gen.1.1', 'Mark.4.39', 'John.3.16', 'Rev.22.21']),
      );
    });

    test('identiques d’une exécution à l’autre', () {
      expect(idsDuCorpus(), idsDuCorpus());
    });
  });
}
