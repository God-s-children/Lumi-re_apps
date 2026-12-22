/// Projection du journal en état de l'utilisateur (LUM-071, PROG-01 à 04,
/// DOM-01).
///
/// Deux façons d'obtenir l'état, qui donnent toujours le même résultat :
/// - [projectJournal] : tout le journal d'un coup ;
/// - [applyEvent] : un événement de plus (version incrémentale).
///
/// Le résultat ne dépend pas de l'ordre d'arrivée des événements : ils sont
/// relus dans l'ordre du journal (date, puis identifiant), et un même
/// `eventId` ne compte qu'une fois.
library;

import '../config/parametres.dart';
import '../journal/event_store.dart';
import '../model/answer.dart';
import '../model/journal.dart';
import '../model/projections.dart';
import 'leitner.dart';
import 'user_state.dart';

/// L'état projeté de tout [journal].
UserState projectJournal(Iterable<JournalEvent> journal) {
  final byBook = <String, Map<String, JournalEvent>>{};
  for (final e in journal) {
    final bookId = bookIdOf(e);
    if (bookId == null) continue;
    (byBook[bookId] ??= {}).putIfAbsent(e.eventId, () => e);
  }
  return UserState(
    books: {
      for (final MapEntry(key: bookId, value: events) in byBook.entries)
        bookId: replayBook(
          bookId,
          events.values.toList()..sort(compareJournalEvents),
        ),
    },
  );
}

/// [state] plus [event] (version incrémentale).
///
/// Un événement déjà connu (même `eventId`) ne change rien. Un événement
/// plus récent que tous les autres du livre est simplement ajouté ; un
/// événement arrivé en retard fait rejouer le livre, pour rester identique
/// à [projectJournal].
UserState applyEvent(UserState state, JournalEvent event) {
  final bookId = bookIdOf(event);
  if (bookId == null) return state;
  final book = state.book(bookId);
  if (book.events.any((e) => e.eventId == event.eventId)) return state;
  final BookState next;
  if (book.events.isEmpty ||
      compareJournalEvents(book.events.last, event) < 0) {
    next = stepBook(book.copyWith(events: [...book.events, event]), event);
  } else {
    next = replayBook(
      bookId,
      [...book.events, event]..sort(compareJournalEvents),
    );
  }
  return state.copyWith(books: {...state.books, bookId: next});
}

/// Rejoue tous les [events] d'un livre, déjà triés dans l'ordre du journal.
BookState replayBook(String bookId, List<JournalEvent> events) {
  var state = BookState(bookId: bookId, events: List.unmodifiable(events));
  for (final e in events) {
    state = stepBook(state, e);
  }
  return state;
}

/// Applique [event] à l'état d'un livre, sans toucher à `events` : [event]
/// est le plus récent de ceux déjà pris en compte.
BookState stepBook(BookState state, JournalEvent event) => switch (event) {
  // PROG-12 : on repart de zéro, sans rien effacer du journal.
  BookResetEvent() => BookState(bookId: state.bookId, events: state.events),
  // PROG-02 et D12 : tous les versets supports, juste ou faux, à n'importe
  // quel niveau ; jamais les versets de contexte ni les distracteurs, qui
  // ne figurent pas dans l'événement.
  AnswerEvent(:final supportVerseIds) =>
    !_reponseAcceptee(state, event)
        ? state
        : _recordAnswer(applyLeitner(state, event), event).copyWith(
            seen: {
              ...state.seen,
              for (final id in supportVerseIds)
                if (!state.seen.containsKey(id))
                  id: SeenVerse(
                    profileId: event.profileId,
                    bookId: state.bookId,
                    verseId: id,
                    firstSeenAt: event.occurredAt,
                    firstSeenLevel: event.level,
                  ),
            },
          ),
  MilestoneEvent(:final threshold) => state.copyWith(
    shownMilestones: {...state.shownMilestones, threshold},
  ),
  SeriesEvent() => _recordSeries(state, event),
  EncouragementShownEvent() => state,
};

/// Début, fin ou abandon d'une série (LUM-072).
BookState _recordSeries(BookState state, SeriesEvent e) {
  final record =
      state.series[e.seriesId] ??
      SeriesRecord(
        seriesId: e.seriesId,
        kind: e.seriesKind,
        level: e.level,
        index: e.seriesIndex,
      );
  // Une série terminée ou abandonnée le reste.
  final outcome = record.isInProgress ? e.seriesEventType : record.outcome;
  return state.copyWith(
    series: {
      ...state.series,
      e.seriesId: record.copyWith(
        outcome: outcome,
        questionCount: record.questionCount ?? e.questionCount,
      ),
    },
  );
}

/// Une réponse n'est prise en compte que dans une série encore ouverte, et
/// seulement la première fois pour une empreinte (LUM-072).
bool _reponseAcceptee(BookState state, AnswerEvent e) {
  final record =
      state.series[e.seriesId] ??
      SeriesRecord(
        seriesId: e.seriesId,
        kind: e.seriesKind,
        level: e.level,
        index: 0,
      );
  return record.isInProgress && !record.answers.containsKey(e.fingerprint);
}

/// Une réponse dans sa série : seule la première réponse à une question
/// compte, et une série terminée ne change plus (LUM-072).
BookState _recordAnswer(BookState state, AnswerEvent e) {
  final record =
      state.series[e.seriesId] ??
      SeriesRecord(
        seriesId: e.seriesId,
        kind: e.seriesKind,
        level: e.level,
        index: 0,
      );
  if (!record.isInProgress || record.answers.containsKey(e.fingerprint)) {
    return state;
  }
  return state.copyWith(
    series: {
      ...state.series,
      e.seriesId: record.copyWith(
        answers: {
          ...record.answers,
          e.fingerprint: e.status == AnswerStatus.correct,
        },
      ),
    },
  );
}

/// Le pourcentage exact d'un livre, de 0 à 100 (PROG-03).
double exactPercentage(BookState state, BookFacts facts) {
  final total = _eligibleCount(facts);
  return total == 0 ? 0 : state.seenEligibleCount(facts) * 100 / total;
}

/// Les paliers franchis et pas encore affichés, du plus petit au plus grand
/// (PROG-04) : l'application affiche l'encouragement, puis enregistre un
/// `MilestoneEvent`.
List<int> pendingMilestones(BookState state, BookFacts facts) {
  final seenCount = state.seenEligibleCount(facts);
  final total = _eligibleCount(facts);
  if (total == 0) return const [];
  return [
    for (final milestone in coverageMilestones)
      // Comparaison en entiers : pas d'arrondi qui ferait franchir 100 %
      // trop tôt.
      if (seenCount * 100 >= milestone * total &&
          !state.shownMilestones.contains(milestone))
        milestone,
  ];
}

/// La progression d'un livre : versets vus, pourcentage et état (PROG-03,
/// PROG-08). Les niveaux sont calculés par LUM-072.
BookProgress coverageProgress(BookState state, BookFacts facts) {
  final seenCount = state.seenEligibleCount(facts);
  final total = _eligibleCount(facts);
  return BookProgress(
    bookId: facts.bookId,
    seenEligibleCount: seenCount,
    eligibleCount: total,
    state: total > 0 && seenCount == total
        ? BookProgressState.covered
        : state.seen.isEmpty
        ? BookProgressState.notStarted
        : BookProgressState.inProgress,
  );
}

int _eligibleCount(BookFacts facts) =>
    facts.eligibleVerseIdsByLevel.values.fold(0, (n, ids) => n + ids.length);
