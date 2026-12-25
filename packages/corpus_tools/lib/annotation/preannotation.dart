/// Pré-annotateur des entités (LUM-031, ANN-B1).
///
/// Pour chaque forme d'un nom propre trouvée dans un verset, il propose
/// l'entité désignée, avec une confiance. Une seule candidate : confiance 1.
/// Plusieurs : les règles de `data/regles/regles_preannotation.yaml`
/// départagent. Un lieu proposé juste à côté de « fils de », « père de »
/// ou « engendra » descend à [confianceLieuPresFiliation]. Les mentions
/// sous [seuilConfiance] sont aussi listées à part pour une relecture
/// attentive. Toutes restent au statut `propose` jusqu'à la décision du
/// relecteur (format de LUM-030).
///
/// Aucun modèle d'IA ni de ML (décision D15) : des règles explicables,
/// corrigeables en une ligne et déterministes.
library;

import 'dart:io';

import 'package:domain/domain.dart';
import 'package:yaml/yaml.dart';

/// Confiance à partir de laquelle une mention part en relecture rapide.
const double seuilConfiance = 0.9;

/// Confiance d'un `LIEU:` proposé juste à côté d'une filiation.
const double confianceLieuPresFiliation = 0.5;

/// « fils de », « fille d’ », etc., immédiatement avant la forme.
final RegExp _filiationAvant = RegExp(
  r"(?:^|[^\p{L}])(?:fils|fille|père|mère|femme|frère)\s+"
  r"d(?:e|['’])\s*$|"
  r"(?:^|[^\p{L}])engendra\s+$",
  caseSensitive: false,
  unicode: true,
);

/// Même indice immédiatement après la forme, ponctuation comprise.
final RegExp _filiationApres = RegExp(
  r"^[\s\p{P}]*"
  r"(?:(?:fils|fille|père|mère|femme|frère)\s+d(?:e(?:$|[^\p{L}])|['’])|"
  r"engendra(?:$|[^\p{L}]))",
  caseSensitive: false,
  unicode: true,
);

/// Vrai si la [occurrence] de [forme] dans [texte] touche une filiation.
bool _lieuPresDeFiliation(String texte, String forme, int occurrence) {
  var n = 0;
  for (final m in _mot.allMatches(texte)) {
    if (m.group(0) != forme) continue;
    n++;
    if (n != occurrence) continue;
    return _filiationAvant.hasMatch(texte.substring(0, m.start)) ||
        _filiationApres.hasMatch(texte.substring(m.end));
  }
  return false;
}

/// Un mot : lettres, éventuellement reliées par des traits d'union.
final RegExp _mot = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);

/// Caractères ignorés avant un mot pour savoir s'il commence une phrase.
const String _ouvrants = ' \t«‹"“([—–-';

/// Ponctuation qui termine une phrase.
const String _finsDePhrase = '.!?:…';

/// Titres divins qui sont de simples noms communs en tête de phrase, dans un
/// livre où aucune entité ne les porte : « Fils de Ruben: Hénoc, Pallu… ».
const Set<String> _nomsCommunsEnTete = {'Fils'};

/// Teste si le mot à [position] commence une phrase.
bool _debutDePhrase(String texte, int position) {
  var i = position - 1;
  while (i >= 0 && _ouvrants.contains(texte[i])) {
    i--;
  }
  return i < 0 || _finsDePhrase.contains(texte[i]);
}

/// Vrai si [m] est un mot vide plutôt qu'un nom : en tête de phrase, ou écrit
/// exactement comme un mot vide sans élision devant. « On » est le pronom,
/// même en tête de vers après une virgule, sauf dans « prêtre d’On ».
bool _estMotVide(String texte, RegExpMatch m, Set<String> motsVides) {
  final forme = m.group(0)!;
  final n = normaliser(forme);
  if (!motsVides.contains(n)) return false;
  if (_debutDePhrase(texte, m.start)) return true;
  final avant = m.start == 0 ? '' : texte[m.start - 1];
  return forme.toLowerCase() == n && avant != '’' && avant != "'";
}

/// Une entité et les formes qui peuvent la désigner.
typedef EntiteFormes = (String id, List<String> formes);

/// Lit les entités et leurs `formes` dans `entites.yaml` (LUM-030), dans
/// l'ordre du fichier. Cet ordre départage deux candidates à égalité.
List<EntiteFormes> lireFormesEntites(File fichier) {
  final contenu = loadYaml(fichier.readAsStringSync());
  if (contenu is! YamlList) {
    throw FormatException('${fichier.path} : une liste est attendue');
  }
  return [
    for (final e in contenu)
      if (e is YamlMap && e['id'] is String)
        (
          e['id'] as String,
          [for (final f in (e['formes'] as YamlList?) ?? YamlList()) '$f'],
        ),
  ];
}

