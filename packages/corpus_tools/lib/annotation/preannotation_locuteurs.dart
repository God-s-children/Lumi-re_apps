/// Pré-annotateur des locuteurs (LUM-032, ANN-B3).
///
/// Deux sources, de la plus sûre à la moins sûre :
///
/// 1. **Paroles de Jésus** balisées `\wj` dans l'USFM : locuteur `PERS:jesus`,
///    confiance [confianceParolesJesus].
/// 2. **Verbe de parole suivi de « : »** (« dit », « répondit », « s'écria »…) :
///    la parole va des deux-points jusqu'à la parole suivante ou à la fin du
///    verset ; le locuteur proposé est le sujet nommé le plus proche **avant**
///    le verbe, d'après les mentions de `mentions.yaml` (LUM-031).
///
/// Toutes les propositions restent au statut `propose` jusqu'à la décision du
/// relecteur (LUM-034). Aucun modèle d'IA (D15) : des règles explicables.
library;

import 'package:domain/domain.dart';
import 'package:yaml/yaml.dart';

import 'preannotation.dart' show seuilConfiance;
import 'structure_usfm.dart';

/// Confiance d'une parole balisée `\wj` dans la source.
const double confianceParolesJesus = 0.95;

/// Nombre de versets parcourus en arrière quand le sujet n'est pas nommé
/// dans le verset (« il dit: »).
const int reculMaxVersets = 3;

/// Verbes de parole au pluriel, sous leur forme normalisée (`normaliser`,
/// LUM-013) : plusieurs locuteurs, donc `exclu_qui`.
const Set<String> verbesPluriel = {
  'dirent',
  'disaient',
  'repondirent',
  'demanderent',
  'demandaient',
  's ecrierent',
  'crierent',
  'criaient',
  'interrogerent',
};

/// Une mention d'entité, lue dans `mentions.yaml`.
typedef Mention = ({
  String verset,
  String forme,
  int occurrence,
  String entite,
});

/// Lit `mentions.yaml` (LUM-030), quel que soit le statut des mentions.
List<Mention> lireMentions(String yaml) {
  final contenu = loadYaml(yaml);
  if (contenu is! YamlList) return const [];
  return [
    for (final e in contenu)
      if (e is YamlMap &&
          e['verset'] is String &&
          e['forme'] != null &&
          e['occurrence'] is int &&
          e['entite'] is String)
        (
          verset: e['verset'] as String,
          forme: '${e['forme']}',
          occurrence: e['occurrence'] as int,
          entite: e['entite'] as String,
        ),
  ];
}

/// La proposition du pré-annotateur pour une parole.
class PropositionLocuteur {
  /// Crée une proposition.
  const PropositionLocuteur({
    required this.verset,
    required this.debut,
    required this.fin,
    required this.entite,
    required this.confiance,
    required this.raison,
    this.excluQui = false,
  });

  /// Identifiant du verset.
  final String verset;

  /// Début de la parole dans le texte du verset (inclus).
  final int debut;

  /// Fin de la parole (exclue).
  final int fin;

  /// Locuteur proposé.
  final String entite;

  /// Confiance, entre 0 et 1.
  final double confiance;

  /// Pourquoi ce locuteur : relu par l'annotateur dans le CSV.
  final String raison;

  /// Vrai pour une parole collective ou incertaine (format LUM-030).
  final bool excluQui;

  /// Vrai si la proposition doit être relue attentivement.
  bool get aVerifier => confiance < seuilConfiance;
}

/// Une parole repérée sans locuteur à proposer.
typedef ParoleSansLocuteur = ({
  String verset,
  int debut,
  int fin,
  String verbe,
});

/// Résultat de la pré-annotation des locuteurs.
class ResultatLocuteurs {
  /// Crée un résultat.
  const ResultatLocuteurs(this.propositions, this.sansLocuteur);

  /// Une proposition par parole, dans l'ordre du texte.
  final List<PropositionLocuteur> propositions;

  /// Paroles repérées dont le locuteur n'est pas nommé à proximité (« Ils
  /// répondirent: ») : à annoter à la main.
  final List<ParoleSansLocuteur> sansLocuteur;
}

/// Un mot : lettres, éventuellement reliées par des traits d'union.
final RegExp _mot = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);

