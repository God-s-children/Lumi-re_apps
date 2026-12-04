/// Notoriété des versets (LUM-025, ANN-A4).
///
/// La notoriété brute d'un verset est la somme des votes positifs des
/// références croisées d'OpenBible.info qui pointent vers lui. Une référence
/// vers une plage (« Matt.6.9-Matt.6.13 ») compte pour chacun de ses versets,
/// même quand elle change de chapitre ou de livre.
/// Les identifiants d'OpenBible.info suivent la versification de la KJV :
/// `data/source/openbible/correspondance_kjv.tsv` les ramène à la Segond.
///
/// La notoriété finale est le rang centile du verset **au sein de son livre**,
/// parmi les versets éligibles (LUM-023), entre 0 et 1. Les ex aequo reçoivent
/// le rang moyen. `data/regles/notoriete_surcharges.yaml` corrige ensuite un
/// passage connu mal noté.
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:corpus_tools/books/osis_codes.dart';
import 'package:yaml/yaml.dart';

/// Texte d'attribution exigé par la licence CC-BY d'OpenBible.info, à
/// afficher dans l'écran « À propos » (LUM-102).
const attributionOpenBible =
    'Références croisées : OpenBible.info, licence CC-BY.';

/// Une référence croisée : verset cible (ou plage) et votes.
typedef ReferenceCroisee = ({String depuis, String vers, int votes});

/// Lit les lignes de `cross_references.txt` (colonnes séparées par des
/// tabulations : verset d'origine, verset ou plage cible, votes). La ligne
/// d'en-tête et les lignes vides sont ignorées. Lève une [FormatException]
/// sur une ligne illisible.
List<ReferenceCroisee> lireReferencesCroisees(Iterable<String> lignes) {
  final references = <ReferenceCroisee>[];
  var numero = 0;
  for (final ligne in lignes) {
    numero++;
    if (ligne.trim().isEmpty || ligne.startsWith('From Verse')) continue;
    final colonnes = ligne.split('\t');
    final votes = colonnes.length == 3 ? int.tryParse(colonnes[2]) : null;
    if (votes == null ||
        !_estIdentifiant(colonnes[0]) ||
        !colonnes[1].split('-').every(_estIdentifiant) ||
        colonnes[1].split('-').length > 2) {
      throw FormatException('Ligne $numero illisible : "$ligne"');
    }
    references.add((depuis: colonnes[0], vers: colonnes[1], votes: votes));
  }
  return references;
}

final RegExp _identifiant = RegExp(r'^[1-3]?[A-Za-z]+\.\d+\.\d+$');

bool _estIdentifiant(String s) => _identifiant.hasMatch(s);

(String, int, int) _decouper(String id) {
  final parties = id.split('.');
  return (parties[0], int.parse(parties[1]), int.parse(parties[2]));
}

/// Lit `correspondance_kjv.tsv` : identifiant KJV -> identifiant Segond.
/// Les lignes commençant par `#` sont des commentaires.
Map<String, String> lireCorrespondance(File fichier) {
  final table = <String, String>{};
  for (final ligne in fichier.readAsLinesSync()) {
    if (ligne.startsWith('#') || ligne.trim().isEmpty) continue;
    final colonnes = ligne.split('\t');
    if (colonnes.length < 2 ||
        !_estIdentifiant(colonnes[0]) ||
        !_estIdentifiant(colonnes[1])) {
      throw FormatException('Ligne illisible dans ${fichier.path} : "$ligne"');
    }
    if (table.containsKey(colonnes[0])) {
      throw FormatException('${colonnes[0]} figure deux fois.');
    }
    table[colonnes[0]] = colonnes[1];
  }
  return table;
}

/// Résultat du calcul de la notoriété brute.
class NotorieteBrute {
  /// Crée un résultat.
  const NotorieteBrute(this.votes, {required this.ignorees});

  /// Somme des votes positifs par identifiant Segond.
  final Map<String, int> votes;

  /// Cibles qui ne correspondent à aucun verset de la Segond, avec le nombre
  /// de fois où elles ont été rencontrées (à surveiller : doit rester vide).
  final Map<String, int> ignorees;
}

