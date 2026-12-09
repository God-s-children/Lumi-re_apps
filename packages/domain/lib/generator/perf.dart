/// Mesures de performance du générateur (LUM-053, GEN-10).
library;

import '../config/parametres.dart';
import '../model/series.dart';
import '../ports/series_generator.dart';

/// Résultat d'une mesure de génération de série.
class SeriesPerfSample {
  const SeriesPerfSample({
    required this.elapsedMicros,
    required this.questionCount,
    required this.perQuestionMicros,
  });

  final int elapsedMicros;
  final int questionCount;

  /// Moyenne par question (microsecondes).
  final double perQuestionMicros;

  bool get withinSeriesBudget => elapsedMicros <= maxSeriesGenerationMicros;

  bool get withinQuestionBudget =>
      perQuestionMicros <= maxQuestionGenerationMicros;
}

/// Chronomètre [generator.buildSeries] et dérive le coût moyen par question.
Future<SeriesPerfSample?> measureSeriesGeneration(
  SeriesGenerator generator,
  SeriesRequest request,
) async {
  final sw = Stopwatch()..start();
  final series = await generator.buildSeries(request);
  sw.stop();
  if (series == null || series.questions.isEmpty) return null;
  final n = series.questions.length;
  return SeriesPerfSample(
    elapsedMicros: sw.elapsedMicroseconds,
    questionCount: n,
    perQuestionMicros: sw.elapsedMicroseconds / n,
  );
}