/// Un verbe de parole, puis au plus 60 caractères sans ponctuation forte,
/// puis « : ». Les verbes sont cherchés sur le texte en minuscules, avec
/// les apostrophes typographiques ramenées à « ' ».
final RegExp _introduction = RegExp(
  r"(?<![\p{L}'])"
  r"(dit|disait|disant|dirent|disaient|répondit|répondant|répondirent|"
  r"demanda|demandait|demandèrent|demandaient|s'écria|s'écrièrent|cria|"
  r"criait|crièrent|criaient|reprit|ajouta|interrogea|interrogèrent|déclara)"
  r"(?![\p{L}'])[^.;:?!]{0,60}:",
  unicode: true,
);

final RegExp _blanc = RegExp(r'\s');

/// Pré-annote les locuteurs des [versets] d'un livre (identifiant et texte,
/// dans l'ordre).
ResultatLocuteurs preannoterLocuteurs({
  required List<(String, String)> versets,
  required Map<String, InfosVerset> structure,
  required List<Mention> mentions,
}) {
  // Position de chaque mention de personne ou de peuple dans son verset.
  final parVerset = <String, List<(int, int, String)>>{};
  final textes = {for (final (id, t) in versets) id: t};
  for (final m in mentions) {
    if (!m.entite.startsWith('PERS:') && !m.entite.startsWith('PEUPLE:')) {
      continue;
    }
    final texte = textes[m.verset];
    if (texte == null) continue;
    var rang = 0;
    for (final x in _mot.allMatches(texte)) {
      if (x.group(0) == m.forme && ++rang == m.occurrence) {
        parVerset.putIfAbsent(m.verset, () => []).add((
          x.start,
          x.end,
          m.entite,
        ));
        break;
      }
    }
  }
  for (final liste in parVerset.values) {
    liste.sort((a, b) => a.$1.compareTo(b.$1));
  }

  // 1re passe : toutes les paroles du livre, pour ne jamais prendre un nom
  // cité dans une parole (« C'est Élie ») pour le locuteur d'une autre.
  final detectees = <String, List<_Parole>>{};
  final plages = <String, List<(int, int)>>{};
  for (final (id, texte) in versets) {
    final jesus = structure[id]?.parolesJesus ?? const <(int, int)>[];
    final liste = detectees[id] = _paroles(texte, jesus);
    plages[id] = [...jesus, for (final x in liste) (x.debut, x.fin)];
  }
  bool dansParole(String id, int position) =>
      (plages[id] ?? const []).any((x) => position >= x.$1 && position < x.$2);

  // 2e passe : un locuteur pour chaque parole.
  final propositions = <PropositionLocuteur>[];
  final sansLocuteur = <ParoleSansLocuteur>[];
  for (var i = 0; i < versets.length; i++) {
    final (id, texte) = versets[i];
    final paroles = <PropositionLocuteur>[
      for (final (d, f) in structure[id]?.parolesJesus ?? const <(int, int)>[])
        PropositionLocuteur(
          verset: id,
          debut: d,
          fin: f,
          entite: 'PERS:jesus',
          confiance: confianceParolesJesus,
          raison: r'paroles de Jésus (\wj)',
        ),
    ];
    for (final x in detectees[id]!) {
      final sujet = _sujet(i, x, versets, parVerset, dansParole);
      if (sujet == null) {
        sansLocuteur.add((
          verset: id,
          debut: x.debut,
          fin: x.fin,
          verbe: x.verbe,
        ));
        continue;
      }
      final (entite, confiance, raison) = sujet;
      paroles.add(
        PropositionLocuteur(
          verset: id,
          debut: x.debut,
          fin: x.fin,
          entite: entite,
          confiance: confiance,
          raison: '« ${x.verbe} » : $raison',
          excluQui: x.pluriel || entite.startsWith('PEUPLE:'),
        ),
      );
    }
    paroles.sort((a, b) => a.debut.compareTo(b.debut));
    propositions.addAll(paroles);
  }
  return ResultatLocuteurs(propositions, sansLocuteur);
}

/// Une parole introduite par un verbe : position du verbe, verbe normalisé,
/// plage de la parole.
typedef _Parole = ({
  int verbePosition,
  String verbe,
  bool pluriel,
  int debut,
  int fin,
});

/// Participes : le nom qui les précède est souvent un complément
/// (« ils glorifiaient Dieu, disant: »), d'où une confiance plus basse.
const Set<String> _participes = {'disant', 'repondant'};