/// Calcule la notoriété brute.
///
/// [versetsSegond] est l'ensemble des identifiants de la Segond : une cible
/// absente, même après [correspondance], va dans [NotorieteBrute.ignorees].
/// Les références à votes nuls ou négatifs ne comptent pas. Pour développer
/// une plage qui change de chapitre, la taille d'un chapitre KJV est le plus
/// grand verset que les références elles-mêmes citent.
NotorieteBrute notorieteBrute(
  List<ReferenceCroisee> references, {
  required Set<String> versetsSegond,
  Map<String, String> correspondance = const {},
}) {
  final tailleKjv = <String, int>{};
  void noter(String id) {
    final (livre, chapitre, verset) = _decouper(id);
    final cle = '$livre.$chapitre';
    tailleKjv[cle] = math.max(tailleKjv[cle] ?? 0, verset);
  }

  for (final r in references) {
    noter(r.depuis);
    r.vers.split('-').forEach(noter);
  }

  final votes = <String, int>{};
  final ignorees = <String, int>{};
  for (final r in references) {
    if (r.votes <= 0) continue;
    for (final kjv in _developper(r.vers, tailleKjv)) {
      final segond = correspondance[kjv] ?? kjv;
      if (versetsSegond.contains(segond)) {
        votes[segond] = (votes[segond] ?? 0) + r.votes;
      } else {
        ignorees[segond] = (ignorees[segond] ?? 0) + 1;
      }
    }
  }
  return NotorieteBrute(votes, ignorees: ignorees);
}

Iterable<String> _developper(String cible, Map<String, int> tailleKjv) sync* {
  final bornes = cible.split('-');
  if (bornes.length == 1) {
    yield cible;
    return;
  }
  final (livre1, c1, v1) = _decouper(bornes[0]);
  final (livre2, c2, v2) = _decouper(bornes[1]);
  final rang1 = livreDepuisOsis(livre1).rang;
  final rang2 = livreDepuisOsis(livre2).rang;
  if (rang2 < rang1 || (rang2 == rang1 && (c2 < c1 || (c2 == c1 && v2 < v1)))) {
    throw FormatException('Plage invalide : $cible');
  }
  // Une plage peut changer de livre (« Lev.27.34-Num.1.1 ») : on parcourt
  // les livres dans l'ordre du canon.
  for (final livre in codesLivres.where(
    (l) => l.rang >= rang1 && l.rang <= rang2,
  )) {
    final premier = livre.rang == rang1;
    final dernier = livre.rang == rang2;
    final cFin = dernier ? c2 : livre.chapitres;
    var c = premier ? c1 : 1;
    var v = premier ? v1 : 1;
    while (c < cFin ||
        (c == cFin && v <= (dernier ? v2 : _fin(tailleKjv, livre.osis, c)))) {
      yield '${livre.osis}.$c.$v';
      v++;
      if (c < cFin && v > _fin(tailleKjv, livre.osis, c)) {
        c++;
        v = 1;
      }
    }
  }
}

/// Dernier verset KJV du chapitre, d'après les références elles-mêmes.
int _fin(Map<String, int> tailleKjv, String livre, int chapitre) =>
    tailleKjv['$livre.$chapitre'] ?? 0;

/// Notoriété finale : rang centile de la notoriété brute de chaque verset de
/// [eligibles] au sein de son livre (voir [centileParLivre]).
Map<String, double> notorieteParLivre(
  Map<String, int> brute,
  Iterable<String> eligibles,
) => centileParLivre(brute, eligibles);

/// Rang centile de [valeurs] pour chaque identifiant de [ids], au sein de
/// son livre : 0 pour la plus petite valeur, 1 pour la plus grande. Une
/// valeur absente vaut 0. Les ex aequo reçoivent le rang moyen ; un livre
/// d'un seul verset lui donne 1.
Map<String, double> centileParLivre(
  Map<String, num> valeurs,
  Iterable<String> ids,
) {
  final parLivre = <String, List<String>>{};
  for (final id in ids) {
    parLivre.putIfAbsent(id.split('.').first, () => []).add(id);
  }
  final scores = <String, double>{};
  for (final livre in parLivre.values) {
    final n = livre.length;
    if (n == 1) {
      scores[livre.single] = 1;
      continue;
    }
    final tries = [...livre]
      ..sort((a, b) => (valeurs[a] ?? 0).compareTo(valeurs[b] ?? 0));
    var i = 0;
    while (i < n) {
      final valeur = valeurs[tries[i]] ?? 0;
      var j = i;
      while (j < n && (valeurs[tries[j]] ?? 0) == valeur) {
        j++;
      }
      // Versets i..j-1 ex aequo : rang moyen (i + j - 1) / 2.
      final rang = (i + j - 1) / 2 / (n - 1);
      for (var k = i; k < j; k++) {
        scores[tries[k]] = rang;
      }
      i = j;
    }
  }
  return scores;
}

