/// L'état de l'utilisateur, projeté à partir du journal (LUM-071, DOM-01).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../model/journal.dart';
import '../model/projections.dart';

part 'user_state.freezed.dart';

/// L'état d'un livre.
///
/// [events] garde tous les événements du livre dans l'ordre de lecture :
/// c'est ce qui permet à la version incrémentale de recalculer le livre
/// quand un événement arrive en retard (import, synchronisation). Les
/// autres champs ne tiennent compte que des événements postérieurs à la
/// dernière remise à zéro (PROG-12).
@freezed
abstract class BookState with _$BookState {
  const BookState._();

  const factory BookState({
    required String bookId,
    @Default(<JournalEvent>[]) List<JournalEvent> events,

    /// Les versets vus, avec la date et le niveau de la première réponse.
    @Default(<String, SeenVerse>{}) Map<String, SeenVerse> seen,

    /// Les paliers déjà affichés (`MilestoneEvent`).
    @Default(<int>{}) Set<int> shownMilestones,
  }) = _BookState;

  /// Les versets éligibles vus, d'après [facts] (D4).
  int seenEligibleCount(BookFacts facts) {
    var n = 0;
    for (final ids in facts.eligibleVerseIdsByLevel.values) {
      for (final id in ids) {
        if (seen.containsKey(id)) n++;
      }
    }
    return n;
  }
}

/// L'état de l'utilisateur : un [BookState] par livre ouvert.
@freezed
abstract class UserState with _$UserState {
  const UserState._();

  const factory UserState({
    @Default(<String, BookState>{}) Map<String, BookState> books,
  }) = _UserState;

  /// L'état d'un livre, vide s'il n'a encore aucun événement.
  BookState book(String bookId) => books[bookId] ?? BookState(bookId: bookId);
}
