/// Difficulté des versets (LUM-026, ANN-A5).
///
/// `difficulté = pN × (1 − notoriété) + pL × longueur + pD × densité`, où :
/// - la notoriété vient de LUM-025 (centile par livre, entre 0 et 1) ;
/// - la longueur est le rang centile du nombre de mots porteurs de sens du
///   verset au sein de son livre, entre 0 (le plus court) et 1 (le plus long) ;
/// - la densité est la part de noms propres parmi les mots porteurs.
///
/// Les poids pN, pL, pD sont `DIFF_POIDS_NOTORIETE`, `DIFF_POIDS_LONGUEUR` et
/// `DIFF_POIDS_NOMS` (`packages/domain/lib/config/parametres.dart`). Ils sont
/// positifs et de somme 1, ce qui garde la difficulté entre 0 et 1.
library;

import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/annotation/notoriete.dart';
import 'package:domain/config/parametres.dart';

/// Les trois poids de la difficulté.
class PoidsDifficulte {
  /// Crée des poids ; ils doivent être positifs et de somme 1 (vérifié par
  /// [verifier]).
  const PoidsDifficulte({
    required this.notoriete,
    required this.longueur,
    required this.noms,
  });

  /// Les poids de `parametres.dart`.
  static const PoidsDifficulte parametres = PoidsDifficulte(
    notoriete: diffPoidsNotoriete,
    longueur: diffPoidsLongueur,
    noms: diffPoidsNoms,
  );

  /// Poids de (1 − notoriété).
  final double notoriete;

  /// Poids de la longueur normalisée.
  final double longueur;

  /// Poids de la densité de noms propres.
  final double noms;

  /// Lève une [ArgumentError] si un poids est négatif ou si leur somme
  /// s'écarte de 1.
  void verifier() {
    if (notoriete < 0 || longueur < 0 || noms < 0) {
      throw ArgumentError('Poids de difficulté négatif : $this');
    }
    if ((notoriete + longueur + noms - 1).abs() > 1e-9) {
      throw ArgumentError('Les poids de difficulté doivent faire 1 : $this');
    }
  }

  @override
  String toString() =>
      'notoriété $notoriete, longueur $longueur, noms propres $noms';
}

/// Difficulté d'un verset, entre 0 et 1. Chaque composante doit être entre
/// 0 et 1, sinon [ArgumentError].
double difficulte({
  required double notoriete,
  required double longueur,
  required double densiteNomsPropres,
  PoidsDifficulte poids = PoidsDifficulte.parametres,
}) {
  poids.verifier();
  for (final (nom, valeur) in [
    ('notoriété', notoriete),
    ('longueur', longueur),
    ('densité de noms propres', densiteNomsPropres),
  ]) {
    if (valeur.isNaN || valeur < 0 || valeur > 1) {
      throw ArgumentError('$nom hors de [0, 1] : $valeur');
    }
  }
  final d =
      poids.notoriete * (1 - notoriete) +
      poids.longueur * longueur +
      poids.noms * densiteNomsPropres;
  // Les arrondis flottants ne doivent pas faire sortir de [0, 1].
  return d.clamp(0.0, 1.0).toDouble();
}

/// Difficulté de chaque verset noté dans [notorietes] (les versets
/// éligibles), à partir de son statut d'éligibilité dans [statuts] (nombre
/// de mots porteurs et de noms propres). Lève une [ArgumentError] si un
/// verset n'a pas de statut.
Map<String, double> difficultes(
  Map<String, double> notorietes,
  Map<String, StatutEligibilite> statuts, {
  PoidsDifficulte poids = PoidsDifficulte.parametres,
}) {
  StatutEligibilite statut(String id) =>
      statuts[id] ?? (throw ArgumentError("$id : pas de statut d'éligibilité"));

  final longueurs = centileParLivre({
    for (final id in notorietes.keys) id: statut(id).motsPorteurs,
  }, notorietes.keys);
  return {
    for (final MapEntry(key: id, value: n) in notorietes.entries)
      id: difficulte(
        notoriete: n,
        longueur: longueurs[id]!,
        densiteNomsPropres: statut(id).motsPorteurs == 0
            ? 0
            : statut(id).nomsPropres / statut(id).motsPorteurs,
        poids: poids,
      ),
  };
}

/// Rapport Markdown : par livre, la difficulté minimale, médiane et
/// maximale, et les trois versets les plus faciles, dans l'ordre de
/// [livres].
String rapportDifficulte(Map<String, double> scores, List<String> livres) {
  final tampon = StringBuffer()
    ..writeln('# Difficulté des versets (LUM-026)')
    ..writeln()
    ..writeln(
      'Poids : ${PoidsDifficulte.parametres} '
      '(`packages/domain/lib/config/parametres.dart`).',
    )
    ..writeln()
    ..writeln('${scores.length} versets éligibles notés.')
    ..writeln()
    ..writeln('| Livre | Versets | Min | Médiane | Max | Les 3 plus faciles |')
    ..writeln('| --- | ---: | ---: | ---: | ---: | --- |');
  String f(double x) => x.toStringAsFixed(2);
  for (final livre in livres) {
    final ids = [
      for (final id in scores.keys)
        if (id.split('.').first == livre) id,
    ]..sort((a, b) => scores[a]!.compareTo(scores[b]!));
    if (ids.isEmpty) continue;
    final valeurs = [for (final id in ids) scores[id]!];
    tampon.writeln(
      '| $livre | ${ids.length} | ${f(valeurs.first)} '
      '| ${f(valeurs[valeurs.length ~/ 2])} | ${f(valeurs.last)} '
      '| ${ids.take(3).join(', ')} |',
    );
  }
  return tampon.toString();
}
