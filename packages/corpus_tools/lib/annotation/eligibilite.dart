/// Éligibilité des versets (LUM-023, ANN-A1).
///
/// Un verset est **non éligible** s'il a moins de [eligMinMots] mots porteurs
/// de sens, si plus de [eligMaxNomsPropres] de ses mots porteurs sont des
/// noms propres, ou s'il correspond à un motif de généalogie, de liste ou de
/// dénombrement. `data/regles/derogations_eligibilite.yaml` force un verset
/// dans un sens ou dans l'autre, avec un commentaire obligatoire.
///
/// L'éligibilité définit le pool de questions **et** le dénominateur du
/// pourcentage d'étude (décision D4).
library;

import 'dart:io';

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:yaml/yaml.dart';

/// Motifs d'exclusion, tels qu'ils sont stockés (`exclusion_reason`).
abstract final class MotifExclusion {
  /// Moins de [eligMinMots] mots porteurs de sens.
  static const tropCourt = 'trop_court';

  /// Trop de noms propres parmi les mots porteurs.
  static const nomsPropres = 'noms_propres';

  /// Généalogie (« engendra », « fils de … fils de », âges…).
  static const genealogie = 'genealogie';

  /// Liste (fils, chefs, villes, rois successifs…).
  static const liste = 'liste';

  /// Dénombrement (« … mille … cents »).
  static const denombrement = 'denombrement';

  /// Exclu par une dérogation manuelle.
  static const derogation = 'derogation';
}

/// Le statut d'un verset.
class StatutEligibilite {
  /// Crée un statut.
  const StatutEligibilite({
    required this.eligible,
    required this.motif,
    required this.motsPorteurs,
    required this.nomsPropres,
    this.derogation,
  });

  /// Vrai si le verset peut servir aux questions.
  final bool eligible;

  /// Motif d'exclusion (voir [MotifExclusion]), `null` si éligible.
  final String? motif;

  /// Nombre de mots porteurs de sens.
  final int motsPorteurs;

  /// Nombre de noms propres parmi eux.
  final int nomsPropres;

  /// Commentaire de la dérogation appliquée, ou `null`.
  final String? derogation;
}

/// Une dérogation : force un verset éligible ou non éligible.
typedef Derogation = ({bool eligible, String commentaire});

final RegExp _mot = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);

/// Un motif de généalogie, de liste ou de dénombrement, cherché dans le
/// texte normalisé du verset.
class _Motif {
  const _Motif(
    this.motif,
    this.expression, {
    this.occurrences = 1,
    this.nomsPropres = 0,
    this.aussi,
  });

  final String motif;
  final String expression;
  final int occurrences;
  final int nomsPropres;
  final String? aussi;
}

const _g = MotifExclusion.genealogie;
const _l = MotifExclusion.liste;
const _d = MotifExclusion.denombrement;

