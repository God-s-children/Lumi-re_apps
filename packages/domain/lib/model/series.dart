/// Séries de questions (section 8, « Jeu »).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'projections.dart';
import 'question.dart';

part 'series.freezed.dart';
part 'series.g.dart';

/// Découverte (versets jamais vus) ou révision (versets à revoir, Leitner).
@JsonEnum(fieldRename: FieldRename.snake)
enum SeriesKind { discovery, review }

/// État d'une série.
@JsonEnum(fieldRename: FieldRename.snake)
enum SeriesState {
  inProgress,

  /// Terminée, score au moins égal au seuil de sa ligne (PROG-06).
  passed,

  /// Terminée, score sous le seuil.
  failed,

  /// Abandonnée explicitement (PROG-10).
  abandoned,
}

/// Une série de questions, entièrement générée à son lancement : on la
/// reprend à l'identique après un arrêt (PROG-10).
@freezed
abstract class Series with _$Series {
  const factory Series({
    /// UUID, fourni par l'application à la demande de série.
    required String id,
    required String bookId,
    required int level,
    required SeriesKind kind,

    /// Rang de la série pour ce livre, ce niveau et ce type, à partir de 0.
    required int index,

    /// Graine de la série (GEN-02).
    required int seed,
    required List<Question> questions,
    @Default(SeriesState.inProgress) SeriesState state,
  }) = _Series;

  factory Series.fromJson(Map<String, dynamic> json) => _$SeriesFromJson(json);
}

/// Ce que l'application demande au générateur.
@freezed
abstract class SeriesRequest with _$SeriesRequest {
  const factory SeriesRequest({
    /// UUID de la future série.
    required String seriesId,
    required String profileId,
    required String bookId,
    required int level,
    required SeriesKind kind,
    required int index,

    /// Découverte : les versets déjà vus du livre, à ne pas reprendre
    /// (GEN-04).
    @Default(<String>[]) List<String> seenVerseIds,

    /// Révision : les items arrivés à échéance (GEN-09).
    @Default(<RevisionItem>[]) List<RevisionItem> dueItems,

    /// Révision : les empreintes déjà servies, à ne jamais redonner (GEN-09).
    @Default(<String>[]) List<String> servedFingerprints,
  }) = _SeriesRequest;

  factory SeriesRequest.fromJson(Map<String, dynamic> json) =>
      _$SeriesRequestFromJson(json);
}
