/// Codes des 66 livres (LUM-012, section 3.4 f du document des tickets) :
/// rang canonique, code USFM d'eBible.org et code OSIS.
///
/// Le code OSIS est la clé de tout le projet (identifiants de versets,
/// annotations, journal de l'utilisateur). **Il ne change jamais.**
library;

/// Un livre : son rang (1 à 66), son code USFM et son code OSIS.
class CodeLivre {
  /// Crée l'entrée d'un livre.
  const CodeLivre(this.rang, this.usfm, this.osis);

  /// Rang dans le canon protestant (décision D10), de 1 (Genèse) à 66
  /// (Apocalypse).
  final int rang;

  /// Code USFM, tel qu'il apparaît dans la balise `\id` (par exemple `MRK`).
  final String usfm;

  /// Code OSIS (par exemple `Mark`).
  final String osis;
}

/// Les 66 livres, dans l'ordre du canon.
const List<CodeLivre> codesLivres = [
  CodeLivre(1, 'GEN', 'Gen'),
  CodeLivre(2, 'EXO', 'Exod'),
  CodeLivre(3, 'LEV', 'Lev'),
  CodeLivre(4, 'NUM', 'Num'),
  CodeLivre(5, 'DEU', 'Deut'),
  CodeLivre(6, 'JOS', 'Josh'),
  CodeLivre(7, 'JDG', 'Judg'),
  CodeLivre(8, 'RUT', 'Ruth'),
  CodeLivre(9, '1SA', '1Sam'),
  CodeLivre(10, '2SA', '2Sam'),
  CodeLivre(11, '1KI', '1Kgs'),
  CodeLivre(12, '2KI', '2Kgs'),
  CodeLivre(13, '1CH', '1Chr'),
  CodeLivre(14, '2CH', '2Chr'),
  CodeLivre(15, 'EZR', 'Ezra'),
  CodeLivre(16, 'NEH', 'Neh'),
  CodeLivre(17, 'EST', 'Esth'),
  CodeLivre(18, 'JOB', 'Job'),
  CodeLivre(19, 'PSA', 'Ps'),
  CodeLivre(20, 'PRO', 'Prov'),
  CodeLivre(21, 'ECC', 'Eccl'),
  CodeLivre(22, 'SNG', 'Song'),
  CodeLivre(23, 'ISA', 'Isa'),
  CodeLivre(24, 'JER', 'Jer'),
  CodeLivre(25, 'LAM', 'Lam'),
  CodeLivre(26, 'EZK', 'Ezek'),
  CodeLivre(27, 'DAN', 'Dan'),
  CodeLivre(28, 'HOS', 'Hos'),
  CodeLivre(29, 'JOL', 'Joel'),
  CodeLivre(30, 'AMO', 'Amos'),
  CodeLivre(31, 'OBA', 'Obad'),
  CodeLivre(32, 'JON', 'Jonah'),
  CodeLivre(33, 'MIC', 'Mic'),
  CodeLivre(34, 'NAM', 'Nah'),
  CodeLivre(35, 'HAB', 'Hab'),
  CodeLivre(36, 'ZEP', 'Zeph'),
  CodeLivre(37, 'HAG', 'Hag'),
  CodeLivre(38, 'ZEC', 'Zech'),
  CodeLivre(39, 'MAL', 'Mal'),
  CodeLivre(40, 'MAT', 'Matt'),
  CodeLivre(41, 'MRK', 'Mark'),
  CodeLivre(42, 'LUK', 'Luke'),
  CodeLivre(43, 'JHN', 'John'),
  CodeLivre(44, 'ACT', 'Acts'),
  CodeLivre(45, 'ROM', 'Rom'),
  CodeLivre(46, '1CO', '1Cor'),
  CodeLivre(47, '2CO', '2Cor'),
  CodeLivre(48, 'GAL', 'Gal'),
  CodeLivre(49, 'EPH', 'Eph'),
  CodeLivre(50, 'PHP', 'Phil'),
  CodeLivre(51, 'COL', 'Col'),
  CodeLivre(52, '1TH', '1Thess'),
  CodeLivre(53, '2TH', '2Thess'),
  CodeLivre(54, '1TI', '1Tim'),
  CodeLivre(55, '2TI', '2Tim'),
  CodeLivre(56, 'TIT', 'Titus'),
  CodeLivre(57, 'PHM', 'Phlm'),
  CodeLivre(58, 'HEB', 'Heb'),
  CodeLivre(59, 'JAS', 'Jas'),
  CodeLivre(60, '1PE', '1Pet'),
  CodeLivre(61, '2PE', '2Pet'),
  CodeLivre(62, '1JN', '1John'),
  CodeLivre(63, '2JN', '2John'),
  CodeLivre(64, '3JN', '3John'),
  CodeLivre(65, 'JUD', 'Jude'),
  CodeLivre(66, 'REV', 'Rev'),
];

final Map<String, CodeLivre> _parUsfm = {
  for (final livre in codesLivres) livre.usfm: livre,
};

final Map<String, CodeLivre> _parOsis = {
  for (final livre in codesLivres) livre.osis: livre,
};

/// Livre correspondant au code USFM [usfm].
///
/// Lève une [ArgumentError] si le code n'est pas l'un des 66 livres.
CodeLivre livreDepuisUsfm(String usfm) =>
    _parUsfm[usfm] ??
    (throw ArgumentError.value(usfm, 'usfm', 'code USFM inconnu'));

/// Livre correspondant au code OSIS [osis].
///
/// Lève une [ArgumentError] si le code n'est pas l'un des 66 livres.
CodeLivre livreDepuisOsis(String osis) =>
    _parOsis[osis] ??
    (throw ArgumentError.value(osis, 'osis', 'code OSIS inconnu'));