/// Une règle de pré-annotation.
class Regle {
  /// Crée une règle. Un seul déclencheur doit être renseigné.
  const Regle({
    required this.forme,
    required this.entite,
    required this.poids,
    this.livre,
    this.fenetre = 0,
    this.mots = const [],
    this.entites = const [],
    this.suiviDe,
    this.precedeDe,
    this.toujours = false,
  });

  /// Lit une règle du fichier YAML ; lève une [FormatException] si elle est
  /// invalide.
  factory Regle.depuisYaml(YamlMap e) {
    String texte(String cle) {
      final v = e[cle];
      if (v is String && v.isNotEmpty) return v;
      throw FormatException('règle $e : « $cle » manquant');
    }

    final poids = e['poids'];
    if (poids is! int || poids <= 0) {
      throw FormatException('règle $e : « poids » doit être un entier positif');
    }
    final fenetre = e['fenetre'] ?? 0;
    if (fenetre is! int || fenetre < 0) {
      throw FormatException('règle $e : « fenetre » doit être un entier ≥ 0');
    }
    List<String> liste(String cle) => [
      for (final x in (e[cle] as YamlList?) ?? YamlList()) '$x',
    ];
    final regle = Regle(
      forme: texte('forme'),
      entite: texte('entite'),
      poids: poids,
      livre: e['livre'] as String?,
      fenetre: fenetre,
      mots: liste('mots'),
      entites: liste('entites'),
      suiviDe: e['suivi_de'] as String?,
      precedeDe: e['precede_de'] as String?,
      toujours: e['toujours'] == true,
    );
    final declencheurs = [
      regle.mots.isNotEmpty,
      regle.entites.isNotEmpty,
      regle.suiviDe != null,
      regle.precedeDe != null,
      regle.toujours,
    ].where((x) => x).length;
    if (declencheurs != 1) {
      throw FormatException(
        'règle $e : il faut exactement un déclencheur '
        '(mots, entites, suivi_de, precede_de ou toujours)',
      );
    }
    return regle;
  }

  /// Forme de la mention concernée.
  final String forme;

  /// Entité favorisée.
  final String entite;

  /// Poids ajouté au score de l'entité quand la règle se déclenche.
  final int poids;

  /// Livre auquel la règle se limite (code OSIS), ou `null`.
  final String? livre;

  /// Nombre de versets avant et après pris en compte par `mots` et
  /// `entites`.
  final int fenetre;

  /// Déclencheur : un de ces mots est présent dans la fenêtre.
  final List<String> mots;

  /// Déclencheur : une forme de l'une de ces entités est dans la fenêtre.
  final List<String> entites;

  /// Déclencheur : le texte qui suit la mention commence par cette chaîne.
  final String? suiviDe;

  /// Déclencheur : le texte qui précède la mention finit par cette chaîne.
  final String? precedeDe;

  /// Déclencheur : toujours (préférence par défaut).
  final bool toujours;
}

/// Lit les règles ; ne garde que celles du [livre] et celles sans livre.
List<Regle> lireRegles(File fichier, {required String livre}) {
  final contenu = loadYaml(fichier.readAsStringSync());
  if (contenu == null) return const [];
  if (contenu is! YamlList) {
    throw FormatException('${fichier.path} : une liste est attendue');
  }
  return [
    for (final e in contenu)
      if (e is YamlMap) Regle.depuisYaml(e),
  ].where((r) => r.livre == null || r.livre == livre).toList();
}

/// La proposition du pré-annotateur pour une mention.
class Proposition {
  Proposition._(
    this.verset,
    this.forme,
    this.occurrence,
    this.scores,
    this.entite,
    this.confiance,
  ) : confianceRegles = confiance;

  /// Identifiant du verset.
  final String verset;

  /// Forme exacte dans le texte.
  final String forme;

  /// Rang de la forme dans le verset (1 pour la première).
  final int occurrence;

  /// Score de chaque entité candidate, dans l'ordre de `entites.yaml`.
  final Map<String, int> scores;

  /// Entité proposée.
  String entite;

  /// Confiance de la proposition, entre 0 et 1.
  double confiance;

  /// Confiance avant l'héritage.
  final double confianceRegles;

  /// Verset de la mention dont l'entité a été reprise, ou `null`.
  String? heritee;

  /// Vrai si la proposition doit être relue attentivement.
  bool get aVerifier => confiance < seuilConfiance;

  /// Vrai si aucune règle ne départage les candidates.
  bool get sansRegle => scores.values.toSet().length == 1;
}

/// Résultat d'une pré-annotation.
class ResultatPreannotation {
  /// Crée un résultat.
  const ResultatPreannotation(this.propositions, this.sansEntite);