/// Motifs, dans l'ordre où ils sont essayés (le premier trouvé donne le
/// motif d'exclusion). Ils portent sur le texte normalisé : minuscules, sans
/// accents, ponctuation remplacée par des espaces.
const List<_Motif> _motifs = [
  _Motif(_g, r'\bengendra\b'),
  _Motif(_g, r'\bfils d(?!e l homme)', occurrences: 2, nomsPropres: 3),
  _Motif(_d, r'\bmille\b', aussi: r'\bcents?\b'),
  _Motif(_g, r'\bvecut\b.*\bans\b|\bjours d.*\bfurent de\b.*\bans\b'),
  _Motif(
    _l,
    r'\b(voici|ce sont la|tels sont|telles sont|c etaient|ce furent) '
    r'(les|la|le) (fils|filles|chefs|familles|posterite|generations|noms|'
    r'descendants|rois)(?! de l homme)\b',
  ),
  _Motif(_l, r'\bchef\b', occurrences: 3),
  _Motif(_g, r'\bnaquit\b', nomsPropres: 2),
  _Motif(_l, r'\bselon leurs (familles|generations)\b'),
  _Motif(_l, r'\bmourut\b.*\bregna\b'),
  // Listes généalogiques (« Les fils de Japhet furent… », « Les fils de
  // Gomer: A… »). Évite les récits (« Les fils de Zébédée… s'approchèrent »).
  _Motif(_l, r'^(et )?(les )?(fils|filles) d(?!e l homme).*\b(furent|sont)\b'),
  // Listes courtes « Les fils de X: A, B, C » (pas un récit long).
  _Motif(_l, r'^(et )?(les )?(fils|filles) d(?!e l homme)\w* \w+( \w+){1,14}$'),
  // « Fils de X… » en tête (1 Chroniques), hors « Fils de l'homme ».
  _Motif(_l, r'^fils d(?!e l homme)', nomsPropres: 2),
  _Motif(_g, r'\bson fils\b', occurrences: 2),
  _Motif(
    _l,
    r'(?<!\b(a|au|de) la )\b(premier ne|second|troisieme|quatrieme|cinquieme|'
    r'sixieme|septieme|huitieme|neuvieme|dixieme)\b(?! (heure|jour|mois|fois))',
    occurrences: 2,
  ),
  // Seuil 4 : évite Gn 4:1 (récit Adam/Ève/Caïn), garde les listes longues.
  _Motif(_g, r'\b(naquirent|enfanta|engendrerent)\b', nomsPropres: 4),
  // Seuil 3 : évite Rm 11:1 (Abraham, Benjamin), garde les listes de postérité.
  _Motif(_l, r'\bposterite d', nomsPropres: 3),
  _Motif(_g, r'\blivre de la posterite\b'),
  _Motif(_d, r'\btotal des\b'),
  _Motif(
    _l,
    r'\bce sont la (ses|les|des|leurs) '
    r'(fils|chefs|portiers|chantres|habitants|familles)\b',
  ),
  _Motif(_l, r'\bchefs? de (famille|maison)'),
  _Motif(_g, r'\ble nom de sa femme\b'),
  // « des fils de … » en tête : listes (1 Chr), pas les récits « Les fils de ».
  _Motif(_l, r'^des (fils|\w+ites)\b'),
  _Motif(
    _l,
    r'\b(sa banlieue|la banlieue|leurs banlieues|ses villages|'
    r'leurs villages|genealogies?|villes de (leur|son) ressort|'
    r'maisons paternelles|enregistres|inscrits)\b',
  ),
];

final List<(String, RegExp, int, int, RegExp?)> _motifsCompiles = [
  for (final m in _motifs)
    (
      m.motif,
      RegExp(m.expression),
      m.occurrences,
      m.nomsPropres,
      m.aussi == null ? null : RegExp(m.aussi!),
    ),
];

/// Les règles d'éligibilité, avec les lexiques dont elles ont besoin.
class ReglesEligibilite {
  /// Crée les règles.
  ///
  /// [nomsPropres] : formes validées (hors `a_verifier`) pour le ratio 50 %.
  /// [nomsPropresCandidats] : y compris `a_verifier`, pour les seuils des
  /// motifs de généalogie / liste (le premier jet marque encore de vrais
  /// noms) ; par défaut égal à [nomsPropres].
  ReglesEligibilite({
    required this.motsVides,
    required this.negations,
    required this.nomsPropres,
    Set<String>? nomsPropresCandidats,
    this.minMots = eligMinMots,
    this.maxNomsPropres = eligMaxNomsPropres,
  }) : nomsPropresCandidats = nomsPropresCandidats ?? nomsPropres;

  /// Mots vides normalisés (LUM-020).
  final Set<String> motsVides;

  /// Négations normalisées (LUM-020).
  final Set<String> negations;

  /// Formes validées des noms propres (LUM-022), hors `a_verifier`.
  final Set<String> nomsPropres;

  /// Formes candidates (y compris `a_verifier`) pour les seuils de motifs.
  final Set<String> nomsPropresCandidats;

  /// Nombre minimal de mots porteurs de sens.
  final int minMots;

  /// Part maximale de noms propres parmi les mots porteurs.
  final double maxNomsPropres;

  /// Statut d'un verset d'après son texte affiché.
  StatutEligibilite evaluer(String texte) {
    final porteurs = [
      for (final m in _mot.allMatches(texte))
        if (!motsVides.contains(normaliser(m.group(0)!)) &&
            !negations.contains(normaliser(m.group(0)!)))
          m.group(0)!,
    ];
    final noms = porteurs.where(nomsPropres.contains).length;
    final nomsCandidats = porteurs.where(nomsPropresCandidats.contains).length;
    StatutEligibilite exclu(String motif) => StatutEligibilite(
      eligible: false,
      motif: motif,
      motsPorteurs: porteurs.length,
      nomsPropres: noms,
    );

    final n = normaliser(texte);
    for (final (motif, expression, occurrences, minNoms, aussi)
        in _motifsCompiles) {
      if (expression.allMatches(n).length >= occurrences &&
          nomsCandidats >= minNoms &&
          (aussi == null || aussi.hasMatch(n))) {
        return exclu(motif);
      }
    }
    if (porteurs.length < minMots) return exclu(MotifExclusion.tropCourt);
    if (noms / porteurs.length > maxNomsPropres) {
      return exclu(MotifExclusion.nomsPropres);
    }
    return StatutEligibilite(
      eligible: true,
      motif: null,
      motsPorteurs: porteurs.length,
      nomsPropres: noms,
    );
  }

