/// Normalisation et découpage d'une réponse tapée (LUM-060, VAL-01,
/// VAL-02).
library;

import '../text/normaliser.dart';
import 'lexicons.dart';

/// Un mot d'une saisie : sa forme affichée et sa forme normalisée.
class InputWord {
  const InputWord(this.display, this.normalized);

  /// Le mot tel que l'utilisateur l'a tapé, sans la ponctuation autour.
  final String display;

  /// La forme comparable (`normaliser`), sans espace.
  final String normalized;

  /// Vrai pour une négation (`ne`, `pas`, `point`…), toujours significative.
  bool get isNegation => negationWords.contains(normalized);

  /// Vrai pour un mot qui compte dans la comparaison : pas un mot vide, ou
  /// une négation.
  bool get isMeaningful => isNegation || !stopWords.contains(normalized);

  @override
  bool operator ==(Object other) =>
      other is InputWord &&
      other.display == display &&
      other.normalized == normalized;

  @override
  int get hashCode => Object.hash(display, normalized);

  @override
  String toString() => '$display/$normalized';
}

/// Une saisie découpée en mots.
class TypedInput {
  /// Découpe [original] sur les espaces et les apostrophes (« l'Éternel »
  /// donne `l` et `eternel`), puis normalise chaque morceau avec la même
  /// fonction que le corpus (`normaliser`). Un trait d'union sépare aussi
  /// deux mots (« Tais-toi » donne `tais` et `toi`).
  factory TypedInput(String original) => TypedInput._(original, [
    for (final piece in original.split(_separators))
      for (final norm in normaliser(piece).split(' '))
        if (norm.isNotEmpty) InputWord(_withoutPunctuation(piece), norm),
  ]);

  const TypedInput._(this.original, this.words);

  /// La saisie d'origine, à afficher dans le retour (VAL-01).
  final String original;

  /// Tous les mots, dans l'ordre.
  final List<InputWord> words;

  /// Les mots qui comptent : sans les mots vides, avec les négations
  /// (VAL-02).
  List<InputWord> get meaningfulWords => [
    for (final w in words)
      if (w.isMeaningful) w,
  ];

  /// Les formes normalisées des mots qui comptent.
  List<String> get meaningfulForms => [
    for (final w in meaningfulWords) w.normalized,
  ];

  /// Les négations présentes, en formes normalisées.
  Set<String> get negations => {
    for (final w in words)
      if (w.isNegation) w.normalized,
  };
}

final RegExp _separators = RegExp("[\\s'’ʼ]+", unicode: true);
final RegExp _edges = RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true);

String _withoutPunctuation(String piece) => piece.replaceAll(_edges, '');