  /// Une proposition par mention, dans l'ordre du texte.
  final List<Proposition> propositions;

  /// Formes du lexique trouvées sans aucune entité candidate :
  /// (verset, forme). Il faut compléter `entites.yaml`.
  final List<(String, String)> sansEntite;

  /// Propositions sous le seuil de confiance.
  List<Proposition> get aVerifier =>
      propositions.where((p) => p.aVerifier).toList();
}

/// Pré-annote les [versets] d'un livre (identifiant et texte, dans l'ordre).
///
/// [motsVides] : si fourni, une forme du lexique dont la normalisation est
/// un mot vide (ex. pronom « On ») n'est pas traitée comme mention, même si
/// une entité porte cette forme.
ResultatPreannotation preannoter({
  required List<(String, String)> versets,
  required List<EntiteFormes> entites,
  required Set<String> formesLexique,
  required List<Regle> regles,
  Set<String> motsVides = const {},
}) {
  final parForme = <String, List<String>>{};
  final formesParEntite = <String, List<String>>{};
  for (final (id, formes) in entites) {
    formesParEntite[id] = formes;
    for (final f in formes) {
      parForme.putIfAbsent(f, () => []).add(id);
    }
  }
  final reglesParForme = <String, List<Regle>>{};
  for (final r in regles) {
    reglesParForme.putIfAbsent(r.forme, () => []).add(r);
  }

  final fenetresNormalisees = <(int, int), String>{};
  final fenetresMots = <(int, int), Set<String>>{};
  String texteFenetre(int i, int n) => [
    for (var j = i - n; j <= i + n; j++)
      if (j >= 0 && j < versets.length) versets[j].$2,
  ].join(' ');
  String normalisee(int i, int n) => fenetresNormalisees.putIfAbsent((
    i,
    n,
  ), () => ' ${normaliser(texteFenetre(i, n))} ');
  Set<String> motsFenetre(int i, int n) => fenetresMots.putIfAbsent((
    i,
    n,
  ), () => {for (final m in _mot.allMatches(texteFenetre(i, n))) m.group(0)!});

  bool declenchee(Regle r, int i, String texte, Match m) {
    if (r.toujours) return true;
    if (r.suiviDe != null) {
      return texte.substring(m.end).startsWith(r.suiviDe!);
    }
    if (r.precedeDe != null) {
      return texte.substring(0, m.start).endsWith(r.precedeDe!);
    }
    if (r.mots.isNotEmpty) {
      final fenetre = normalisee(i, r.fenetre);
      return r.mots.any((mot) => fenetre.contains(' ${normaliser(mot)} '));
    }
    final presents = motsFenetre(i, r.fenetre);
    return r.entites.any(
      (e) => (formesParEntite[e] ?? const []).any(presents.contains),
    );
  }

  final propositions = <Proposition>[];
  final sansEntite = <(String, String)>[];
  for (var i = 0; i < versets.length; i++) {
    final (id, texte) = versets[i];
    final occurrences = <String, int>{};
    for (final m in _mot.allMatches(texte)) {
      final forme = m.group(0)!;
      final candidates = parForme[forme];
      if (candidates == null) {
        if (formesLexique.contains(forme) &&
            !_estMotVide(texte, m, motsVides) &&
            !(_nomsCommunsEnTete.contains(forme) &&
                _debutDePhrase(texte, m.start))) {
          sansEntite.add((id, forme));
        }
        continue;
      }
      final occurrence = occurrences[forme] = (occurrences[forme] ?? 0) + 1;
      if (_estMotVide(texte, m, motsVides)) continue;
      final scores = {for (final c in candidates) c: 0};
      if (candidates.length > 1) {
        for (final r in reglesParForme[forme] ?? const <Regle>[]) {
          if (scores.containsKey(r.entite) && declenchee(r, i, texte, m)) {
            scores[r.entite] = scores[r.entite]! + r.poids;
          }
        }
      }
      var meilleure = candidates.first;
      for (final c in candidates) {
        if (scores[c]! > scores[meilleure]!) meilleure = c;
      }
      final total = scores.values.fold<int>(0, (s, v) => s + v + 1);
      final confiance = ((1 + scores[meilleure]!) / total * 100).round() / 100;
      propositions.add(
        Proposition._(id, forme, occurrence, scores, meilleure, confiance),
      );
    }
  }

  // Héritage : une mention qu'aucune règle ne départage reprend l'entité de
  // la dernière mention de la même forme, dans le même chapitre, résolue par
  // les règles avec au moins le seuil.
  String chapitre(String verset) =>
      verset.substring(0, verset.lastIndexOf('.'));
  for (var k = 0; k < propositions.length; k++) {
    final p = propositions[k];
    if (!p.aVerifier || !p.sansRegle || p.scores.length < 2) continue;
    for (var j = k - 1; j >= 0; j--) {
      final avant = propositions[j];
      if (chapitre(avant.verset) != chapitre(p.verset)) break;
      if (avant.forme == p.forme &&
          avant.heritee == null &&
          avant.confianceRegles >= seuilConfiance &&
          p.scores.containsKey(avant.entite)) {
        p
          ..entite = avant.entite
          ..confiance = seuilConfiance
          ..heritee = avant.verset;
        break;
      }
    }
  }

  // Un lieu collé à une filiation peut être une personne : la confiance
  // baisse pour que la mention entre dans le rapport à relire.
  final textes = {for (final (id, texte) in versets) id: texte};
  for (final p in propositions) {
    if (!p.entite.startsWith('LIEU:')) continue;
    if (p.confiance <= confianceLieuPresFiliation) continue;
    final texte = textes[p.verset];
    if (texte == null) continue;
    if (_lieuPresDeFiliation(texte, p.forme, p.occurrence)) {
      p.confiance = confianceLieuPresFiliation;
    }
  }
  return ResultatPreannotation(propositions, sansEntite);
}

