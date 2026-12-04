/// Un verset tel qu'il sort d'un fichier USFM (LUM-011), avant toute
/// normalisation.
class RawVerse {
  /// Crée un verset brut.
  const RawVerse(this.livreUsfm, this.chapitre, this.verset, this.texte);

  /// Code USFM du livre, lu dans la balise `\id` (par exemple `MRK`).
  final String livreUsfm;

  /// Numéro du chapitre (balise `\c`).
  final int chapitre;

  /// Numéro du verset (balise `\v`).
  final int verset;

  /// Texte du verset, sans balises, notes ni titres de section, avec les
  /// espaces regroupés.
  final String texte;

  @override
  bool operator ==(Object other) =>
      other is RawVerse &&
      other.livreUsfm == livreUsfm &&
      other.chapitre == chapitre &&
      other.verset == verset &&
      other.texte == texte;

  @override
  int get hashCode => Object.hash(livreUsfm, chapitre, verset, texte);

  @override
  String toString() => '$livreUsfm $chapitre:$verset $texte';
}