/// Paroles introduites par un verbe dans [texte], hors paroles de Jésus.
List<_Parole> _paroles(String texte, List<(int, int)> jesus) {
  final minuscules = texte.toLowerCase().replaceAll('’', "'");
  final introductions = _introduction.allMatches(minuscules).toList();
  final paroles = <_Parole>[];
  for (var k = 0; k < introductions.length; k++) {
    final intro = introductions[k];
    var debut = intro.end;
    while (debut < texte.length && _blanc.hasMatch(texte[debut])) {
      debut++;
    }
    if (debut >= texte.length) continue;
    // Déjà couverte par une parole de Jésus balisée.
    if (jesus.any((j) => debut >= j.$1 - 1 && debut < j.$2)) continue;

    // Fin : la parole de Jésus suivante, la phrase qui introduit la parole
    // suivante, ou la fin du verset.
    var fin = texte.length;
    for (final (d, _) in jesus) {
      if (d > debut && d < fin) fin = d;
    }
    if (k + 1 < introductions.length) {
      final suivante = introductions[k + 1].start;
      final phrase = texte
          .substring(debut, suivante)
          .lastIndexOf(RegExp(r'[.?!;]'));
      final limite = phrase < 0 ? suivante : debut + phrase + 1;
      if (limite < fin) fin = limite;
    }
    while (fin > debut && _blanc.hasMatch(texte[fin - 1])) {
      fin--;
    }
    if (fin <= debut) continue;
    final verbe = normaliser(intro.group(1)!);
    paroles.add((
      verbePosition: intro.start,
      verbe: verbe,
      pluriel: verbesPluriel.contains(verbe),
      debut: debut,
      fin: fin,
    ));
  }
  return paroles;
}

/// Le sujet le plus proche avant le verbe de la parole [x] du verset [i] :
/// (entité, confiance, raison), ou `null`. Les noms cités dans une parole
/// ([dansParole]) ne comptent pas.
(String, double, String)? _sujet(
  int i,
  _Parole x,
  List<(String, String)> versets,
  Map<String, List<(int, int, String)>> parVerset,
  bool Function(String id, int position) dansParole,
) {
  final (id, texte) = versets[i];
  final candidates = [
    for (final c in parVerset[id] ?? const <(int, int, String)>[])
      if (c.$2 <= x.verbePosition && !dansParole(id, c.$1)) c,
  ];
  if (candidates.isNotEmpty) {
    final (_, fin, entite) = candidates.last;
    final entre = texte.substring(fin, x.verbePosition);
    final mots = _mot.allMatches(entre).length;
    final memePhrase = !entre.contains(RegExp(r'[.?!;]'));
    if (x.pluriel) {
      // Plusieurs locuteurs : seulement un sujet de la même phrase
      // (« Jacques et Jean lui dirent: »).
      return memePhrase
          ? (entite, 0.5, 'verbe au pluriel, sujet nommé dans la phrase')
          : null;
    }
    if (_participes.contains(x.verbe)) {
      return (entite, 0.5, 'participe, nom le plus proche');
    }
    if (mots <= 3 && memePhrase) {
      return (entite, 0.9, 'sujet nommé juste avant le verbe');
    }
    if (memePhrase) {
      return (entite, 0.7, 'sujet nommé plus haut dans la phrase');
    }
    return (entite, 0.6, 'nom le plus proche dans le verset');
  }
  if (x.pluriel) return null;
  // « Il dit: » : la dernière personne nommée dans les versets précédents.
  for (var j = i - 1; j >= 0 && j >= i - reculMaxVersets; j--) {
    final (idAvant, _) = versets[j];
    final avantes = [
      for (final c in parVerset[idAvant] ?? const <(int, int, String)>[])
        if (c.$3.startsWith('PERS:') && !dansParole(idAvant, c.$1)) c,
    ];
    if (avantes.isNotEmpty) {
      return (avantes.last.$3, 0.5, 'dernière personne nommée ($idAvant)');
    }
  }
  return null;
}

String _confiance(num c) {
  final texte = c.toStringAsFixed(2);
  return texte.endsWith('0') ? c.toStringAsFixed(1) : texte;
}

String _extrait(String texte) {
  final une = texte.replaceAll('\n', ' ');
  return une.length <= 50 ? une : '${une.substring(0, 49)}…';
}

