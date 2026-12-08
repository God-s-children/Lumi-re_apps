// LUM-023 : règles d'éligibilité des versets.
import 'dart:io';

import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  final lexiqueNoms = LexiqueNomsPropres.lire(
    File(p.join(data, 'lexiques', 'noms_propres.yaml')),
  );
  final regles = ReglesEligibilite(
    motsVides: lireLexique(File(p.join(data, 'lexiques', 'mots_vides.txt'))),
    negations: lireLexique(File(p.join(data, 'lexiques', 'negations.txt'))),
    nomsPropres: lexiqueNoms.formes.toSet(),
    nomsPropresCandidats: lexiqueNoms.formesCandidats.toSet(),
  );
  final derogations = lireDerogations(
    File(p.join(data, 'regles', 'derogations_eligibilite.yaml')),
  );
  final versets = textesVersets(data);
  final statuts = regles.evaluerTout(versets, derogations: derogations);

  group('règles', () {
    test('trop peu de mots porteurs', () {
      final s = regles.evaluer('Et il le dit.');
      expect(s.eligible, isFalse);
      expect(s.motif, MotifExclusion.tropCourt);
    });

    test('généalogie : « engendra »', () {
      expect(
        regles.evaluer('Seth, âgé de cent cinq ans, engendra Énosch.').motif,
        MotifExclusion.genealogie,
      );
    });

    test('dénombrement : « … mille … cents »', () {
      expect(
        regles
            .evaluer(
              'Ceux de la tribu de Ruben furent quarante-six mille cinq cents.',
            )
            .motif,
        MotifExclusion.denombrement,
      );
    });

    test('trop de noms propres', () {
      final s = regles.evaluer(
        'Ruben, Siméon, Lévi, Juda, Zabulon et Issacar partirent.',
      );
      expect(s.motif, isIn([MotifExclusion.nomsPropres, MotifExclusion.liste]));
      expect(s.eligible, isFalse);
    });

    test('un verset ordinaire est éligible, sans motif', () {
      final s = regles.evaluer(
        'Il se réveilla, menaça le vent, et dit à la mer: Silence! tais-toi!',
      );
      expect(s.eligible, isTrue);
      expect(s.motif, isNull);
    });
  });

  group('dérogations', () {
    test('un verset forcé éligible ou non éligible', () {
      final r = regles.evaluerTout(
        const [
          ('A.1.1', 'Jésus pleura.'),
          ('A.1.2', 'Il se réveilla, menaça le vent, et dit à la mer.'),
        ],
        derogations: const {
          'A.1.1': (eligible: true, commentaire: 'verset connu'),
          'A.1.2': (eligible: false, commentaire: 'test'),
        },
      );
      expect(r['A.1.1']!.eligible, isTrue);
      expect(r['A.1.1']!.motif, isNull);
      expect(r['A.1.1']!.derogation, 'verset connu');
      expect(r['A.1.2']!.eligible, isFalse);
      expect(r['A.1.2']!.motif, MotifExclusion.derogation);
    });

    test('commentaire obligatoire, pas de doublon', () {
      final dossier = Directory.systemTemp.createTempSync('derog');
      addTearDown(() => dossier.deleteSync(recursive: true));
      final sansCommentaire = File(p.join(dossier.path, 'a.yaml'))
        ..writeAsStringSync('- {verset: John.11.35, eligible: true}\n');
      expect(() => lireDerogations(sansCommentaire), throwsFormatException);
      final double = File(p.join(dossier.path, 'b.yaml'))
        ..writeAsStringSync(
          '- {verset: John.11.35, eligible: true, commentaire: a}\n'
          '- {verset: John.11.35, eligible: false, commentaire: b}\n',
        );
      expect(() => lireDerogations(double), throwsFormatException);
    });

    test('les dérogations du dépôt portent sur des versets existants', () {
      final ids = {for (final (id, _) in versets) id};
      for (final verset in derogations.keys) {
        expect(ids, contains(verset));
      }
    });
  });

  group('Segond 1910', () {
    test('chaque verset a un statut, et un motif s’il est exclu', () {
      expect(statuts, hasLength(versets.length));
      for (final MapEntry(key: id, value: s) in statuts.entries) {
        expect(s.eligible, s.motif == null, reason: id);
      }
    });

    test('Jean 3:16, Genèse 1:1 et Psaume 23:1 sont éligibles', () {
      for (final id in ['John.3.16', 'Gen.1.1', 'Ps.23.1', 'Mark.4.39']) {
        expect(statuts[id]!.eligible, isTrue, reason: id);
      }
    });

    test('Jean 11:35 est éligible grâce à sa dérogation', () {
      expect(statuts['John.11.35']!.eligible, isTrue);
      expect(regles.evaluer('Jésus pleura.').eligible, isFalse);
    });

    // Genèse 11:1-9 est le récit de Babel : seule la généalogie de
    // Genèse 11:10-32 est comptée.
    //
    // Le ratio 50 % n'utilise que les formes validées (hors a_verifier).
    // Les listes de nations (Gn 10, 36, 1 Chr) ont encore beaucoup de
    // toponymes a_verifier : le seuil y est donc plus bas jusqu'à la
    // relecture J2.
    final passages = <String, (double, bool Function(String, int, int))>{
      'Genèse 5': (0.9, (l, c, v) => l == 'Gen' && c == 5),
      'Genèse 10': (0.75, (l, c, v) => l == 'Gen' && c == 10),
      'Genèse 11:10-32': (0.9, (l, c, v) => l == 'Gen' && c == 11 && v >= 10),
      'Genèse 36': (0.85, (l, c, v) => l == 'Gen' && c == 36),
      '1 Chroniques 1 à 9': (0.8, (l, c, v) => l == '1Chr' && c <= 9),
    };
    passages.forEach((nom, config) {
      final (seuil, dansLePassage) = config;
      test(
        'généalogies de $nom exclues à plus de ${(seuil * 100).round()} %',
        () {
          final dedans = [
            for (final MapEntry(key: id, value: s) in statuts.entries)
              if (dansLePassage(
                id.split('.')[0],
                int.parse(id.split('.')[1]),
                int.parse(id.split('.')[2]),
              ))
                s,
          ];
          final exclus = dedans.where((s) => !s.eligible).length;
          expect(
            exclus / dedans.length,
            greaterThan(seuil),
            reason: '$exclus / ${dedans.length}',
          );
        },
      );
    });

    test('rapport livre par livre', () {
      final rapport = rapportEligibilite(statuts, [
        for (final l in codesLivres) l.osis,
      ]);
      expect(rapport, contains('| Gen | 1533 |'));
      expect(rapport, contains('**Total**'));
      expect(rapport, contains('| Rev |'));
    });

    test('la grande majorité des versets reste éligible', () {
      final eligibles = statuts.values.where((s) => s.eligible).length;
      expect(eligibles / statuts.length, greaterThan(0.85));
    });
  });
}
