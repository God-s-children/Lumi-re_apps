/// Codes des 66 livres (LUM-012, section 3.4 f du document des tickets) :
/// rang canonique, code USFM d'eBible.org, code OSIS et nombre de chapitres.
///
/// Le code OSIS est la clé de tout le projet (identifiants de versets,
/// annotations, journal de l'utilisateur). **Il ne change jamais.**
library;

/// Un livre : son rang (1 à 66), son code USFM, son code OSIS et son nombre
/// de chapitres dans la Segond 1910.
class CodeLivre {
  /// Crée l'entrée d'un livre.
  const CodeLivre(this.rang, this.usfm, this.osis, this.chapitres);

  /// Rang dans le canon protestant (décision D10), de 1 (Genèse) à 66
  /// (Apocalypse).
  final int rang;

  /// Code USFM, tel qu'il apparaît dans la balise `\id` (par exemple `MRK`).
  final String usfm;

  /// Code OSIS (par exemple `Mark`).
  final String osis;

  /// Nombre de chapitres dans la Segond 1910 (section 3.4 f ; LUM-015).
  /// Joël en a 3 et Malachie 4, contre 4 et 3 dans le texte hébreu.
  final int chapitres;
}

/// Les 66 livres, dans l'ordre du canon.
const List<CodeLivre> codesLivres = [
  CodeLivre(1, 'GEN', 'Gen', 50),
  CodeLivre(2, 'EXO', 'Exod', 40),
  CodeLivre(3, 'LEV', 'Lev', 27),
  CodeLivre(4, 'NUM', 'Num', 36),
  CodeLivre(5, 'DEU', 'Deut', 34),
  CodeLivre(6, 'JOS', 'Josh', 24),
  CodeLivre(7, 'JDG', 'Judg', 21),
  CodeLivre(8, 'RUT', 'Ruth', 4),
  CodeLivre(9, '1SA', '1Sam', 31),
  CodeLivre(10, '2SA', '2Sam', 24),
  CodeLivre(11, '1KI', '1Kgs', 22),
  CodeLivre(12, '2KI', '2Kgs', 25),
  CodeLivre(13, '1CH', '1Chr', 29),
  CodeLivre(14, '2CH', '2Chr', 36),
  CodeLivre(15, 'EZR', 'Ezra', 10),
  CodeLivre(16, 'NEH', 'Neh', 13),
  CodeLivre(17, 'EST', 'Esth', 10),
  CodeLivre(18, 'JOB', 'Job', 42),
  CodeLivre(19, 'PSA', 'Ps', 150),
  CodeLivre(20, 'PRO', 'Prov', 31),
  CodeLivre(21, 'ECC', 'Eccl', 12),
  CodeLivre(22, 'SNG', 'Song', 8),
  CodeLivre(23, 'ISA', 'Isa', 66),
  CodeLivre(24, 'JER', 'Jer', 52),
  CodeLivre(25, 'LAM', 'Lam', 5),
  CodeLivre(26, 'EZK', 'Ezek', 48),
  CodeLivre(27, 'DAN', 'Dan', 12),
  CodeLivre(28, 'HOS', 'Hos', 14),
  CodeLivre(29, 'JOL', 'Joel', 3),
  CodeLivre(30, 'AMO', 'Amos', 9),
  CodeLivre(31, 'OBA', 'Obad', 1),
  CodeLivre(32, 'JON', 'Jonah', 4),
  CodeLivre(33, 'MIC', 'Mic', 7),
  CodeLivre(34, 'NAM', 'Nah', 3),
  CodeLivre(35, 'HAB', 'Hab', 3),
  CodeLivre(36, 'ZEP', 'Zeph', 3),
  CodeLivre(37, 'HAG', 'Hag', 2),
  CodeLivre(38, 'ZEC', 'Zech', 14),
  CodeLivre(39, 'MAL', 'Mal', 4),
  CodeLivre(40, 'MAT', 'Matt', 28),
  CodeLivre(41, 'MRK', 'Mark', 16),
  CodeLivre(42, 'LUK', 'Luke', 24),
  CodeLivre(43, 'JHN', 'John', 21),
  CodeLivre(44, 'ACT', 'Acts', 28),
  CodeLivre(45, 'ROM', 'Rom', 16),
  CodeLivre(46, '1CO', '1Cor', 16),
  CodeLivre(47, '2CO', '2Cor', 13),
  CodeLivre(48, 'GAL', 'Gal', 6),
  CodeLivre(49, 'EPH', 'Eph', 6),
  CodeLivre(50, 'PHP', 'Phil', 4),
  CodeLivre(51, 'COL', 'Col', 4),
  CodeLivre(52, '1TH', '1Thess', 5),
  CodeLivre(53, '2TH', '2Thess', 3),
  CodeLivre(54, '1TI', '1Tim', 6),
  CodeLivre(55, '2TI', '2Tim', 4),
  CodeLivre(56, 'TIT', 'Titus', 3),
  CodeLivre(57, 'PHM', 'Phlm', 1),
  CodeLivre(58, 'HEB', 'Heb', 13),
  CodeLivre(59, 'JAS', 'Jas', 5),
  CodeLivre(60, '1PE', '1Pet', 5),
  CodeLivre(61, '2PE', '2Pet', 3),
  CodeLivre(62, '1JN', '1John', 5),
  CodeLivre(63, '2JN', '2John', 1),
  CodeLivre(64, '3JN', '3John', 1),
  CodeLivre(65, 'JUD', 'Jude', 1),
  CodeLivre(66, 'REV', 'Rev', 22),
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
