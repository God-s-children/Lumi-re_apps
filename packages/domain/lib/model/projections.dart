/// Projections : l'état de l'utilisateur, recalculé à partir du journal
/// (section 8, « Projections », DOM-01).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'question.dart';
import 'utc_date_time.dart';

part 'projections.freezed.dart';
part 'projections.g.dart';

/// État d'un livre pour l'utilisateur.
@JsonEnum(fieldRename: FieldRename.snake)
enum BookProgressState { notStarted, inProgress, covered }

/// Un verset vu (D12 : à la réponse, juste ou fausse).
@freezed
abstract class SeenVerse with _$SeenVerse {
  const factory SeenVerse({
    required String profileId,
    required String bookId,
    required String verseId,
    @UtcDateTimeConverter() required DateTime firstSeenAt,

    /// Niveau de la première question, à titre d'information.
    required int firstSeenLevel,
  }) = _SeenVerse;

  factory SeenVerse.fromJson(Map<String, dynamic> json) =>
      _$SeenVerseFromJson(json);
}

/// Ce que la progression doit savoir du corpus pour un livre.
@freezed
abstract class BookFacts with _$BookFacts {
  const factory BookFacts({
    required String bookId,
    required int levelCount,

    /// Ligne de grille de chaque niveau.
    required Map<int, int> gridRowByLevel,

    /// Versets éligibles de chaque niveau (leur budget, D5).
    required Map<int, List<String>> eligibleVerseIdsByLevel,
  }) = _BookFacts;

  factory BookFacts.fromJson(Map<String, dynamic> json) =>
      _$BookFactsFromJson(json);
}

/// La progression dans un livre.
@freezed
abstract class BookProgress with _$BookProgress {
  const BookProgress._();

  const factory BookProgress({
    required String bookId,

    /// Versets éligibles déjà vus.
    required int seenEligibleCount,

    /// Total des versets éligibles du livre (D4).
    required int eligibleCount,
    @Default(<int>[1]) List<int> unlockedLevels,

    /// Niveaux sans assez de versets nouveaux pour une série (PROG-07).
    @Default(<int>[]) List<int> exhaustedLevels,

    /// Nombre de séries de découverte validées, par niveau.
    @Default(<int, int>{}) Map<int, int> passedSeriesByLevel,
    @Default(BookProgressState.notStarted) BookProgressState state,
  }) = _BookProgress;

  factory BookProgress.fromJson(Map<String, dynamic> json) =>
      _$BookProgressFromJson(json);

  /// Pourcentage affiché, arrondi à l'inférieur : jamais 100 % avant d'y
  /// être (PROG-03).
  int get displayedPercentage =>
      eligibleCount == 0 ? 0 : seenEligibleCount * 100 ~/ eligibleCount;
}

/// Un verset à revoir (révision Leitner, PROG-09).
@freezed
abstract class RevisionItem with _$RevisionItem {
  const factory RevisionItem({
    required String verseId,
    required String bookId,

    /// Boîte de Leitner, de 1 à 5.
    required int box,

    /// Date à partir de laquelle le verset revient (UTC).
    @UtcDateTimeConverter() required DateTime dueAt,

    /// Dernier patron utilisé sur ce verset : la révision en prend un autre
    /// si possible (GEN-09).
    required PatternId lastPatternId,
    required String lastFingerprint,
  }) = _RevisionItem;

  factory RevisionItem.fromJson(Map<String, dynamic> json) =>
      _$RevisionItemFromJson(json);
}
