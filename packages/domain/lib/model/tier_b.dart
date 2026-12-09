/// Annotations de palier B, faites à la main (section 7) : qui est qui, qui
/// parle, épisodes et suites d'événements. Marc et Genèse au lancement.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'tier_b.freezed.dart';
part 'tier_b.g.dart';

/// Une personne, un lieu ou un groupe désigné dans le texte.
@freezed
abstract class Entity with _$Entity {
  const factory Entity({
    /// Par exemple `PERS:jean-baptiste`.
    required String id,

    /// Type : `PERS`, `LIEU`, `GROUPE`…
    required String type,

    /// Nom affiché, sans ambiguïté : « Jean-Baptiste », pas « Jean ».
    required String displayName,
    String? description,
  }) = _Entity;

  factory Entity.fromJson(Map<String, dynamic> json) => _$EntityFromJson(json);
}

/// Une mention d'une entité dans un verset (B1).
@freezed
abstract class Mention with _$Mention {
  const factory Mention({
    required String verseId,

    /// Position du premier caractère dans `Verse.text`.
    required int start,

    /// Position du dernier caractère, incluse.
    required int end,

    /// Forme exacte du texte, par exemple « il ».
    required String form,
    required String entityId,
  }) = _Mention;

  factory Mention.fromJson(Map<String, dynamic> json) =>
      _$MentionFromJson(json);
}

/// Une parole rapportée et la personne qui la prononce (B3, LUM-032).
@freezed
abstract class SpeakerAnnotation with _$SpeakerAnnotation {
  const factory SpeakerAnnotation({
    required String verseId,

    /// Position du premier caractère de la parole dans `Verse.text`.
    required int start,

    /// Position du dernier caractère, incluse.
    required int end,
    required String entityId,
  }) = _SpeakerAnnotation;

  factory SpeakerAnnotation.fromJson(Map<String, dynamic> json) =>
      _$SpeakerAnnotationFromJson(json);
}

/// Un événement d'une suite racontée, pour le patron `order` (B2).
///
/// Nommé `StoryEvent` pour ne pas le confondre avec les événements du
/// journal.
@freezed
abstract class StoryEvent with _$StoryEvent {
  const factory StoryEvent({
    required String id,
    required String bookId,

    /// Identifiant de la suite, par exemple `tempete-apaisee`.
    required String sequence,

    /// Place dans la suite, à partir de 1.
    required int rank,

    /// Libellé affiché, relu par l'équipe.
    required String label,

    /// Le verset qui porte l'événement : il devient « vu » à la réponse.
    required String keyVerseId,
    @Default(<String>[]) List<String> verseIds,
  }) = _StoryEvent;

  factory StoryEvent.fromJson(Map<String, dynamic> json) =>
      _$StoryEventFromJson(json);
}

/// Un épisode du texte, pour le patron `episode` (B4, LUM-032).
@freezed
abstract class Pericope with _$Pericope {
  const factory Pericope({
    /// Par exemple `PER:mark-036`.
    required String id,
    required String bookId,

    /// Titre, par exemple « La tempête apaisée ».
    required String title,
    required String firstVerseId,
    required String lastVerseId,
  }) = _Pericope;

  factory Pericope.fromJson(Map<String, dynamic> json) =>
      _$PericopeFromJson(json);
}