  /// Statut de chaque verset (identifiant et texte), dérogations comprises.
  Map<String, StatutEligibilite> evaluerTout(
    Iterable<(String, String)> versets, {
    Map<String, Derogation> derogations = const {},
  }) => {
    for (final (id, texte) in versets)
      id: _appliquer(evaluer(texte), derogations[id]),
  };
}

StatutEligibilite _appliquer(StatutEligibilite s, Derogation? d) {
  if (d == null) return s;
  return StatutEligibilite(
    eligible: d.eligible,
    motif: d.eligible ? null : MotifExclusion.derogation,
    motsPorteurs: s.motsPorteurs,
    nomsPropres: s.nomsPropres,
    derogation: d.commentaire,
  );
}

/// Lit `derogations_eligibilite.yaml` : une liste de
/// `{verset, eligible, commentaire}`. Lève une [FormatException] sur une
/// entrée incomplète, sans commentaire, ou sur un verset en double.
Map<String, Derogation> lireDerogations(File fichier) {
  final contenu = loadYaml(fichier.readAsStringSync());
  if (contenu == null) return const {};
  if (contenu is! YamlList) {
    throw FormatException('${fichier.path} : une liste est attendue');
  }
  final derogations = <String, Derogation>{};
  for (var i = 0; i < contenu.length; i++) {
    final e = contenu[i];
    final verset = e is YamlMap ? e['verset'] : null;
    final eligible = e is YamlMap ? e['eligible'] : null;
    final commentaire = e is YamlMap ? e['commentaire'] : null;
    if (verset is! String || eligible is! bool) {
      throw FormatException(
        'entrée ${i + 1} : « verset » et « eligible » requis',
      );
    }
    if (commentaire is! String || commentaire.trim().isEmpty) {
      throw FormatException(
        'entrée ${i + 1} ($verset) : commentaire obligatoire',
      );
    }
    if (derogations.containsKey(verset)) {
      throw FormatException('entrée ${i + 1} : $verset est en double');
    }
    derogations[verset] = (eligible: eligible, commentaire: commentaire);
  }
  return derogations;
}

/// Statistiques d'éligibilité livre par livre, en Markdown, pour le rapport
/// de build. [ordreLivres] donne l'ordre des codes OSIS.
String rapportEligibilite(
  Map<String, StatutEligibilite> statuts,
  List<String> ordreLivres,
) {
  const motifs = [
    MotifExclusion.tropCourt,
    MotifExclusion.nomsPropres,
    MotifExclusion.genealogie,
    MotifExclusion.liste,
    MotifExclusion.denombrement,
    MotifExclusion.derogation,
  ];
  final parLivre = <String, List<StatutEligibilite>>{};
  statuts.forEach((id, s) {
    parLivre.putIfAbsent(id.substring(0, id.indexOf('.')), () => []).add(s);
  });
  String pourcent(int a, int b) =>
      b == 0 ? '—' : '${(100 * a / b).toStringAsFixed(1)} %';
  String ligne(String nom, List<StatutEligibilite> liste) {
    final eligibles = liste.where((s) => s.eligible).length;
    final cellules = [
      for (final m in motifs) '${liste.where((s) => s.motif == m).length}',
    ];
    return '| $nom | ${liste.length} | $eligibles | '
        '${pourcent(eligibles, liste.length)} | ${cellules.join(' | ')} |';
  }

  final b = StringBuffer()
    ..writeln("# Éligibilité des versets (LUM-023)")
    ..writeln()
    ..writeln(
      'Paramètres : $eligMinMots mots porteurs au minimum, '
      '${(eligMaxNomsPropres * 100).round()} % de noms propres au maximum.',
    )
    ..writeln()
    ..writeln('| Livre | Versets | Éligibles | Part | ${motifs.join(' | ')} |')
    ..writeln('| --- ${'| ---: ' * (3 + motifs.length)}|');
  for (final livre in ordreLivres) {
    final liste = parLivre[livre];
    if (liste != null) b.writeln(ligne(livre, liste));
  }
  b.writeln(ligne('**Total**', [for (final l in parLivre.values) ...l]));
  return b.toString();
}