/// Contenu de `locuteurs.yaml`. Les entrées déjà décidées par un relecteur
/// ([existantes] au statut `valide` ou `corrige`) sont gardées telles
/// quelles ; une proposition qui chevauche l'une d'elles est abandonnée.
String locuteursEnYaml(
  List<PropositionLocuteur> propositions, {
  required Map<String, String> textes,
  List<YamlMap> existantes = const [],
}) {
  final decidees = [
    for (final e in existantes)
      if (e['statut'] == 'valide' || e['statut'] == 'corrige') e,
  ];
  bool chevauche(PropositionLocuteur p) => decidees.any(
    (e) =>
        e['verset'] == p.verset &&
        e['debut'] is int &&
        e['fin'] is int &&
        p.debut < (e['fin'] as int) &&
        (e['debut'] as int) < p.fin,
  );

  final lignes = <(String, int, String)>[];
  for (final e in decidees) {
    final exclu = e['exclu_qui'] == true ? ', exclu_qui: true' : '';
    final c = e['confiance'] is num
        ? ', confiance: ${_confiance(e['confiance'] as num)}'
        : '';
    lignes.add((
      '${e['verset']}',
      e['debut'] is int ? e['debut'] as int : 0,
      '- {verset: ${e['verset']}, debut: ${e['debut']}, fin: ${e['fin']}, '
          'entite: ${e['entite']}, statut: ${e['statut']}$exclu$c}',
    ));
  }
  for (final p in propositions.where((p) => !chevauche(p))) {
    final exclu = p.excluQui ? ', exclu_qui: true' : '';
    final texte = textes[p.verset] ?? '';
    final extrait = p.fin <= texte.length
        ? '  # ${_extrait(texte.substring(p.debut, p.fin))}'
        : '';
    lignes.add((
      p.verset,
      p.debut,
      '- {verset: ${p.verset}, debut: ${p.debut}, fin: ${p.fin}, '
          'entite: ${p.entite}, statut: propose$exclu, '
          'confiance: ${_confiance(p.confiance)}}$extrait',
    ));
  }
  final rang = {
    for (var k = 0; k < textes.length; k++) textes.keys.elementAt(k): k,
  };
  lignes.sort((a, b) {
    final r = (rang[a.$1] ?? 0).compareTo(rang[b.$1] ?? 0);
    return r != 0 ? r : a.$2.compareTo(b.$2);
  });
  final b = StringBuffer()
    ..writeln('# Locuteurs (LUM-032), écrits par')
    ..writeln('# `corpus_tools preannoter-locuteurs`. Les propositions restent')
    ..writeln('# au statut « propose » jusqu’à la décision du relecteur')
    ..writeln('# (LUM-034), qui les passe à « valide » ou « corrige » : une')
    ..writeln(
      '# nouvelle exécution les garde. Le commentaire montre la parole.',
    );
  for (final (_, _, ligne) in lignes) {
    b.writeln(ligne);
  }
  return b.toString();
}

String _champCsv(Object valeur) {
  final texte = '$valeur';
  return texte.contains(RegExp('[",\n]'))
      ? '"${texte.replaceAll('"', '""')}"'
      : texte;
}

/// Contenu de `build/a_verifier_locuteurs_<livre>.csv` : les propositions
/// sous le seuil et les paroles sans locuteur, avec le texte du verset.
String locuteursAVerifierEnCsv(
  ResultatLocuteurs resultat,
  Map<String, String> textes,
) {
  final b = StringBuffer()
    ..writeln('verset,debut,fin,proposition,confiance,raison,parole,texte');
  for (final p in resultat.propositions.where((p) => p.aVerifier)) {
    final texte = textes[p.verset] ?? '';
    b.writeln(
      [
        p.verset,
        p.debut,
        p.fin,
        p.entite,
        _confiance(p.confiance),
        p.raison,
        texte.substring(p.debut, p.fin),
        texte,
      ].map(_champCsv).join(','),
    );
  }
  for (final s in resultat.sansLocuteur) {
    final texte = textes[s.verset] ?? '';
    b.writeln(
      [
        s.verset,
        s.debut,
        s.fin,
        '',
        '',
        '« ${s.verbe} » sans sujet nommé',
        texte.substring(s.debut, s.fin),
        texte,
      ].map(_champCsv).join(','),
    );
  }
  return b.toString();
}
