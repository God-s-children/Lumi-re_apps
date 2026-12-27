// LUM-030 : contrôle des fichiers d'annotation (un fichier fautif par type
// d'erreur, chacun rejeté avec un message clair).
import 'dart:io';

import 'package:corpus_tools/annotation/annotations.dart';
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Les relectures d'un livre terminé, faites par deux personnes.
const relectures = '''
relecture_mentions: {premiere: A, seconde: B}
relecture_locuteurs: {premiere: B, seconde: A}
relecture_evenements: {redacteur: A, seconde: B}
relecture_pericopes: {premiere: B, seconde: A}
''';

/// Livre factice « Mark » de 4 versets.
const versets = [
  ('Mark.1.1', 'Jean baptisait dans le Jourdain.'),
  ('Mark.1.2', 'Jésus vint de Nazareth, et Jean le baptisa.'),
  ('Mark.1.3', 'Une voix dit: Tu es mon Fils.'),
  ('Mark.1.4', 'Jean et Jean.'),
];

const entites = '''
- id: PERS:jean-baptiste
  type: personne
  nom_affiche: Jean-Baptiste
  homonymes: []
  description: Jean qui baptisait.
- id: PERS:jesus
  type: personne
  nom_affiche: Jésus
  description: Jésus de Nazareth.
- id: LIEU:jourdain
  type: lieu
  nom_affiche: le Jourdain
  description: Fleuve.
''';

late Directory racine;

/// Écrit un livre « Mark » avec [fichiers] (nom → contenu) et le contrôle.
List<String> controler(
  Map<String, String> fichiers, {
  String statut = 'en_cours',
}) {
  final dossier = Directory(p.join(racine.path, 'Mark'))
    ..createSync(recursive: true);
  final tous = {
    'livre.yaml':
        'livre: Mark\nstatut: $statut\n'
        '${statut == 'termine' ? relectures : ''}',
    'entites.yaml': entites,
    ...fichiers,
  };
  tous.forEach((nom, contenu) {
    File(p.join(dossier.path, nom)).writeAsStringSync(contenu);
  });
  return verifierAnnotationsLivre(dossier, versets).map((e) => '$e').toList();
}