/// Une surcharge manuelle : versets concernés, notoriété imposée, raison.
typedef SurchargeNotoriete = ({
  List<String> versets,
  double notoriete,
  String commentaire,
});

/// Lit `notoriete_surcharges.yaml` : une liste de
/// `{versets, notoriete, commentaire}`, où `versets` est un identifiant ou une
/// plage du même chapitre (`Matt.6.9-Matt.6.13`). Lève une
/// [FormatException] sur une entrée incomplète, une notoriété hors de
/// [0, 1], un commentaire vide ou un verset en double.
List<SurchargeNotoriete> lireSurcharges(File fichier) {
  final contenu = loadYaml(fichier.readAsStringSync());
  if (contenu == null) return const [];
  if (contenu is! YamlList) {
    throw FormatException('${fichier.path} doit contenir une liste.');
  }
  final vus = <String>{};
  final surcharges = <SurchargeNotoriete>[];
  for (final entree in contenu) {
    if (entree is! YamlMap) {
      throw FormatException('Entrée illisible : $entree');
    }
    final plage = entree['versets'];
    final valeur = entree['notoriete'];
    final commentaire = entree['commentaire'];
    if (plage is! String ||
        valeur is! num ||
        commentaire is! String ||
        commentaire.trim().isEmpty) {
      throw FormatException(
        'Entrée incomplète (versets, notoriete, commentaire) : $entree',
      );
    }
    if (valeur < 0 || valeur > 1) {
      throw FormatException('Notoriété hors de [0, 1] pour $plage : $valeur');
    }
    final bornes = plage.split('-');
    if (bornes.length > 2 || !bornes.every(_estIdentifiant)) {
      throw FormatException('Versets illisibles : $plage');
    }
    final (livre, chapitre, debut) = _decouper(bornes.first);
    final (livre2, chapitre2, fin) = _decouper(bornes.last);
    if (livre != livre2 || chapitre != chapitre2 || fin < debut) {
      throw FormatException(
        'Une surcharge porte sur une plage du même chapitre : $plage',
      );
    }
    final versets = [for (var v = debut; v <= fin; v++) '$livre.$chapitre.$v'];
    for (final id in versets) {
      if (!vus.add(id)) throw FormatException('$id surchargé deux fois.');
    }
    surcharges.add((
      versets: versets,
      notoriete: valeur.toDouble(),
      commentaire: commentaire,
    ));
  }
  return surcharges;
}

/// Applique [surcharges] à [scores] (en place) et renvoie les identifiants
/// surchargés qui ne sont pas des versets éligibles (à corriger dans le
/// fichier).
List<String> appliquerSurcharges(
  Map<String, double> scores,
  List<SurchargeNotoriete> surcharges,
) {
  final inconnus = <String>[];
  for (final s in surcharges) {
    for (final id in s.versets) {
      if (scores.containsKey(id)) {
        scores[id] = s.notoriete;
      } else {
        inconnus.add(id);
      }
    }
  }
  return inconnus;
}

/// Rapport Markdown : les cinq versets les plus notoires de chaque livre,
/// dans l'ordre de [livres].
String rapportNotoriete(
  Map<String, double> scores,
  Map<String, int> brute,
  List<String> livres, {
  Map<String, int> ignorees = const {},
}) {
  final tampon = StringBuffer()
    ..writeln('# Notoriété des versets (LUM-025)')
    ..writeln()
    ..writeln(attributionOpenBible)
    ..writeln()
    ..writeln('${scores.length} versets éligibles notés.')
    ..writeln(
      'Cibles sans verset Segond : ${ignorees.length}'
      '${ignorees.isEmpty ? '' : ' (${ignorees.keys.take(10).join(', ')}…)'}.',
    )
    ..writeln()
    ..writeln('| Livre | Versets | Sans vote | Les 5 plus cités (votes) |')
    ..writeln('| --- | ---: | ---: | --- |');
  for (final livre in livres) {
    final ids = [
      for (final id in scores.keys)
        if (id.split('.').first == livre) id,
    ];
    if (ids.isEmpty) continue;
    final sansVote = ids.where((id) => (brute[id] ?? 0) == 0).length;
    ids.sort((a, b) {
      final c = scores[b]!.compareTo(scores[a]!);
      return c != 0 ? c : (brute[b] ?? 0) - (brute[a] ?? 0);
    });
    final top = ids.take(5).map((id) => '$id (${brute[id] ?? 0})').join(', ');
    tampon.writeln('| $livre | ${ids.length} | $sansVote | $top |');
  }
  return tampon.toString();
}
