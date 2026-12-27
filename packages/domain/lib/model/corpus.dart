/// Modèles du corpus, en lecture seule (section 8 de la feuille de route,
/// « Corpus »). Ils reflètent `corpus.sqlite` (LUM-016).
///
/// Le texte des versets est celui de la Segond 1910, **tel quel** : aucun
/// modèle ne le modifie (décision D24, règle de vérité).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'corpus.freezed.dart';
part 'corpus.g.dart';

/// Testament d'un livre.
@JsonEnum(fieldRename: FieldRename.snake)
enum Testament { oldTestament, newTestament }

/// Catégorie d'un mot masquable (LUM-024). [other] : un nom commun (D26).
@JsonEnum(fieldRename: FieldRename.snake)
enum MaskableCategory { properName, divineTitle, other, number }

/// Catégorie de livres : Pentateuque, Évangiles… (section 3.4 des tickets).
@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required Testament testament,

    /// Ordre d'affichage, à partir de 1.
    required int rank,
  }) = _Category;

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);
}

/// Un livre de la Bible (LUM-014).
@freezed
abstract class Book with _$Book {
  const factory Book({
    /// Code OSIS, par exemple `Mark`.
    required String id,

    /// Rang canonique, de 1 à 66.
    required int rank,

    /// Nom court de la Segond, par exemple « Marc ».
    required String shortName,

    /// Nom long de la Segond, par exemple « Évangile selon Marc ».
    required String longName,

    /// « l'Évangile selon Marc », pour les encouragements.
    required String nominalForm,

    /// « de l'Évangile selon Marc », pour les encouragements.
    required String genitiveForm,
    required Testament testament,
    required String categoryId,
    required int chapterCount,

    /// Nombre de niveaux, de 1 à 10 (ANN-ALLOC-1).
    required int levelCount,

    /// Vrai si le livre est annoté à la main (palier B) : les patrons
    /// `who`, `episode`, `order` et `trueFalse` deviennent possibles.
    @Default(false) bool hasTierB,
  }) = _Book;

  factory Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);
}

/// Un chapitre d'un livre.
@freezed
abstract class Chapter with _$Chapter {
  const factory Chapter({
    required String bookId,
    required int number,
    required int verseCount,
  }) = _Chapter;

  factory Chapter.fromJson(Map<String, dynamic> json) =>
      _$ChapterFromJson(json);
}

/// Un verset, avec son texte exact.
@freezed
abstract class Verse with _$Verse {
  const factory Verse({
    /// Identifiant stable `Livre.chapitre.verset`, par exemple `Mark.4.39`
    /// (LUM-012).
    required String id,
    required String bookId,
    required int chapter,
    required int number,

    /// Texte affiché, en NFC, exactement celui de la Segond 1910.
    required String text,

    /// Texte normalisé (VAL-01), pour les comparaisons.
    required String normalizedText,
  }) = _Verse;

  factory Verse.fromJson(Map<String, dynamic> json) => _$VerseFromJson(json);
}

/// Un mot qu'une question peut masquer (LUM-024).
@freezed
abstract class MaskableWord with _$MaskableWord {
  const factory MaskableWord({
    /// Position du premier caractère du mot dans `Verse.text`.
    required int start,

    /// Position du dernier caractère, incluse : le mot est
    /// `text.substring(start, end + 1)`.
    required int end,
    required MaskableCategory category,

    /// Intérêt du mot pour une question : plus il est élevé, plus le mot
    /// est intéressant à masquer (LUM-024, arrondi au centième, de 0 à 3
    /// environ).
    required double score,
  }) = _MaskableWord;

  factory MaskableWord.fromJson(Map<String, dynamic> json) =>
      _$MaskableWordFromJson(json);
}

/// Annotation de palier A d'un verset (section 7).
@freezed
abstract class VerseAnnotation with _$VerseAnnotation {
  const factory VerseAnnotation({
    required String verseId,
    required bool eligible,

    /// Raison de l'exclusion d'un verset non éligible (`trop_court`…).
    String? exclusionReason,

    /// Mots masquables, du plus intéressant au moins intéressant.
    @Default(<MaskableWord>[]) List<MaskableWord> maskableWords,

    /// Notoriété, de 0 à 1 (LUM-025).
    required double notoriety,

    /// Difficulté, de 0 à 1 (LUM-026).
    required double difficulty,

    /// Niveau alloué ; `null` si le verset n'est pas éligible.
    int? level,

    /// Vrai si le verset peut être mal compris sans son contexte : il est
    /// toujours affiché avec des versets voisins (GEN-07).
    @Default(false) bool sensitiveOutOfContext,

    /// Vrai si le verset convient aussi au titre d'un autre épisode : il ne
    /// sert jamais à « De quel épisode ? » (LUM-110).
    @Default(false) bool excludedFromEpisode,
  }) = _VerseAnnotation;

  factory VerseAnnotation.fromJson(Map<String, dynamic> json) =>
      _$VerseAnnotationFromJson(json);
}

/// Budget d'un niveau : sa ligne de grille et son nombre de versets
/// (LUM-027).
@freezed
abstract class LevelAllocation with _$LevelAllocation {
  const factory LevelAllocation({
    required String bookId,
    required int level,

    /// Ligne de la grille des niveaux (section 9), de 1 à 10.
    required int gridRow,
    required int verseCount,
  }) = _LevelAllocation;

  factory LevelAllocation.fromJson(Map<String, dynamic> json) =>
      _$LevelAllocationFromJson(json);
}

/// Une forme du lexique des noms propres (LUM-022), pour le validateur
/// (VAL-04).
@freezed
abstract class ProperName with _$ProperName {
  const factory ProperName({
    /// Forme normalisée, par exemple `jean`.
    required String normalizedForm,

    /// Forme de référence, par exemple « Jean ».
    required String canonicalForm,

    /// Type : personne, lieu, peuple…
    required String type,
  }) = _ProperName;

  factory ProperName.fromJson(Map<String, dynamic> json) =>
      _$ProperNameFromJson(json);
}

/// Identité d'une version du corpus (LUM-016).
@freezed
abstract class CorpusManifest with _$CorpusManifest {
  const factory CorpusManifest({
    required String corpusVersion,

    /// Somme SHA-256 de `corpus.sqlite`.
    required String checksum,
    required String allocationVersion,
  }) = _CorpusManifest;

  factory CorpusManifest.fromJson(Map<String, dynamic> json) =>
      _$CorpusManifestFromJson(json);
}
