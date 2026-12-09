import '../model/series.dart';

/// Le générateur de séries (section 9, Dev A).
///
/// Implémentations : `FakeSeriesGenerator` (tests, LUM-040), puis le vrai
/// générateur (LUM-050, LUM-051).
///
/// Il est déterministe (GEN-01) : la même demande, sur le même corpus,
/// donne la même série. Chaque question qu'il produit respecte
/// `questionProblems` (décision D24).
abstract interface class SeriesGenerator {
  /// Version du générateur, enregistrée dans chaque question et chaque
  /// réponse.
  String get version;

  /// Construit la série demandée.
  ///
  /// Renvoie `null` si aucune série n'est possible : niveau épuisé en
  /// découverte (GEN-04), ou pas assez d'items dus en révision (GEN-09).
  Future<Series?> buildSeries(SeriesRequest request);
}
