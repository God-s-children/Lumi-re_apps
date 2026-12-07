/// Encouragements : le contexte d'un événement et le message choisi
/// (section 12). Aucune phrase n'est inventée : chaque message vient de la
/// banque relue (PR-3).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'corpus.dart';
import 'journal.dart';

part 'encouragement.freezed.dart';
part 'encouragement.g.dart';

/// Ce qui vient de se passer, avec les valeurs des variables autorisées
/// (ENC-03). Les champs sans objet restent `null`.
@freezed
abstract class EncouragementContext with _$EncouragementContext {
  const factory EncouragementContext({
    required EncouragementTrigger trigger,

    /// Identifiant de l'événement : la sélection en dépend, de façon
    /// déterministe (ENC-05).
    required String eventId,

    /// Pour `{livre.nomCourt}`, `{livre.formeNominale}` et
    /// `{livre.formeGenitive}`.
    Book? book,

    /// Pour `{categorie}`.
    String? categoryName,

    /// Pour `{score}` et `{total}`.
    int? score,
    int? total,

    /// Pour `{niveau}` et `{serie}`.
    int? level,
    int? seriesIndex,

    /// Pour `{pourcentage}`.
    int? percentage,

    /// Le palier franchi, pour `coverageMilestone`.
    int? milestone,

    /// Pour `{revisionsDues}`.
    int? revisionsDue,

    /// Jours d'absence, pour `returnAfterAbsence`.
    int? absenceDays,
  }) = _EncouragementContext;

  factory EncouragementContext.fromJson(Map<String, dynamic> json) =>
      _$EncouragementContextFromJson(json);
}

/// Un message choisi, variables déjà remplacées.
@freezed
abstract class Encouragement with _$Encouragement {
  const factory Encouragement({
    required String messageId,
    required EncouragementTrigger trigger,
    required String text,
  }) = _Encouragement;

  factory Encouragement.fromJson(Map<String, dynamic> json) =>
      _$EncouragementFromJson(json);
}
