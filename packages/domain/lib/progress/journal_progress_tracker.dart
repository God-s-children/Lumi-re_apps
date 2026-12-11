import '../config/parametres.dart';
import '../model/journal.dart';
import '../model/projections.dart';
import '../model/series.dart';
import '../ports/progress_tracker.dart';
import 'leitner.dart';
import 'levels.dart';
import 'projection.dart';
import 'user_state.dart';

/// [ProgressTracker] (interface de LUM-040) sur la projection du journal
/// (LUM-071 à LUM-073).
///
/// Chaque appel reprojette le journal donné : c'est simple et toujours
/// juste, mais **coûteux** si [journal] est tout le magasin à chaque
/// réponse. Préférer [LiveJournal] (PERF-01) : un [UserState] tenu à jour
/// avec `applyEvent`, puis les fonctions de `projection.dart`,
/// `levels.dart` et `leitner.dart` sur `state.book(...)`.
class JournalProgressTracker implements ProgressTracker {
  const JournalProgressTracker();

  BookState _book(String bookId, Iterable<JournalEvent> journal) =>
      projectJournal(journal).book(bookId);

  @override
  Set<String> seenVerseIds(String bookId, Iterable<JournalEvent> journal) =>
      _book(bookId, journal).seen.keys.toSet();

  @override
  BookProgress bookProgress(BookFacts facts, Iterable<JournalEvent> journal) =>
      _bookProgress(_book(facts.bookId, journal), facts);

  @override
  SeriesState seriesState(Series series, Iterable<JournalEvent> journal) {
    final record = _book(series.bookId, journal).series[series.id];
    if (record == null) return SeriesState.inProgress;
    return seriesStateOf(
      record,
      gridRow: series.questions.isEmpty
          ? series.level
          : series.questions.first.gridRow,
      questionCount: series.questions.length,
    );
  }

  @override
  List<RevisionItem> revisionItems(
    String bookId,
    Iterable<JournalEvent> journal,
  ) => revisionQueue(_book(bookId, journal));

  @override
  List<RevisionItem> dueRevisionItems(
    String bookId,
    Iterable<JournalEvent> journal,
    DateTime now,
  ) => dueItems(_book(bookId, journal), now);

  @override
  List<int> newMilestones(
    BookProgress before,
    BookProgress after,
    Iterable<JournalEvent> journal,
  ) {
    final shown = _book(after.bookId, journal).shownMilestones;
    bool reached(BookProgress p, int t) =>
        p.eligibleCount > 0 && p.seenEligibleCount * 100 >= t * p.eligibleCount;
    return [
      for (final t in coverageMilestones)
        if (reached(after, t) && !reached(before, t) && !shown.contains(t)) t,
    ];
  }
}

/// La fonction `bookProgress` de levels.dart, que la méthode du même nom
/// masque dans la classe.
BookProgress _bookProgress(BookState state, BookFacts facts) =>
    bookProgress(state, facts);