String _guillemets(String texte) => '"${texte.replaceAll('"', r'\"')}"';

String _confiance(num c) {
  final texte = c.toStringAsFixed(2);
  return texte.endsWith('0') ? c.toStringAsFixed(1) : texte;
}

/// Contenu de `mentions.yaml`. Les mentions déjà décidées par un relecteur
/// ([existantes] au statut `valide` ou `corrige`) sont gardées telles
/// quelles ; les autres sont remplacées par les nouvelles propositions.
String mentionsEnYaml(
  List<Proposition> propositions, {
  List<YamlMap> existantes = const [],
}) {
  String cle(Object? verset, Object? forme, Object? occurrence) =>
      '$verset|$forme|$occurrence';
  final decidees = {
    for (final e in existantes)
      if (e['statut'] == 'valide' || e['statut'] == 'corrige')
        cle(e['verset'], e['forme'], e['occurrence']): e,
  };
  String ligne(
    Object? verset,
    Object? forme,
    Object? occurrence,
    Object? entite,
    Object? statut,
    Object? confiance,
  ) {
    final c = confiance is num ? ', confiance: ${_confiance(confiance)}' : '';
    return '- {verset: $verset, forme: ${_guillemets('$forme')}, '
        'occurrence: $occurrence, entite: $entite, statut: $statut$c}';
  }

  final b = StringBuffer()
    ..writeln('# Mentions des entités (LUM-031), écrites par')
    ..writeln('# `corpus_tools preannoter`. Les propositions restent au statut')
    ..writeln('# « propose » jusqu’à la décision du relecteur, qui les passe à')
    ..writeln(
      '# « valide » ou « corrige » : une nouvelle exécution les garde.',
    );
  final utilisees = <String>{};
  for (final p in propositions) {
    final k = cle(p.verset, p.forme, p.occurrence);
    final e = decidees[k];
    if (e != null) {
      utilisees.add(k);
      b.writeln(
        ligne(
          e['verset'],
          e['forme'],
          e['occurrence'],
          e['entite'],
          e['statut'],
          e['confiance'],
        ),
      );
    } else {
      b.writeln(
        ligne(
          p.verset,
          p.forme,
          p.occurrence,
          p.entite,
          'propose',
          p.confiance,
        ),
      );
    }
  }
  for (final MapEntry(key: k, value: e) in decidees.entries) {
    if (utilisees.contains(k)) continue;
    b.writeln(
      ligne(
        e['verset'],
        e['forme'],
        e['occurrence'],
        e['entite'],
        e['statut'],
        e['confiance'],
      ),
    );
  }
  return b.toString();
}

String _champCsv(Object valeur) {
  final texte = '$valeur';
  return texte.contains(RegExp('[",\n]'))
      ? '"${texte.replaceAll('"', '""')}"'
      : texte;
}

/// Contenu de `build/a_verifier_<livre>.csv` : les propositions sous le
/// seuil, avec les scores de chaque candidate et le texte du verset.
String aVerifierEnCsv(
  List<Proposition> propositions,
  Map<String, String> textes,
) {
  final b = StringBuffer()
    ..writeln('verset,forme,occurrence,proposition,confiance,candidates,texte');
  for (final p in propositions.where((p) => p.aVerifier)) {
    b.writeln(
      [
        p.verset,
        p.forme,
        p.occurrence,
        p.entite,
        _confiance(p.confiance),
        p.scores.entries.map((e) => '${e.key}=${e.value}').join(' ; '),
        textes[p.verset] ?? '',
      ].map(_champCsv).join(','),
    );
  }
  return b.toString();
}