void main() {
  setUp(() => racine = Directory.systemTemp.createTempSync('annotations'));
  tearDown(() => racine.deleteSync(recursive: true));

  test('un livre correct ne produit aucune erreur', () {
    expect(
      controler({
        'mentions.yaml': '''
- {verset: Mark.1.1, forme: Jean, occurrence: 1, entite: PERS:jean-baptiste, statut: valide, confiance: 1}
- {verset: Mark.1.4, forme: Jean, occurrence: 2, entite: PERS:jean-baptiste, statut: corrige}
''',
        'locuteurs.yaml': '''
- {verset: Mark.1.3, debut: 13, fin: 29, entite: PERS:jesus, statut: valide, exclu_qui: false}
''',
        'evenements.yaml': '''
- {id: EVT:bapteme, libelle: Baptême, sequence: debut, rang: 1, verset_cle: Mark.1.1, versets: [Mark.1.1]}
- {id: EVT:venue, libelle: Venue, sequence: debut, rang: 2, verset_cle: Mark.1.2, versets: [Mark.1.2, Mark.1.3]}
''',
        'pericopes.yaml': '''
- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.2}
- {id: PER:b, titre: B, debut: Mark.1.3, fin: Mark.1.4}
''',
        'sensibles.yaml': '- {verset: Mark.1.3, raison: exemple}\n',
        'hors_episode.yaml': '- {verset: Mark.1.3, raison: exemple}\n',
      }, statut: 'termine'),
      isEmpty,
    );
  });

  test('verset inexistant', () {
    expect(
      controler({'sensibles.yaml': '- {verset: Mark.9.99, raison: x}\n'}),
      [contains('le verset Mark.9.99 n’existe pas')],
    );
  });

  test('hors_episode : verset inexistant, en double ou sans raison', () {
    final erreurs = controler({
      'hors_episode.yaml': '''
- {verset: Mark.9.99, raison: x}
- {verset: Mark.1.1, raison: x}
- {verset: Mark.1.1, raison: x}
- {verset: Mark.1.2}
''',
    });
    expect(erreurs, hasLength(3));
    expect(erreurs, contains(contains('le verset Mark.9.99 n’existe pas')));
    expect(erreurs, contains(contains('verset en double : Mark.1.1')));
    expect(erreurs, contains(contains('raison')));
  });

  test('entité non définie', () {
    expect(
      controler({
        'mentions.yaml': '- {verset: Mark.1.1, forme: Jean, occurrence: 1, entite: PERS:jean-apotre, statut: valide}\n',
      }),
      [contains('entité non définie dans entites.yaml : PERS:jean-apotre')],
    );
  });

  test('forme absente du texte du verset', () {
    expect(
      controler({
        'mentions.yaml': '- {verset: Mark.1.2, forme: Jourdain, occurrence: 1, entite: LIEU:jourdain, statut: valide}\n',
      }),
      [contains('la forme « Jourdain » est absente du texte de Mark.1.2')],
    );
  });

  test('forme cherchée comme mot entier, occurrence trop grande', () {
    expect(
      controler({
        'mentions.yaml': '''
- {verset: Mark.1.1, forme: Jour, occurrence: 1, entite: LIEU:jourdain, statut: valide}
- {verset: Mark.1.4, forme: Jean, occurrence: 3, entite: PERS:jean-baptiste, statut: valide}
''',
      }),
      [
        contains('la forme « Jour » est absente'),
        contains('occurrence 3 demandée, mais « Jean » n’apparaît que 2 fois'),
      ],
    );
  });

  test('« Jean » ne compte pas dans « Jean-Baptiste »', () {
    final dossier = Directory(p.join(racine.path, 'Mark'))
      ..createSync(recursive: true);
    File(p.join(dossier.path, 'livre.yaml'))
        .writeAsStringSync('livre: Mark\nstatut: en_cours\n');
    File(p.join(dossier.path, 'entites.yaml')).writeAsStringSync(entites);
    File(p.join(dossier.path, 'mentions.yaml')).writeAsStringSync(
      '- {verset: Mark.1.1, forme: Jean, occurrence: 1, '
      'entite: PERS:jean-baptiste, statut: valide}\n',
    );
    final erreurs = verifierAnnotationsLivre(dossier, const [
      ('Mark.1.1', 'Jean-Baptiste prêchait.'),
    ]).map((e) => '$e');
    expect(erreurs, [contains('la forme « Jean » est absente')]);
  });

  test('la forme d’une mention doit être une des « formes » de l’entité', () {
    expect(
      controler({
        'entites.yaml': '''
- {id: PERS:jean-baptiste, type: personne, nom_affiche: Jean-Baptiste, formes: [Jean-Baptiste], description: x}
''',
        'mentions.yaml': '- {verset: Mark.1.1, forme: Jean, occurrence: 1, entite: PERS:jean-baptiste, statut: valide}\n',
      }),
      [contains('« Jean » n’est pas une des formes de PERS:jean-baptiste')],
    );
  });

  test('rangs en double ou non continus dans une séquence', () {
    final erreurs = controler({
      'evenements.yaml': '''
- {id: EVT:a, libelle: A, sequence: s, rang: 1, verset_cle: Mark.1.1, versets: [Mark.1.1]}
- {id: EVT:b, libelle: B, sequence: s, rang: 1, verset_cle: Mark.1.2, versets: [Mark.1.2]}
- {id: EVT:c, libelle: C, sequence: t, rang: 1, verset_cle: Mark.1.2, versets: [Mark.1.2]}
- {id: EVT:d, libelle: D, sequence: t, rang: 3, verset_cle: Mark.1.3, versets: [Mark.1.3]}
''',
    });
    expect(
      erreurs,
      contains(contains('rang 1 en double dans la séquence « s »')),
    );
    expect(erreurs, contains(contains('séquence « t » : rangs [1, 3]')));
  });

  test('verset clé absent de la liste des versets', () {
    expect(
      controler({
        'evenements.yaml': '- {id: EVT:a, libelle: A, sequence: s, rang: 1, verset_cle: Mark.1.1, versets: [Mark.1.2]}\n',
      }),
      [contains('« verset_cle » (Mark.1.1) doit figurer dans « versets »')],
    );
  });

  test('péricopes qui se chevauchent', () {
    expect(
      controler({
        'pericopes.yaml': '''
- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.3}
- {id: PER:b, titre: B, debut: Mark.1.2, fin: Mark.1.4}
''',
      }),
      [contains('PER:b chevauche PER:a')],
    );
  });

  test(
    'livre terminé : péricopes avec un trou ou qui ne couvrent pas tout',
    () {
      final erreurs = controler({
        'pericopes.yaml': '''
- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.1}
- {id: PER:b, titre: B, debut: Mark.1.3, fin: Mark.1.3}
''',
      }, statut: 'termine');
      expect(
        erreurs,
        contains(contains('trou entre PER:a et PER:b : Mark.1.2')),
      );
      expect(erreurs, contains(contains('ne couvrent pas la fin du livre')));
    },
  );

  test('livre en cours : un trou entre péricopes est permis', () {
    expect(
      controler({
        'pericopes.yaml': '''
- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.1}
- {id: PER:b, titre: B, debut: Mark.1.3, fin: Mark.1.3}
''',
      }),
      isEmpty,
    );
  });

  test('statut « propose » interdit dans un livre terminé', () {
    final erreurs = controler({
      'mentions.yaml': '- {verset: Mark.1.1, forme: Jean, occurrence: 1, entite: PERS:jean-baptiste, statut: propose, confiance: 0.6}\n',
      'locuteurs.yaml': '- {verset: Mark.1.3, debut: 13, fin: 29, entite: PERS:jesus, statut: propose}\n',
      'pericopes.yaml':
          '- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.4}\n',
    }, statut: 'termine');
    expect(erreurs, [
      'Mark/mentions.yaml, entrée 1 : statut « propose » interdit : le livre '
          'est marqué « termine »',
      'Mark/locuteurs.yaml, entrée 1 : statut « propose » interdit : le livre '
          'est marqué « termine »',
    ]);
  });

  const complet = '- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.4}\n';

  test('livre terminé : deux relecteurs différents, consignés (LUM-033)', () {
    expect(controler({'pericopes.yaml': complet}, statut: 'termine'), isEmpty);
    expect(
      controler({
        'livre.yaml': '''
livre: Mark
statut: termine
relecture_mentions: {premiere: A, seconde: null}
relecture_locuteurs: {premiere: A, seconde: A}
relecture_evenements: {redacteur: A, seconde: B}
''',
        'pericopes.yaml': complet,
      }),
      [
        contains('« relecture_mentions » : la seconde relecture'),
        contains('« relecture_locuteurs » : les deux relectures sont de la '),
        contains('« relecture_pericopes » : la première relecture'),
      ],
    );
  });

  test('contrôler un livre en cours comme s’il était terminé', () {
    controler({'pericopes.yaml': complet});
    final parLivre = {'Mark': versets};
    expect(verifierAnnotations(racine, parLivre, livre: 'Mark'), isEmpty);
    expect(
      verifierAnnotations(racine, parLivre, livre: 'Mark', termine: true),
      hasLength(relecturesLivre.length),
    );
  });

  test('un livre sans annotation est une erreur, pas un contrôle vert', () {
    controler({});
    expect(
      verifierAnnotations(racine, {
        'Mark': versets,
      }, livre: 'Marc').map((e) => '$e'),
      ['Marc : aucune annotation pour ce livre'],
    );
  });

  test('péricopes : statut facultatif, « propose » interdit dans un livre '
      'terminé (LUM-032)', () {
    expect(
      controler({
        'pericopes.yaml': '''
- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.2, statut: propose, confiance: 0.9}
- {id: PER:b, titre: B, debut: Mark.1.3, fin: Mark.1.4}
''',
      }),
      isEmpty,
    );
    expect(
      controler({
        'pericopes.yaml': '''
- {id: PER:a, titre: A, debut: Mark.1.1, fin: Mark.1.2, statut: propose}
- {id: PER:b, titre: B, debut: Mark.1.3, fin: Mark.1.4, statut: ok}
''',
      }, statut: 'termine'),
      [
        'Mark/pericopes.yaml, entrée 1 : statut « propose » interdit : le '
            'livre est marqué « termine »',
        contains('statut inconnu « ok »'),
      ],
    );
  });

  test('statut inconnu et confiance hors de 0 à 1', () {
    expect(
      controler({
        'mentions.yaml': '- {verset: Mark.1.1, forme: Jean, occurrence: 1, entite: PERS:jean-baptiste, statut: ok, confiance: 2}\n',
      }),
      [
        contains('statut inconnu « ok »'),
        contains('« confiance » doit être un nombre entre 0 et 1'),
      ],
    );
  });

  test('positions de locuteur hors du texte', () {
    expect(
      controler({
        'locuteurs.yaml': '- {verset: Mark.1.3, debut: 10, fin: 500, entite: PERS:jesus, statut: valide}\n',
      }),
      [contains('positions 10-500 invalides')],
    );
  });

  test('entités : identifiant mal formé, type incohérent, homonyme inconnu, '
      'doublon', () {
    final erreurs = controler({
      'entites.yaml': '''
- {id: Jean, type: personne, nom_affiche: Jean, description: x}
- {id: LIEU:nazareth, type: personne, nom_affiche: Nazareth, description: x}
- {id: PERS:jean, type: personne, nom_affiche: Jean, description: x, homonymes: [PERS:inconnu]}
- {id: PERS:jean, type: personne, nom_affiche: Jean, description: x}
''',
    });
    expect(erreurs, contains(contains('identifiant mal formé « Jean »')));
    expect(erreurs, contains(contains('type « personne » incohérent')));
    expect(erreurs, contains(contains('homonyme non défini : PERS:inconnu')));
    expect(erreurs, contains(contains('identifiant en double : PERS:jean')));
  });

  test('livre.yaml absent ou statut inconnu', () {
    final dossier = Directory(p.join(racine.path, 'Mark'))..createSync();
    expect(verifierAnnotationsLivre(dossier, versets).map((e) => '$e'), [
      'Mark/livre.yaml : fichier absent',
    ]);
    expect(controler({'livre.yaml': 'livre: Mark\nstatut: fini\n'}), [
      contains('« statut » doit valoir en_cours ou termine'),
    ]);
    expect(
      controler({
        'livre.yaml': 'livre: Mark\nstatut: en_cours\ndans_le_corpus: non\n',
      }),
      [contains('« dans_le_corpus » doit valoir true ou false')],
    );
  });

  test('YAML illisible et fichier qui n’est pas une liste', () {
    final erreurs = controler({
      'sensibles.yaml': '- [verset: \n',
      'pericopes.yaml': 'id: PER:a\n',
    });
    expect(erreurs, contains(contains('YAML illisible')));
    expect(erreurs, contains('Mark/pericopes.yaml : une liste est attendue'));
  });

  group('dépôt', () {
    final depot = trouverRacine(Directory.current);
    final versetsParLivre = <String, List<(String, String)>>{};
    final fichiers = Directory(
      p.join(depot.path, 'data', 'source', 'fraLSG', 'usfm'),
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm'));
    for (final f in fichiers) {
      for (final v in lireFichierUsfm(f)) {
        versetsParLivre
            .putIfAbsent(livreDepuisUsfm(v.livreUsfm).osis, () => [])
            .add((idDepuisRawVerse(v), v.texte));
      }
    }

    test('l’exemple de docs/annotation (Marc 1:1-11) est valide', () {
      final exemple = Directory(
        p.join(depot.path, 'docs', 'annotation', 'exemple'),
      );
      expect(livresAnnotes(exemple), ['Mark']);
      expect(verifierAnnotations(exemple, versetsParLivre), isEmpty);
    });

    test('les annotations de data/annotations sont valides', () {
      final dossier = Directory(p.join(depot.path, 'data', 'annotations'));
      expect(
        verifierAnnotations(dossier, versetsParLivre).map((e) => '$e'),
        isEmpty,
      );
    });
  });
}
