/// Format de la banque d'encouragements (LUM-081, ENC-02) :
/// `data/encouragements/banque.yaml`, puis la table `encouragements` de
/// `corpus.sqlite`.
///
/// Les clés sont en anglais (D24). Les variables des textes restent celles
/// d'ENC-03 (`{livre.formeGenitive}`…) : voir render.dart.
// L'annotation JSON sur le constructeur est la façon prévue par freezed.
// ignore_for_file: invalid_annotation_target
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../model/journal.dart';

part 'bank.freezed.dart';
part 'bank.g.dart';

/// Conditions facultatives d'un message : toutes doivent être vraies pour
/// qu'il soit choisi (LUM-083). Une condition absente ne filtre rien.
@freezed
abstract class EncouragementConditions with _$EncouragementConditions {
  @JsonSerializable(includeIfNull: false)
  const factory EncouragementConditions({
    /// Part minimale de bonnes réponses, de 0 à 1 (`score / total`).
    double? scoreMin,

    /// Part maximale de bonnes réponses, de 0 à 1.
    double? scoreMax,

    /// Nom de la catégorie du livre, par exemple « Évangiles ».
    String? category,
    int? levelMin,
    int? levelMax,

    /// Palier de couverture : 10, 25, 50, 75 ou 100.
    int? milestone,

    /// Nombre minimal de révisions dues, par exemple 2 pour accorder un
    /// pluriel (guide éditorial, section 3).
    int? revisionsMin,
  }) = _EncouragementConditions;

  factory EncouragementConditions.fromJson(Map<String, dynamic> json) =>
      _$EncouragementConditionsFromJson(json);
}

/// Un message de la banque.
@freezed
abstract class EncouragementMessage with _$EncouragementMessage {
  const EncouragementMessage._();

  const factory EncouragementMessage({
    /// Identifiant stable, par exemple `coverage_milestone_50_01`.
    required String id,
    required EncouragementTrigger trigger,
    @Default(EncouragementConditions()) EncouragementConditions conditions,

    /// Le texte, avec ses variables (ENC-03).
    required String text,

    /// Qui a relu le message (LUM-085) ; vide tant qu'il n'est pas relu.
    @Default('') String reviewedBy,

    /// Date de la relecture, `AAAA-MM-JJ`.
    @Default('') String reviewedOn,

    /// Seuls les messages actifs et relus peuvent s'afficher (PR-3).
    @Default(false) bool active,
  }) = _EncouragementMessage;

  factory EncouragementMessage.fromJson(Map<String, dynamic> json) =>
      _$EncouragementMessageFromJson(json);

  /// Vrai si le message a un relecteur et une date de relecture valide.
  bool get isReviewed =>
      reviewedBy.trim().isNotEmpty &&
      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(reviewedOn) &&
      DateTime.tryParse(reviewedOn) != null;
}
