// LUM-031 : pré-annotateur des entités (règles de contexte).
import 'dart:io';

import 'package:corpus_tools/annotation/annotations.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/annotation/preannotation.dart';
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// Règles écrites en YAML, pour les tests.
List<Regle> regles(String yaml) => [
  for (final e in loadYaml(yaml) as YamlList) Regle.depuisYaml(e as YamlMap),
];

const List<EntiteFormes> deuxJean = [
  ('PERS:jean-baptiste', ['Jean', 'Jean-Baptiste']),
  ('PERS:jean-apotre', ['Jean']),
  ('LIEU:jourdain', ['Jourdain']),
];

void main() {
  group('moteur (031a)', () {
    test('une seule candidate : confiance 1', () {
      final r = preannoter(
        versets: const [('Mark.1.5', 'dans le fleuve du Jourdain.')],
        entites: deuxJean,
        formesLexique: const {},
        regles: const [],
      );
      expect(r.propositions.single.entite, 'LIEU:jourdain');
      expect(r.propositions.single.confiance, 1.0);
    });

    test('deux candidates sans règle : 0,5, à vérifier', () {
      final r = preannoter(
        versets: const [('Mark.9.38', 'Jean lui dit: Maître.')],
        entites: deuxJean,
        formesLexique: const {},
        regles: const [],
      );
      final m = r.propositions.single;
      expect(m.confiance, 0.5);
      expect(m.aVerifier, isTrue);
      expect(m.entite, 'PERS:jean-baptiste', reason: 'ordre de entites.yaml');
    });

    test('mots dans une fenêtre de versets', () {
      final rs = regles('''
- {forme: Jean, entite: PERS:jean-baptiste, poids: 10, fenetre: 1, mots: [baptême]}
''');
      final r = preannoter(
        versets: const [
          ('Mark.1.4', 'Il prêchait le baptême.'),
          ('Mark.1.5', 'Jean parut.'),
          ('Mark.1.6', 'Rien.'),
          ('Mark.1.7', 'Jean dit.'),
        ],
        entites: deuxJean,
        formesLexique: const {},
        regles: rs,
      );
      expect(r.propositions[0].entite, 'PERS:jean-baptiste');
      expect(r.propositions[0].confiance, 0.92);
      expect(
        r.propositions[1].scores['PERS:jean-baptiste'],
        0,
        reason: 'hors de la fenêtre',
      );
    });

    test('suivi_de, precede_de, entites et toujours', () {
      final rs = regles('''
- {forme: Jean, entite: PERS:jean-apotre, poids: 100, precede_de: "Jacques et "}
- {forme: Jean, entite: PERS:jean-baptiste, poids: 100, suivi_de: " baptisait"}
- {forme: Jean, entite: PERS:jean-baptiste, poids: 10, entites: [LIEU:jourdain]}
- {forme: Jean, entite: PERS:jean-apotre, poids: 3, toujours: true}
''');
      final r = preannoter(
        versets: const [
          ('Mark.1.1', 'Pierre, Jacques et Jean.'),
          ('Mark.1.2', 'Jean baptisait.'),
          ('Mark.1.3', 'Jean, au Jourdain.'),
        ],
        entites: deuxJean,
        formesLexique: const {},
        regles: rs,
      );
      final jean = r.propositions.where((m) => m.forme == 'Jean').toList();
      expect(jean.map((m) => m.entite), [
        'PERS:jean-apotre',
        'PERS:jean-baptiste',
        'PERS:jean-baptiste',
      ]);
      expect(jean[0].scores, {
        'PERS:jean-baptiste': 0,
        'PERS:jean-apotre': 103,
      });
    });

    test('règle invalide : zéro ou deux déclencheurs, poids nul', () {
      expect(
        () => regles('- {forme: Jean, entite: PERS:x, poids: 1}\n'),
        throwsFormatException,
      );
      expect(
        () => regles(
          '- {forme: Jean, entite: PERS:x, poids: 1, toujours: true, '
          'mots: [a]}\n',
        ),
        throwsFormatException,
      );
      expect(
        () => regles(
          '- {forme: Jean, entite: PERS:x, poids: 0, toujours: true}\n',
        ),
        throwsFormatException,
      );
    });

    test('héritage dans le chapitre, pas au-delà', () {
      final rs = regles('''
- {forme: Jean, entite: PERS:jean-apotre, poids: 100, precede_de: "Jacques et "}
''');
      final r = preannoter(
        versets: const [
          ('Mark.9.2', 'Pierre, Jacques et Jean.'),
          ('Mark.9.38', 'Jean lui dit.'),
          ('Mark.10.1', 'Jean partit.'),
        ],
        entites: deuxJean,
        formesLexique: const {},
        regles: rs,
      );
      expect(r.propositions[1].entite, 'PERS:jean-apotre');
      expect(r.propositions[1].confiance, seuilConfiance);
      expect(r.propositions[1].heritee, 'Mark.9.2');
      expect(r.propositions[2].confiance, 0.5, reason: 'autre chapitre');
    });

    test('occurrences et forme du lexique sans entité', () {
      final r = preannoter(
        versets: const [('Mark.1.1', 'Jean et Jean virent Nathan.')],
        entites: deuxJean,
        formesLexique: const {'Nathan'},
        regles: const [],
      );
      expect(r.propositions.map((m) => m.occurrence), [1, 2]);
      expect(r.sansEntite, [('Mark.1.1', 'Nathan')]);
    });

    test('mentions.yaml : les décisions du relecteur sont gardées', () {
      final r = preannoter(
        versets: const [('Mark.1.1', 'Jean et Jean.')],
        entites: deuxJean,
        formesLexique: const {},
        regles: const [],
      );
      final existantes = [
        for (final e in loadYaml('''
- {verset: Mark.1.1, forme: Jean, occurrence: 2, entite: PERS:jean-apotre, statut: corrige, confiance: 0.5}
- {verset: Mark.1.1, forme: Jean, occurrence: 1, entite: PERS:jean-apotre, statut: propose, confiance: 0.5}
''') as YamlList)
          e as YamlMap,
      ];
      final lignes = mentionsEnYaml(
        r.propositions,
        existantes: existantes,
      ).split('\n').where((l) => l.startsWith('- ')).toList();
      expect(lignes, [
        '- {verset: Mark.1.1, forme: "Jean", occurrence: 1, '
            'entite: PERS:jean-baptiste, statut: propose, confiance: 0.5}',
        '- {verset: Mark.1.1, forme: "Jean", occurrence: 2, '
            'entite: PERS:jean-apotre, statut: corrige, confiance: 0.5}',
      ]);
    });
  });

  group('lieu près d’une filiation (#246)', () {
    final racine = trouverRacine(Directory.current);
    final versetsGen = {
      for (final v in textesVersets(p.join(racine.path, 'data'), livre: 'Gen'))
        v.$1: v.$2,
    };

    test('Gen.41.52 : le nom d’Éphraïm ne touche aucune filiation', () {
      final texte = versetsGen['Gen.41.52']!;
      expect(texte, contains('nom d’Éphraïm'));
      final r = preannoter(
        versets: [('Gen.41.52', texte)],
        entites: const [
          ('LIEU:ephraim', ['Éphraïm']),
        ],
        formesLexique: const {},
        regles: const [],
      );
      final m = r.propositions.single;
      expect(m.entite, 'LIEU:ephraim');
      expect(m.confiance, 1.0);
      expect(m.aVerifier, isFalse);
    });

    test('Gen.12.6 : Sichem la ville garde sa confiance', () {
      final texte = versetsGen['Gen.12.6']!;
      final r = preannoter(
        versets: [('Gen.12.6', texte)],
        entites: const [
          ('LIEU:sichem', ['Sichem']),
        ],
        formesLexique: const {},
        regles: const [],
      );
      final m = r.propositions.single;
      expect(m.entite, 'LIEU:sichem');
      expect(m.confiance, 1.0);
      expect(m.aVerifier, isFalse);
    });

    test('Gen.50.23 : un lieu juste après « fils d’ » passe à 0,5', () {
      final texte = versetsGen['Gen.50.23']!;
      final r = preannoter(
        versets: [('Gen.50.23', texte)],
        entites: const [
          ('LIEU:ephraim', ['Éphraïm']),
        ],
        formesLexique: const {},
        regles: const [],
      );
      final m = r.propositions.single;
      expect(m.entite, 'LIEU:ephraim');
      expect(m.confiance, 0.5);
      expect(m.aVerifier, isTrue);
      final csv = aVerifierEnCsv(r.propositions, {'Gen.50.23': texte});
      expect(csv, contains('Gen.50.23,Éphraïm,1,LIEU:ephraim,0.5,'));
    });

    test('« fils de » plus loin dans le verset ne baisse pas le lieu', () {
      final r = preannoter(
        versets: const [
          (
            'Gen.12.6',
            'Jacob, fils de Isaac, alla jusqu’au lieu nommé Sichem.',
          ),
        ],
        entites: const [
          ('LIEU:sichem', ['Sichem']),
        ],
        formesLexique: const {},
        regles: const [],
      );
      expect(r.propositions.single.confiance, 1.0);
    });

    test('une personne à côté de « fils de » garde sa confiance', () {
      final r = preannoter(
        versets: const [('Gen.50.23', 'les fils d’Éphraïm')],
        entites: const [
          ('PERS:ephraim', ['Éphraïm']),
        ],
        formesLexique: const {},
        regles: const [],
      );
      expect(r.propositions.single.entite, 'PERS:ephraim');
      expect(r.propositions.single.confiance, 1.0);
    });

    test('« engendra » juste avant le lieu baisse la confiance', () {
      final r = preannoter(
        versets: const [('Gen.10.1', 'Cusch engendra Séba.')],
        entites: const [
          ('LIEU:seba', ['Séba']),
        ],
        formesLexique: const {},
        regles: const [],
      );
      expect(r.propositions.single.confiance, 0.5);
      expect(r.propositions.single.aVerifier, isTrue);
    });
  });

  group('Marc (031b)', () {
    final racine = trouverRacine(Directory.current);
    final versets = <(String, String)>[
      for (final f in Directory(
        p.join(racine.path, 'data', 'source', 'fraLSG', 'usfm'),
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm')))
        for (final v in lireFichierUsfm(f))
          if (livreDepuisUsfm(v.livreUsfm).osis == 'Mark')
            (idDepuisRawVerse(v), v.texte),
    ];
    final lexiques = p.join(racine.path, 'data', 'lexiques');
    final formesLexique = {
      ...LexiqueNomsPropres.lire(File(p.join(lexiques, 'noms_propres.yaml')))
          .formes,
      ...File(p.join(lexiques, 'titres_divins.txt'))
          .readAsLinesSync()
          .where((l) => l.trim().isNotEmpty),
    };
    final motsVides = lireLexique(File(p.join(lexiques, 'mots_vides.txt')));
    final dossier = Directory(
      p.join(racine.path, 'data', 'annotations', 'Mark'),
    );
    final fichierRegles = File(
      p.join(racine.path, 'data', 'regles', 'regles_preannotation.yaml'),
    );
    ResultatPreannotation executer() => preannoter(
      versets: versets,
      entites: lireFormesEntites(File(p.join(dossier.path, 'entites.yaml'))),
      formesLexique: formesLexique,
      regles: lireRegles(fichierRegles, livre: 'Mark'),
      motsVides: motsVides,
    );

    final chrono = Stopwatch()..start();
    final resultat = executer();
    final duree = chrono.elapsed;
    Proposition mention(String verset, String forme, [int occurrence = 1]) =>
        resultat.propositions.firstWhere(
          (m) =>
              m.verset == verset &&
              m.forme == forme &&
              m.occurrence == occurrence,
        );

    test('tout Marc en moins d’une minute', () {
      expect(duree, lessThan(const Duration(minutes: 1)));
    });

    test('toutes les mentions ont une proposition', () {
      expect(resultat.sansEntite, isEmpty);
      expect(resultat.propositions.length, greaterThan(500));
    });

    test('Marc 1:4 : Jean-Baptiste', () {
      final m = mention('Mark.1.4', 'Jean');
      expect(m.entite, 'PERS:jean-baptiste');
      expect(m.aVerifier, isFalse);
    });

    test('Marc 1:19 : Jean l’apôtre', () {
      final m = mention('Mark.1.19', 'Jean');
      expect(m.entite, 'PERS:jean-apotre');
      expect(m.aVerifier, isFalse);
    });

    test('Marc 6:14 : Hérode Antipas', () {
      final m = mention('Mark.6.14', 'Hérode');
      expect(m.entite, 'PERS:herode-antipas');
      expect(m.confiance, 1.0);
    });

    test('Marc 15:40 : les deux Marie et Jacques le mineur', () {
      expect(mention('Mark.15.40', 'Marie').entite, 'PERS:marie-de-magdala');
      expect(
        mention('Mark.15.40', 'Marie', 2).entite,
        'PERS:marie-mere-de-jacques',
      );
      expect(mention('Mark.15.40', 'Jacques').entite, 'PERS:jacques-le-mineur');
    });

    test('un cas sans règle applicable est sous 0,9 et listé à part', () {
      final m = mention('Mark.1.3', 'Seigneur');
      expect(m.confiance, lessThan(seuilConfiance));
      final csv = aVerifierEnCsv(resultat.propositions, {
        for (final (id, texte) in versets) id: texte,
      });
      expect(csv, contains('Mark.1.3,Seigneur,1,'));
    });

    test('deux exécutions donnent la même sortie', () {
      expect(
        mentionsEnYaml(executer().propositions),
        mentionsEnYaml(resultat.propositions),
      );
    });

    test('LUM-031c : propositions acceptées sans correction', () {
      final relues = <String, YamlMap>{
        for (final e in loadYaml(
          File(p.join(dossier.path, 'mentions.yaml')).readAsStringSync(),
        ) as YamlList)
          if (e is YamlMap)
            '${e['verset']}|${e['forme']}|${e['occurrence']}': e,
      };
      var acceptees = 0;
      final ecarts = <String>[];
      final retirees = <String>[];
      for (final prop in resultat.propositions) {
        final cle = '${prop.verset}|${prop.forme}|${prop.occurrence}';
        final relue = relues[cle];
        if (relue == null) {
          retirees.add(cle);
        } else if (relue['entite'] == prop.entite) {
          acceptees++;
        } else {
          ecarts.add('$cle ${prop.entite} → ${relue['entite']}');
        }
      }
      expect(resultat.propositions, hasLength(577));
      expect(relues, hasLength(575));
      expect(acceptees, 570);
      // Le mot désigne quelqu'un d'autre : Pierre (8:33), Jean-Baptiste (9:13).
      expect(retirees, ['Mark.8.33|Satan|1', 'Mark.9.13|Élie|1']);
      expect(ecarts, [
        'Mark.1.3|Seigneur|1 PERS:jesus → PERS:dieu',
        'Mark.5.19|Seigneur|1 PERS:jesus → PERS:dieu',
        'Mark.11.9|Seigneur|1 PERS:jesus → PERS:dieu',
        'Mark.12.11|Seigneur|1 PERS:jesus → PERS:dieu',
        'Mark.13.20|Seigneur|1 PERS:jesus → PERS:dieu',
      ]);
    });

    test('la sortie passe le contrôle des annotations (LUM-030)', () {
      final copie = Directory.systemTemp.createTempSync('marc');
      addTearDown(() => copie.deleteSync(recursive: true));
      final livre = Directory(p.join(copie.path, 'Mark'))..createSync();
      for (final nom in ['livre.yaml', 'entites.yaml']) {
        File(p.join(dossier.path, nom)).copySync(p.join(livre.path, nom));
      }
      File(p.join(livre.path, 'mentions.yaml'))
          .writeAsStringSync(mentionsEnYaml(resultat.propositions));
      expect(
        verifierAnnotationsLivre(livre, versets).map((e) => '$e'),
        isEmpty,
      );
    });
  });
}
