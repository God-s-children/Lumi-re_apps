// Génère test/fixtures/validateur_cas.yaml (LUM-064).
// Les statuts attendus suivent la table 4.4, pas la sortie du validateur.
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;

class Cas {
  Cas(this.attendu, this.saisie, this.severite, this.statut, this.categorie);
  final String attendu;
  final String saisie;
  final String severite;
  final String statut;
  final String categorie;
}

String q(String s) => '"${s.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';

void main() {
  final cas = <Cas>[];
  void add(
    String attendu,
    String saisie,
    String severite,
    String statut,
    String categorie,
  ) {
    cas.add(Cas(attendu, saisie, severite, statut, categorie));
  }

  const severites = ['lenient', 'normal', 'strict'];

  // Accents, casse, apostrophes : juste à toutes les sévérités.
  const accents = <(String, String)>[
    ('Jérusalem', 'Jerusalem'),
    ('Jérusalem', 'jérusalem'),
    ('Éternel', 'Eternel'),
    ('Éternel', 'eternel'),
    ('Moïse', 'Moise'),
    ('Ésaïe', 'Esaie'),
    ('Israël', 'Israel'),
    ('désert', 'desert'),
    ('lumière', 'lumiere'),
    ('miséricorde', 'misericorde'),
    ('l’Éternel', "L'eternel"),
    ('l’Éternel', 'Éternel'),
    ('commencement', 'Commencement'),
    ('Abraham', 'abraham'),
    ('Bénédiction', 'benediction'),
  ];
  for (final (attendu, saisie) in accents) {
    for (final s in severites) {
      add(attendu, saisie, s, 'juste', 'accent');
    }
  }

  // Formes exactes : juste. Sert aussi de dénominateur aux refus à tort.
  const exacts = [
    'mer',
    'vent',
    'calme',
    'parole',
    'maison',
    'berger',
    'chemin',
    'commencement',
    'miséricorde',
    'Abraham',
    'Jérusalem',
    'grand calme',
    'il ne mourut point',
  ];
  for (final mot in exacts) {
    for (final s in severites) {
      add(mot, mot, s, 'juste', 'accent');
    }
  }

  // Fautes de frappe, mots courants (pas des noms propres).
  // 4 lettres ou moins : 0 faute tolérée.
  for (final s in severites) {
    add('mer', 'mes', s, 'faux', 'faute de frappe');
    add('vent', 'vant', s, 'faux', 'faute de frappe');
    add('roi', 'rai', s, 'faux', 'faute de frappe');
  }
  // 5 à 8 lettres : 1 faute en souple et normal, 0 en strict.
  const moyens = <(String, String)>[
    ('calme', 'clame'),
    ('parole', 'parolee'),
    ('maison', 'maisson'),
    ('berger', 'beger'),
    ('chemin', 'chemni'),
    ('desert', 'dessert'),
  ];
  for (final (attendu, saisie) in moyens) {
    add(attendu, saisie, 'lenient', 'juste', 'faute de frappe');
    add(attendu, saisie, 'normal', 'juste', 'faute de frappe');
    add(attendu, saisie, 'strict', 'faux', 'faute de frappe');
  }
  // Deux fautes sur un mot moyen : refus partout.
  for (final s in severites) {
    add('calme', 'palmee', s, 'faux', 'faute de frappe');
    add('maison', 'mesonx', s, 'faux', 'faute de frappe');
  }
  // 9 lettres ou plus : 2 fautes en souple, 1 en normal et strict.
  add('commencement', 'comencement', 'lenient', 'juste', 'faute de frappe');
  add('commencement', 'comencement', 'normal', 'juste', 'faute de frappe');
  add('commencement', 'comencement', 'strict', 'juste', 'faute de frappe');
  add('commencement', 'comencment', 'lenient', 'juste', 'faute de frappe');
  add('commencement', 'comencment', 'normal', 'faux', 'faute de frappe');
  add('commencement', 'comencment', 'strict', 'faux', 'faute de frappe');
  add('misericorde', 'misericord', 'normal', 'juste', 'faute de frappe');
  add('misericorde', 'misercord', 'normal', 'faux', 'faute de frappe');
  add('benediction', 'benedicton', 'strict', 'juste', 'faute de frappe');
  add('benediction', 'benedicion', 'lenient', 'juste', 'faute de frappe');

  // Noms propres : une faute au plus, jamais un autre nom.
  const nomsJustes = <(String, String)>[
    ('Jérusalem', 'Jérusalme'),
    ('Abraham', 'Abrahma'),
    ('Moïse', 'Moise'),
  ];
  for (final (attendu, saisie) in nomsJustes) {
    for (final s in severites) {
      add(attendu, saisie, s, 'juste', 'faute de frappe');
    }
  }
  for (final s in severites) {
    add('Jérusalem', 'Jrusalme', s, 'faux', 'faute de frappe');
  }

  // Homonymes et noms voisins : jamais acceptés à la place du nom attendu.
  const voisins = <(String, String)>[
    ('Abraham', 'Abram'),
    ('Abram', 'Abraham'),
    ('Saül', 'Saul'),
    ('Saul', 'Saül'),
    ('Marie', 'Marthe'),
    ('Marthe', 'Marie'),
    ('Jacob', 'Jacques'),
    ('Isaac', 'Ismaël'),
    ('Pierre', 'André'),
    ('Juda', 'Joseph'),
    ('Rachel', 'Léa'),
    ('Sara', 'Saraï'),
  ];
  for (final (attendu, saisie) in voisins) {
    for (final s in severites) {
      add(attendu, saisie, s, 'faux', 'homonyme');
    }
  }
  // Le nom attendu, lui, reste juste.
  for (final nom in ['Abraham', 'Abram', 'Saül', 'Saul', 'Marie', 'Marthe']) {
    add(nom, nom, 'normal', 'juste', 'homonyme');
  }

  // Négations : ajout ou absence, refus à toutes les sévérités.
  const negations = <(String, String)>[
    ('il ne mourut point', 'il mourut'),
    ('il mourut', 'il ne mourut pas'),
    ('il ne mourut point', 'il ne mourut pas'),
    ('tu ne tueras point', 'tu tueras'),
    ('tu tueras', 'tu ne tueras point'),
    ('je ne sais pas', 'je sais'),
    ('je sais', 'je ne sais pas'),
    ('il n’y a point', 'il y a'),
  ];
  for (final (attendu, saisie) in negations) {
    for (final s in severites) {
      add(attendu, saisie, s, 'faux', 'négation');
    }
  }
  for (final s in severites) {
    add('il ne mourut point', 'il ne mourut point', s, 'juste', 'négation');
    add('tu ne tueras point', 'Tu ne tueras point', s, 'juste', 'négation');
  }

  // Ordre : ignoré en souple, exigé ensuite.
  const ordres = <(String, String)>[
    ('grand calme', 'calme grand'),
    ('pain et vin', 'vin et pain'),
    ('ciel et terre', 'terre et ciel'),
  ];
  for (final (attendu, saisie) in ordres) {
    add(attendu, saisie, 'lenient', 'juste', 'ordre');
    add(attendu, saisie, 'normal', 'faux', 'ordre');
    add(attendu, saisie, 'strict', 'faux', 'ordre');
    for (final s in severites) {
      add(attendu, attendu, s, 'juste', 'ordre');
    }
  }

  // Paraphrases : le validateur compare les mots, pas le sens.
  const paraphrases = <(String, String)>[
    ('calme', 'tranquille'),
    ('commencement', 'début'),
    ('maison', 'demeure'),
    ('berger', 'pasteur'),
    ('chemin', 'route'),
    ('parole', 'mot'),
    ('lumière', 'clarté'),
    ('désert', 'solitude'),
    ('grand calme', 'silence complet'),
    ('il mourut', 'il décéda'),
    ('roi', 'souverain'),
    ('nuit', 'soir'),
  ];
  for (final (attendu, saisie) in paraphrases) {
    for (final s in severites) {
      add(attendu, saisie, s, 'faux', 'paraphrase');
    }
  }

  // Réponses vides.
  for (final s in severites) {
    add('calme', '', s, 'faux', 'réponse vide');
    add('calme', '   ', s, 'faux', 'réponse vide');
    add('Abraham', '', s, 'faux', 'réponse vide');
    add('grand calme', '', s, 'faux', 'réponse vide');
  }

  // Réponses trop longues : un mot porteur de sens en trop.
  const longues = <(String, String)>[
    ('calme', 'calme profond'),
    ('Jésus', 'Jésus et Pierre'),
    ('Abraham', 'Abraham et Isaac'),
    ('mer', 'la mer Rouge'),
    ('vent', 'un grand vent'),
    ('maison', 'maison de mon père'),
    ('commencement', 'commencement du monde entier'),
    ('berger', 'berger fidèle'),
  ];
  for (final (attendu, saisie) in longues) {
    for (final s in severites) {
      add(attendu, saisie, s, 'faux', 'réponse trop longue');
    }
  }

  if (cas.length < 300) {
    stderr.writeln('seulement ${cas.length} cas');
    exitCode = 1;
  }

  final out = File(p.join('test', 'fixtures', 'validateur_cas.yaml'));
  final buf = StringBuffer()
    ..writeln('# Corpus de cas du validateur (LUM-064, VAL-08).')
    ..writeln('#')
    ..writeln(
      '# Chaque cas : réponse attendue, saisie, sévérité, statut attendu,',
    )
    ..writeln(
      '# catégorie. Les statuts suivent la table 4.4 de Lumiere-Tickets.',
    )
    ..writeln('#')
    ..writeln('# Aucune saisie réelle de J1 n’a été conservée : le journal de')
    ..writeln(
      '# l’application n’exporte pas les réponses tapées. Les cas viennent',
    )
    ..writeln('# des règles et des exemples des tickets LUM-062 et LUM-063.')
    ..writeln();
  for (final c in cas) {
    buf.writeln(
      '- {attendu: ${q(c.attendu)}, saisie: ${q(c.saisie)}, '
      'severite: ${c.severite}, statut: ${c.statut}, '
      'categorie: ${q(c.categorie)}}',
    );
  }
  out.writeAsStringSync(buf.toString());
  stdout.writeln('${cas.length} cas écrits dans ${out.path}');

  // Contrôle immédiat : distances des fautes construites à la main.
  void dist(String a, String b) {
    stdout.writeln(
      'distance $a/$b = ${typoDistance(normaliser(a), normaliser(b))} '
      '(len ${normaliser(a).runes.length})',
    );
  }

  dist('calme', 'clame');
  dist('calme', 'palmee');
  dist('maison', 'mesonx');
  dist('commencement', 'comencement');
  dist('commencement', 'comencment');
  dist('misericorde', 'misericord');
  dist('misericorde', 'misercord');
  dist('benediction', 'benedicton');
  dist('desert', 'dessert');
  dist('parole', 'parolee');
  dist('chemin', 'chemni');
  dist('berger', 'beger');
}
