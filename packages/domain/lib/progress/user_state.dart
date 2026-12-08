/// L'état de l'utilisateur, projeté à partir du journal (LUM-071, DOM-01).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../model/journal.dart';
import '../model/projections.dart';
import '../model/series.dart';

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

    /// Les séries du livre, par identifiant (LUM-072).
    @Default(<String, SeriesRecord>{}) Map<String, SeriesRecord> series,

    /// La file de révision Leitner, par verset (LUM-073).
    @Default(<String, RevisionItem>{}) Map<String, RevisionItem> revision,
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

/// Une série telle que le journal la raconte (LUM-072).
@freezed
abstract class SeriesRecord with _$SeriesRecord {
  const SeriesRecord._();

  const factory SeriesRecord({
    required String seriesId,
    required SeriesKind kind,
    required int level,
    required int index,

    /// Le nombre de questions, donné par l'événement `started` ; `null` si
    /// le journal ne le contient pas (la série ne peut alors pas être
    /// validée).
    int? questionCount,

    /// `started` tant que la série n'est ni terminée ni abandonnée.
    @Default(SeriesEventType.started) SeriesEventType outcome,

    /// Juste ou faux, par empreinte de question : la première réponse à une
    /// question compte, les suivantes sont ignorées.
    @Default(<String, bool>{}) Map<String, bool> answers,
  }) = _SeriesRecord;

  /// Nombre de réponses justes.
  int get correctCount => answers.values.where((c) => c).length;

  /// Vrai tant que la série n'est ni terminée ni abandonnée.
  bool get isInProgress => outcome == SeriesEventType.started;

  /// Vrai si chaque question de la série a reçu une réponse.
  bool get isComplete =>
      questionCount != null && answers.length >= questionCount!;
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
