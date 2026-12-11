/// Vie d'une série : démarrage, reprise après un arrêt, abandon et fin
/// (LUM-074, PROG-10), et remise à zéro d'un livre (PROG-12).
library;

import '../model/journal.dart';
import '../model/question.dart';
import '../model/series.dart';
import 'user_state.dart';

/// Où sont gardées les séries générées (LUM-074) : la série est enregistrée
/// **entière**, questions comprises, dès son démarrage, pour être reprise à
/// l'identique après un arrêt de l'application, même si le corpus ou le
/// générateur ont changé entre-temps (PROG-10, PROG-11).
///
/// Implémentations : `InMemorySeriesStore` (tests), puis Drift (LUM-091,
/// LUM-092).
abstract interface class SeriesStore {
  /// Enregistre [series] (remplace une version précédente de même `id`).
  Future<void> save(Series series);

  /// La série d'identifiant [seriesId], ou `null`.
  Future<Series?> load(String seriesId);

  /// Supprime la série [seriesId] (no-op si absente).
  ///
  /// Après fin ou abandon, la reprise (PROG-10) n'a plus besoin du JSON
  /// complet : le journal suffit (PERF-02).
  Future<void> delete(String seriesId);

  /// Supprime toutes les séries dont l'état n'est plus
  /// [SeriesState.inProgress]. Renvoie le nombre de lignes effacées.
  Future<int> purgeFinished();
}

/// Enregistre [series] puis, si elle n'est plus en cours, la retire du
/// magasin (la progression reste dans le journal).
Future<void> persistSeries(SeriesStore store, Series series) async {
  if (series.state == SeriesState.inProgress) {
    await store.save(series);
    return;
  }
  await store.delete(series.id);
}

/// Les champs communs d'un événement du journal.
typedef EventStamp = ({
  String eventId,
  String profileId,
  String deviceId,
  DateTime occurredAt,
  String corpusVersion,
  String generatorVersion,
});

SeriesEvent _seriesEvent(
  Series series,
  SeriesEventType type,
  EventStamp stamp,
) => JournalEvent.series(
  eventId: stamp.eventId,
  profileId: stamp.profileId,
  deviceId: stamp.deviceId,
  occurredAt: stamp.occurredAt.toUtc(),
  corpusVersion: stamp.corpusVersion,
  generatorVersion: stamp.generatorVersion,
  seriesId: series.id,
  seriesEventType: type,
  bookId: series.bookId,
  level: series.level,
  seriesKind: series.kind,
  seriesIndex: series.index,
  seed: type == SeriesEventType.started ? series.seed : null,
  questionCount: type == SeriesEventType.started
      ? series.questions.length
      : null,
) as SeriesEvent;

/// L'événement de démarrage de [series], avec sa graine et son nombre de
/// questions (nécessaire à la validation, LUM-072). À enregistrer en même
/// temps que la série elle-même ([SeriesStore.save]).
SeriesEvent seriesStarted(Series series, EventStamp stamp) =>
    _seriesEvent(series, SeriesEventType.started, stamp);

/// L'événement de fin de [series], une fois toutes ses questions répondues.
SeriesEvent seriesCompleted(Series series, EventStamp stamp) =>
    _seriesEvent(series, SeriesEventType.completed, stamp);

/// L'événement d'abandon explicite de [series] (PROG-10) : elle n'est pas
/// validée, et ses questions sans réponse ne marquent aucun verset.
SeriesEvent seriesAbandoned(Series series, EventStamp stamp) =>
    _seriesEvent(series, SeriesEventType.abandoned, stamp);

/// L'événement de remise à zéro de [bookId] (PROG-12). L'application ne
/// l'enregistre qu'après **deux** confirmations de l'utilisateur (voir
/// [ResetConfirmation]).
BookResetEvent bookReset(String bookId, EventStamp stamp) =>
    JournalEvent.bookReset(
      eventId: stamp.eventId,
      profileId: stamp.profileId,
      deviceId: stamp.deviceId,
      occurredAt: stamp.occurredAt.toUtc(),
      corpusVersion: stamp.corpusVersion,
      generatorVersion: stamp.generatorVersion,
      bookId: bookId,
    ) as BookResetEvent;

/// La double confirmation d'une remise à zéro (PROG-12) : la première
/// confirmation arme la demande, la seconde l'accepte. Toute autre action
/// (annuler, changer de livre) la désarme.
class ResetConfirmation {
  const ResetConfirmation._(this.bookId, this.step);

  /// Aucune demande en cours.
  const ResetConfirmation.none() : this._(null, 0);

  final String? bookId;

  /// 0 : rien ; 1 : première confirmation donnée.
  final int step;

  /// L'utilisateur confirme la remise à zéro de [book]. Renvoie l'état
  /// suivant ; [isConfirmed] devient vrai à la seconde confirmation du
  /// même livre.
  ResetConfirmation confirm(String book) => bookId == book && step >= 1
      ? ResetConfirmation._(book, 2)
      : ResetConfirmation._(book, 1);

  /// Vrai après deux confirmations du même livre.
  bool get isConfirmed => step >= 2;

  /// Annule la demande.
  ResetConfirmation cancel() => const ResetConfirmation.none();
}

/// Les questions de [series] encore sans réponse dans le journal, dans
/// l'ordre de la série.
List<Question> unansweredQuestions(Series series, BookState state) {
  final answered = state.series[series.id]?.answers ?? const {};
  return [
    for (final q in series.questions)
      if (!answered.containsKey(q.fingerprint)) q,
  ];
}

/// L'indice de la première question sans réponse, pour reprendre une
/// série exactement là où elle s'est arrêtée (PROG-10), ou `null` si toutes
/// ont une réponse (la série peut alors être terminée).
int? resumeIndex(Series series, BookState state) {
  final answered = state.series[series.id]?.answers ?? const {};
  for (var i = 0; i < series.questions.length; i++) {
    if (!answered.containsKey(series.questions[i].fingerprint)) return i;
  }
  return null;
}
