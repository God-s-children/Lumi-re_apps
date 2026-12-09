import '../model/journal.dart';
import '../model/projections.dart';
import '../model/series.dart';

/// La progression (section 11, Dev B, LUM-071 à LUM-074).
///
/// Chaque méthode est une fonction pure du journal (DOM-01) : rejouer les
/// mêmes événements, dans n'importe quel ordre d'arrivée, donne le même
/// résultat. Les événements antérieurs à un `BookResetEvent` sont ignorés
/// pour ce livre (PROG-12).
abstract interface class ProgressTracker {
  /// Les versets vus d'un livre (D12, PROG-02).
  Set<String> seenVerseIds(String bookId, Iterable<JournalEvent> journal);

  /// La progression dans un livre : pourcentage, niveaux ouverts et
  /// épuisés, séries validées (PROG-03 à PROG-08).
  BookProgress bookProgress(BookFacts facts, Iterable<JournalEvent> journal);

  /// L'état d'une série d'après ses réponses (PROG-06).
  SeriesState seriesState(Series series, Iterable<JournalEvent> journal);

  /// Les versets en révision d'un livre (PROG-09).
  List<RevisionItem> revisionItems(
    String bookId,
    Iterable<JournalEvent> journal,
  );

  /// Les items arrivés à échéance à [now] (UTC).
  List<RevisionItem> dueRevisionItems(
    String bookId,
    Iterable<JournalEvent> journal,
    DateTime now,
  );

  /// Les paliers de couverture franchis entre [before] et [after], et pas
  /// encore enregistrés dans le journal (PROG-04).
  List<int> newMilestones(
    BookProgress before,
    BookProgress after,
    Iterable<JournalEvent> journal,
  );
}
