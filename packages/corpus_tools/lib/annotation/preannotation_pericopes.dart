/// Pré-annotateur des péricopes (LUM-032, ANN-B4).
///
/// Il propose un découpage du livre en épisodes, sans trou ni chevauchement.
/// Une coupure est proposée :
///
/// - à chaque changement de chapitre, et avant un titre de section (`\s1`) :
///   confiance 0,9 ;
/// - avant un verset qui commence par une transition (« Après cela »,
///   « Le lendemain », « Jésus partit »…) : confiance 0,7 ;
/// - à chaque début de paragraphe (`\p`) : confiance 0,5.
///
/// La confiance d'une péricope est celle de sa coupure de début. Le
/// relecteur (LUM-036) fusionne, découpe et donne un titre ; le titre de
/// section de l'USFM, quand il y en a un, est repris comme proposition.
library;

import 'package:domain/domain.dart';
import 'package:yaml/yaml.dart';

import 'structure_usfm.dart';

/// Titre d'une péricope qui n'a pas de titre de section.
const String titreATrouver = 'À titrer';

/// Débuts de verset qui marquent une transition, sous leur forme normalisée
/// (`normaliser`, LUM-013). Pas de « Il s'en alla » ni de « Ils arrivèrent » :
/// avec un simple pronom, la phrase continue le plus souvent le même récit.
const List<String> transitions = [
  'apres cela',
  'apres ces choses',
  'le lendemain',
  'ce meme jour',
  'des le matin',
  'le soir etant venu',
  'le soir venu',
  'quand le sabbat fut passe',
  'lorsque le sabbat fut passe',
  'six jours apres',
  'deux jours apres',
  'quelques jours apres',
  'le premier jour',
  'jesus partit',
  'jesus s en alla',
  'jesus sortit',
  'jesus etant sorti',
  'jesus se retira',
  'jesus quitta',
];

/// Une péricope proposée.
class PropositionPericope {
  /// Crée une proposition.
  const PropositionPericope({
    required this.debut,
    required this.fin,
    required this.titre,
    required this.confiance,
    required this.raison,
  });

  /// Premier verset (inclus).
  final String debut;

  /// Dernier verset (inclus).
  final String fin;

  /// Titre proposé : le titre de section, ou [titreATrouver].
  final String titre;

  /// Confiance de la coupure de début, entre 0 et 1.
  final double confiance;

  /// Pourquoi la péricope commence ici.
  final String raison;
}

/// Propose les péricopes des [versets] d'un livre (identifiant et texte,
/// dans l'ordre).
List<PropositionPericope> preannoterPericopes({
  required List<(String, String)> versets,
  required Map<String, InfosVerset> structure,
}) {
  String chapitre(String id) => id.substring(0, id.lastIndexOf('.'));

  final coupures = <(int, double, String, String?)>[];
  for (var i = 0; i < versets.length; i++) {
    final (id, texte) = versets[i];
    final infos = structure[id];
    final titre = infos?.titreSection;
    final debutNormalise = ' ${normaliser(texte)} ';
    final transition = transitions
        .where((t) => debutNormalise.startsWith(' $t '))
        .firstOrNull;
    final (double, String)? raison;
    if (i == 0) {
      raison = (0.9, 'début du livre');
    } else if (chapitre(versets[i - 1].$1) != chapitre(id)) {
      raison = (0.9, 'nouveau chapitre');
    } else if (titre != null) {
      raison = (0.9, 'titre de section');
    } else if (transition != null) {
      raison = (0.7, 'transition « $transition »');
    } else if (infos?.debutParagraphe ?? false) {
      raison = (0.5, 'paragraphe');
    } else {
      raison = null;
    }
    if (raison != null) coupures.add((i, raison.$1, raison.$2, titre));
  }

  return [
    for (var k = 0; k < coupures.length; k++)
      PropositionPericope(
        debut: versets[coupures[k].$1].$1,
        fin:
            versets[k + 1 < coupures.length
                    ? coupures[k + 1].$1 - 1
                    : versets.length - 1]
                .$1,
        titre: coupures[k].$4 ?? titreATrouver,
        confiance: coupures[k].$2,
        raison: coupures[k].$3,
      ),
  ];
}

String _confiance(num c) {
  final texte = c.toStringAsFixed(2);
  return texte.endsWith('0') ? c.toStringAsFixed(1) : texte;
}

String _guillemets(String texte) => '"${texte.replaceAll('"', r'\"')}"';

/// Contenu de `pericopes.yaml`.
///
/// Les péricopes déjà décidées ([existantes] sans statut ou au statut
/// `valide` ou `corrige`) sont gardées telles quelles ; une proposition qui
/// en chevauche une est abandonnée. [rangs] donne le rang de chaque verset
/// dans le livre.
String pericopesEnYaml(
  List<PropositionPericope> propositions, {
  required String livre,
  required Map<String, int> rangs,
  List<YamlMap> existantes = const [],
}) {
  final decidees = [
    for (final e in existantes)
      if (e['statut'] == null ||
          e['statut'] == 'valide' ||
          e['statut'] == 'corrige')
        e,
  ];
  final plagesDecidees = [
    for (final e in decidees)
      if (rangs[e['debut']] != null && rangs[e['fin']] != null)
        (rangs[e['debut']]!, rangs[e['fin']]!),
  ];
  final idsPris = {for (final e in decidees) '${e['id']}'};

  final lignes = <(int, String)>[];
  for (final e in decidees) {
    final statut = e['statut'] == null ? '' : ', statut: ${e['statut']}';
    lignes.add((
      rangs[e['debut']] ?? -1,
      '- {id: ${e['id']}, titre: ${_guillemets('${e['titre']}')}, '
          'debut: ${e['debut']}, fin: ${e['fin']}$statut}',
    ));
  }
  var numero = 0;
  final prefixe = 'PER:${livre.toLowerCase()}-';
  for (final p in propositions) {
    final d = rangs[p.debut]!;
    final f = rangs[p.fin]!;
    if (plagesDecidees.any((x) => d <= x.$2 && x.$1 <= f)) continue;
    String id;
    do {
      id = '$prefixe${(++numero).toString().padLeft(3, '0')}';
    } while (idsPris.contains(id));
    lignes.add((
      d,
      '- {id: $id, titre: ${_guillemets(p.titre)}, debut: ${p.debut}, '
          'fin: ${p.fin}, statut: propose, '
          'confiance: ${_confiance(p.confiance)}}  # ${p.raison}',
    ));
  }
  lignes.sort((a, b) => a.$1.compareTo(b.$1));
  final b = StringBuffer()
    ..writeln('# Péricopes (LUM-032), écrites par')
    ..writeln('# `corpus_tools preannoter-pericopes`. Les propositions restent')
    ..writeln('# au statut « propose » : le relecteur (LUM-036) fusionne,')
    ..writeln('# découpe, donne un titre, puis passe le statut à « valide » ou')
    ..writeln('# « corrige ». Une nouvelle exécution garde ses décisions. Le')
    ..writeln('# commentaire donne la raison de la coupure.');
  for (final (_, ligne) in lignes) {
    b.writeln(ligne);
  }
  return b.toString();
}
