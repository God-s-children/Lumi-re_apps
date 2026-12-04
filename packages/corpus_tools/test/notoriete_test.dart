// LUM-025 : notoriété des versets à partir des références croisées
// d'OpenBible.info.
import 'dart:io';

import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/annotation/notoriete.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  final openbible = p.join(data, 'source', 'openbible');

  group('parsing', () {
    test('lit un extrait, en-tête et plage compris', () {
      final refs = lireReferencesCroisees([
        'From Verse\tTo Verse\tVotes\t#www.openbible.info CC-BY 2026-11-30',
        'Gen.1.1\tJohn.1.1-John.1.3\t393',
        'John.3.16\tRom.5.8\t-2',
        '',
      ]);
      expect(refs, hasLength(2));
      expect(refs.first.vers, 'John.1.1-John.1.3');
      expect(refs.first.votes, 393);
      expect(refs.last.votes, -2);
    });

    test('refuse une ligne illisible', () {
      expect(
        () => lireReferencesCroisees(['Gen.1.1\tJean 1:1\t3']),
        throwsFormatException,
      );
      expect(
        () => lireReferencesCroisees(['Gen.1.1\tJohn.1.1']),
        throwsFormatException,
      );
    });
  });

  group('notoriété brute', () {
    final segond = {
      for (var v = 1; v <= 3; v++) 'John.1.$v',
      'John.2.1',
      'John.2.2',
      'Ps.23.2',
    };

    test('une plage compte pour chacun de ses versets', () {
      final b = notorieteBrute(
        lireReferencesCroisees(['Gen.1.1\tJohn.1.1-John.1.3\t10']),
        versetsSegond: segond,
      );
      expect(b.votes, {'John.1.1': 10, 'John.1.2': 10, 'John.1.3': 10});
    });

    test('une plage qui change de chapitre', () {
      final b = notorieteBrute(
        lireReferencesCroisees([
          'Gen.1.1\tJohn.1.2-John.2.1\t4',
          'Gen.1.2\tJohn.1.3\t1',
        ]),
        versetsSegond: segond,
      );
      expect(b.votes, {'John.1.2': 4, 'John.1.3': 5, 'John.2.1': 4});
    });

    test('une plage qui change de livre', () {
      final b = notorieteBrute(
        lireReferencesCroisees([
          'Gen.1.1\tLev.27.33-Num.1.2\t3',
          'Gen.1.2\tLev.27.34\t1',
        ]),
        versetsSegond: {'Lev.27.33', 'Lev.27.34', 'Num.1.1', 'Num.1.2'},
      );
      expect(b.votes, {
        'Lev.27.33': 3,
        'Lev.27.34': 4,
        'Num.1.1': 3,
        'Num.1.2': 3,
      });
    });

    test('refuse une plage à l’envers', () {
      expect(
        () => notorieteBrute(
          lireReferencesCroisees(['Gen.1.1\tNum.1.1-Lev.27.34\t3']),
          versetsSegond: const {},
        ).votes,
        throwsFormatException,
      );
    });

    test('ignore les votes nuls ou négatifs', () {
      final b = notorieteBrute(
        lireReferencesCroisees([
          'Gen.1.1\tJohn.1.1\t0',
          'Gen.1.2\tJohn.1.1\t-3',
        ]),
        versetsSegond: segond,
      );
      expect(b.votes, isEmpty);
    });

    test('applique la correspondance KJV -> Segond', () {
      final b = notorieteBrute(
        lireReferencesCroisees(['Gen.1.1\tPs.23.1\t7', 'Gen.1.1\tActs.1.1\t2']),
        versetsSegond: segond,
        correspondance: {'Ps.23.1': 'Ps.23.2'},
      );
      expect(b.votes, {'Ps.23.2': 7});
      expect(b.ignorees, {'Acts.1.1': 1});
    });
  });

  group('centile par livre', () {
    test('bornes 0 et 1, ex aequo au rang moyen', () {
      final s = notorieteParLivre(
        {'Jude.1.1': 5, 'Jude.1.2': 1, 'Jude.1.3': 1, 'Obad.1.1': 0},
        ['Jude.1.1', 'Jude.1.2', 'Jude.1.3', 'Jude.1.4', 'Obad.1.1'],
      );
      expect(s['Jude.1.1'], 1);
      expect(s['Jude.1.4'], 0);
      expect(s['Jude.1.2'], closeTo(0.5, 1e-9));
      expect(s['Jude.1.3'], closeTo(0.5, 1e-9));
      // Un livre d'un seul verset éligible.
      expect(s['Obad.1.1'], 1);
    });
  });

  group('surcharges', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('notoriete'));
    tearDown(() => tmp.deleteSync(recursive: true));

    File ecrire(String contenu) =>
        File(p.join(tmp.path, 's.yaml'))..writeAsStringSync(contenu);

    test('lit une plage et l’applique', () {
      final s = lireSurcharges(
        ecrire(
          '- versets: Matt.6.9-Matt.6.10\n'
          '  notoriete: 0.99\n'
          '  commentaire: Notre Père\n',
        ),
      );
      final scores = {'Matt.6.9': 0.2, 'Matt.6.10': 0.4, 'Matt.6.11': 0.1};
      expect(appliquerSurcharges(scores, s), isEmpty);
      expect(scores, {'Matt.6.9': 0.99, 'Matt.6.10': 0.99, 'Matt.6.11': 0.1});
      expect(appliquerSurcharges({}, s), ['Matt.6.9', 'Matt.6.10']);
    });

    test('refuse une valeur hors bornes, sans commentaire ou en double', () {
      for (final contenu in [
        '- {versets: Matt.6.9, notoriete: 1.2, commentaire: x}',
        '- {versets: Matt.6.9, notoriete: -0.1, commentaire: x}',
        '- {versets: Matt.6.9, notoriete: 0.5, commentaire: ""}',
        '- {versets: Matt.6.9-Matt.7.1, notoriete: 0.5, commentaire: x}',
        '- {versets: Matt.6.9, notoriete: 0.5, commentaire: x}\n'
            '- {versets: Matt.6.8-Matt.6.9, notoriete: 0.5, commentaire: x}',
      ]) {
        expect(() => lireSurcharges(ecrire(contenu)), throwsFormatException);
      }
    });
  });

  group('données réelles', () {
    final fichierRefs = File(p.join(openbible, 'cross_references.txt'));

    test('cross_references.txt correspond à SHA256SUMS', () {
      final ligne = File(p.join(openbible, 'SHA256SUMS')).readAsLinesSync();
      expect(ligne, hasLength(1));
      final [somme, nom] = ligne.single.split(RegExp(r'\s+\*?'));
      expect(nom, 'cross_references.txt');
      expect(sha256.convert(fichierRefs.readAsBytesSync()).toString(), somme);
    });

    final regles = ReglesEligibilite(
      motsVides: lireLexique(File(p.join(data, 'lexiques', 'mots_vides.txt'))),
      negations: lireLexique(File(p.join(data, 'lexiques', 'negations.txt'))),
      nomsPropres: LexiqueNomsPropres.lire(
        File(p.join(data, 'lexiques', 'noms_propres.yaml')),
      ).formes.toSet(),
    );
    final versets = <(String, String)>[
      for (final f in Directory(
        p.join(data, 'source', 'fraLSG', 'usfm'),
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm')))
        for (final v in lireFichierUsfm(f)) (idDepuisRawVerse(v), v.texte),
    ];
    final statuts = regles.evaluerTout(
      versets,
      derogations: lireDerogations(
        File(p.join(data, 'regles', 'derogations_eligibilite.yaml')),
      ),
    );
    final eligibles = [
      for (final MapEntry(:key, :value) in statuts.entries)
        if (value.eligible) key,
    ];
    final brute = notorieteBrute(
      lireReferencesCroisees(fichierRefs.readAsLinesSync()),
      versetsSegond: statuts.keys.toSet(),
      correspondance: lireCorrespondance(
        File(p.join(openbible, 'correspondance_kjv.tsv')),
      ),
    );
    final scores = notorieteParLivre(brute.votes, eligibles);
    final inconnus = appliquerSurcharges(
      scores,
      lireSurcharges(File(p.join(data, 'regles', 'notoriete_surcharges.yaml'))),
    );

    test('toute cible correspond à un verset de la Segond', () {
      expect(brute.ignorees, isEmpty);
    });

    test('tous les versets éligibles ont un score entre 0 et 1', () {
      expect(scores.keys.toSet(), eligibles.toSet());
      expect(scores.values.every((s) => s >= 0 && s <= 1), isTrue);
    });

    test('Jean 3:16 et Genèse 1:1 dans les 5 % supérieurs de leur livre', () {
      expect(scores['John.3.16'], greaterThanOrEqualTo(0.95));
      expect(scores['Gen.1.1'], greaterThanOrEqualTo(0.95));
    });

    test('les surcharges portent sur des versets éligibles', () {
      expect(inconnus, isEmpty);
      expect(scores['Matt.6.9'], 0.99);
    });
  });
}
