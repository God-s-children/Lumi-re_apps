// LUM-032 : pré-annotateur des locuteurs et des péricopes.
import 'dart:io';

import 'package:corpus_tools/annotation/annotations.dart';
import 'package:corpus_tools/annotation/preannotation_locuteurs.dart';
import 'package:corpus_tools/annotation/preannotation_pericopes.dart';
import 'package:corpus_tools/annotation/structure_usfm.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// `dart test` s'exécute depuis packages/corpus_tools.
final String racine = p.normalize(p.join(Directory.current.path, '..', '..'));

/// Parole de la proposition [x] dans [textes].
String parole(PropositionLocuteur x, Map<String, String> textes) =>
    textes[x.verset]!.substring(x.debut, x.fin);

Mention mention(String verset, String forme, String entite, [int n = 1]) =>
    (verset: verset, forme: forme, occurrence: n, entite: entite);

void main() {
  group('structure USFM', () {
    const usfm = r'''
\id MRK
\c 1
\s1 Un titre
\p
\v 1 Jésus \w dit|strong="G1"\w*: \wj Venez \w et|strong="G2"\w* voyez.\wj* Ils vinrent.
\v 2 Il reprit: \wj Le début
\v 3 et la fin.\wj* Fin.
\p
\v 4 Rien.
''';

    test('paroles de Jésus alignées sur le texte du parseur', () {
      final s = lireStructureUsfm(usfm);
      final textes = {
        for (final v in parseUsfm(usfm)) idDepuisRawVerse(v): v.texte,
      };
      String plage(String id, int k) {
        final (d, f) = s[id]!.parolesJesus[k];
        return textes[id]!.substring(d, f);
      }

      expect(plage('Mark.1.1', 0), 'Venez et voyez.');
      // Une parole sur deux versets : une plage dans chacun.
      expect(plage('Mark.1.2', 0), 'Le début');
      expect(plage('Mark.1.3', 0), 'et la fin.');
      expect(s['Mark.1.4']?.parolesJesus ?? const [], isEmpty);
    });

    test('paragraphes et titres de section', () {
      final s = lireStructureUsfm(usfm);
      expect(s['Mark.1.1']!.debutParagraphe, isTrue);
      expect(s['Mark.1.1']!.titreSection, 'Un titre');
      expect(s['Mark.1.2']?.debutParagraphe ?? false, isFalse);
      expect(s['Mark.1.4']!.debutParagraphe, isTrue);
      expect(s['Mark.1.4']!.titreSection, isNull);
    });
  });

  group('règles des locuteurs', () {
    ResultatLocuteurs lancer(
      List<(String, String)> versets,
      List<Mention> mentions,
    ) => preannoterLocuteurs(
      versets: versets,
      structure: const {},
      mentions: mentions,
    );

    test('sujet nommé juste avant le verbe : 0,9', () {
      const v = [('Mark.9.38', 'Jean lui dit: Maître, nous avons vu.')];
      final r = lancer(v, [mention('Mark.9.38', 'Jean', 'PERS:jean-apotre')]);
      final x = r.propositions.single;
      expect(x.entite, 'PERS:jean-apotre');
      expect(x.confiance, 0.9);
      expect(
        parole(x, {for (final (i, t) in v) i: t}),
        'Maître, nous avons vu.',
      );
    });

    test('un nom cité dans une parole ne devient pas locuteur', () {
      const v = [
        (
          'Mark.6.15',
          "D'autres disaient: C'est Élie. Et d'autres disaient: Non.",
        ),
      ];
      final r = lancer(v, [mention('Mark.6.15', 'Élie', 'PERS:elie')]);
      expect(r.propositions, isEmpty);
      expect(r.sansLocuteur, hasLength(2));
    });

    test('verbe au pluriel : exclu_qui, sujet de la même phrase seulement', () {
      const v = [
        ('Mark.10.35', 'Jacques et Jean lui dirent: Maître.'),
        ('Mark.15.14', 'Pilate leur dit: Quoi? Et ils crièrent: Non!'),
      ];
      final r = lancer(v, [
        mention('Mark.10.35', 'Jean', 'PERS:jean-apotre'),
        mention('Mark.15.14', 'Pilate', 'PERS:pilate'),
      ]);
      final pluriel = r.propositions.firstWhere(
        (x) => x.verset == 'Mark.10.35',
      );
      expect(pluriel.excluQui, isTrue);
      expect(pluriel.confiance, 0.5);
      expect(
        r.propositions.where((x) => x.verset == 'Mark.15.14').single.entite,
        'PERS:pilate',
      );
      expect(r.sansLocuteur.single.verset, 'Mark.15.14');
    });

    test('« il dit » : dernière personne nommée avant, à vérifier', () {
      const v = [
        ('Mark.5.2', 'Jésus sortit de la barque.'),
        ('Mark.5.3', 'Et il dit: Sors de cet homme.'),
      ];
      final r = lancer(v, [mention('Mark.5.2', 'Jésus', 'PERS:jesus')]);
      expect(r.propositions.single.entite, 'PERS:jesus');
      expect(r.propositions.single.confiance, 0.5);
      expect(r.propositions.single.aVerifier, isTrue);
    });

    test('participe « disant » : confiance 0,5', () {
      const v = [('Mark.2.12', 'Ils glorifiaient Dieu, disant: Jamais!')];
      final r = lancer(v, [mention('Mark.2.12', 'Dieu', 'PERS:dieu')]);
      expect(r.propositions.single.confiance, 0.5);
    });
  });

  group('Marc (données réelles)', () {
    final fichier =
        Directory(p.join(racine, 'data', 'source', 'fraLSG', 'usfm'))
            .listSync()
            .whereType<File>()
            .firstWhere((f) => p.basename(f.path).contains('MRK'));
    final usfm = fichier.readAsStringSync();
    final versets = [
      for (final v in parseUsfm(usfm)) (idDepuisRawVerse(v), v.texte),
    ];
    final textes = {for (final (id, t) in versets) id: t};
    final structure = lireStructureUsfm(usfm);
    final resultat = preannoterLocuteurs(
      versets: versets,
      structure: structure,
      mentions: lireMentions(
        File(p.join(racine, 'data', 'annotations', 'Mark', 'mentions.yaml'))
            .readAsStringSync(),
      ),
    );
    List<PropositionLocuteur> dans(String id) =>
        resultat.propositions.where((x) => x.verset == id).toList();

    test('Marc 4:39 : Jésus parle au vent', () {
      final x = dans('Mark.4.39').single;
      expect(x.entite, 'PERS:jesus');
      expect(parole(x, textes), 'Silence! Tais-toi!');
      expect(x.aVerifier, isFalse);
    });

    test('Marc 8:29 : Jésus demande, Pierre répond', () {
      final paroles = dans('Mark.8.29');
      expect(
        [for (final x in paroles) (x.entite, parole(x, textes))],
        [
          ('PERS:jesus', 'Et vous,'),
          ('PERS:jesus', 'qui dites-vous que je suis?'),
          ('PERS:simon-pierre', 'Tu es le Christ.'),
        ],
      );
    });

    test(
      'locuteurs.yaml : propositions au statut « propose », contrôle OK',
      () {
        final yaml = locuteursEnYaml(resultat.propositions, textes: textes);
        final entrees = loadYaml(yaml) as YamlList;
        expect(entrees, hasLength(resultat.propositions.length));
        expect(
          entrees.every((e) => (e as YamlMap)['statut'] == 'propose'),
          isTrue,
        );
        expect(_controler({'locuteurs.yaml': yaml}, versets), isEmpty);
      },
    );

    test('péricopes : partition de tout le livre, contrôle OK', () {
      final pericopes = preannoterPericopes(
        versets: versets,
        structure: structure,
      );
      final rangs = {for (var i = 0; i < versets.length; i++) versets[i].$1: i};
      expect(pericopes.first.debut, 'Mark.1.1');
      expect(pericopes.last.fin, versets.last.$1);
      for (var k = 1; k < pericopes.length; k++) {
        expect(
          rangs[pericopes[k].debut],
          rangs[pericopes[k - 1].fin]! + 1,
          reason: 'sans trou ni chevauchement',
        );
      }
      // Marc 4:35, « La tempête apaisée » : titre de section repris.
      final tempete = pericopes.firstWhere((x) => x.debut == 'Mark.4.35');
      expect(tempete.titre, 'La tempête apaisée');
      expect(tempete.confiance, 0.9);

      final yaml = pericopesEnYaml(pericopes, livre: 'Mark', rangs: rangs);
      final entrees = loadYaml(yaml) as YamlList;
      expect(
        entrees.every((e) => (e as YamlMap)['statut'] == 'propose'),
        isTrue,
      );
      expect(_controler({'pericopes.yaml': yaml}, versets), isEmpty);
    });
  });

  group('réécriture des fichiers', () {
    const textes = {'Mark.1.1': 'Jean dit: Oui. Pierre dit: Non.'};
    const propositions = [
      PropositionLocuteur(
        verset: 'Mark.1.1',
        debut: 10,
        fin: 14,
        entite: 'PERS:jean-apotre',
        confiance: 0.9,
        raison: '',
      ),
      PropositionLocuteur(
        verset: 'Mark.1.1',
        debut: 27,
        fin: 31,
        entite: 'PERS:simon-pierre',
        confiance: 0.9,
        raison: '',
      ),
    ];

    test('locuteurs : une décision du relecteur est gardée', () {
      final existantes = [
        loadYaml(
          '{verset: Mark.1.1, debut: 10, fin: 14, '
          'entite: PERS:jean-baptiste, statut: corrige}',
        ) as YamlMap,
      ];
      final yaml = locuteursEnYaml(
        propositions,
        textes: textes,
        existantes: existantes,
      );
      final entrees = [
        for (final e in loadYaml(yaml) as YamlList) e as YamlMap,
      ];
      expect(
        [for (final e in entrees) (e['entite'], e['statut'])],
        [('PERS:jean-baptiste', 'corrige'), ('PERS:simon-pierre', 'propose')],
      );
    });

    test('péricopes : une péricope décidée est gardée, sans doublon', () {
      const versets = ['Mark.1.1', 'Mark.1.2', 'Mark.1.3'];
      final rangs = {for (var i = 0; i < versets.length; i++) versets[i]: i};
      const pericopes = [
        PropositionPericope(
          debut: 'Mark.1.1',
          fin: 'Mark.1.1',
          titre: titreATrouver,
          confiance: 0.9,
          raison: '',
        ),
        PropositionPericope(
          debut: 'Mark.1.2',
          fin: 'Mark.1.3',
          titre: titreATrouver,
          confiance: 0.5,
          raison: '',
        ),
      ];
      final existantes = [
        loadYaml(
          '{id: PER:mark-001, titre: Le début, debut: Mark.1.1, '
          'fin: Mark.1.1, statut: valide}',
        ) as YamlMap,
      ];
      final yaml = pericopesEnYaml(
        pericopes,
        livre: 'Mark',
        rangs: rangs,
        existantes: existantes,
      );
      final entrees = [
        for (final e in loadYaml(yaml) as YamlList) e as YamlMap,
      ];
      expect(
        [for (final e in entrees) (e['id'], e['titre'], e['statut'])],
        [
          ('PER:mark-001', 'Le début', 'valide'),
          ('PER:mark-002', titreATrouver, 'propose'),
        ],
      );
    });
  });
}

/// Contrôle (LUM-030) d'un livre « Mark » fait de [fichiers], avec les
/// entités réelles de Marc.
List<ErreurAnnotation> _controler(
  Map<String, String> fichiers,
  List<(String, String)> versets,
) {
  final dossier = Directory(
    p.join(Directory.systemTemp.createTempSync('lum032').path, 'Mark'),
  )..createSync(recursive: true);
  addTearDown(() => dossier.parent.deleteSync(recursive: true));
  final source = p.join(racine, 'data', 'annotations', 'Mark');
  for (final nom in ['livre.yaml', 'entites.yaml']) {
    File(p.join(source, nom)).copySync(p.join(dossier.path, nom));
  }
  fichiers.forEach((nom, contenu) {
    File(p.join(dossier.path, nom)).writeAsStringSync(contenu);
  });
  return verifierAnnotationsLivre(dossier, versets);
}
