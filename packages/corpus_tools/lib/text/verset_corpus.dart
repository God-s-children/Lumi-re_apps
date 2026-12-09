/// Verset prêt pour le corpus (LUM-013) : identifiant, texte affiché (NFC)
/// et texte normalisé, stocké à côté pour les lexiques et le validateur.
library;

import 'package:domain/domain.dart';

import '../books/osis_codes.dart';
import '../ids/verse_ids.dart';
import '../usfm/raw_verse.dart';

/// Un verset du corpus.
class VersetCorpus {
  /// Crée un verset du corpus.
  const VersetCorpus({
    required this.id,
    required this.ordre,
    required this.texte,
    required this.texteNormalise,
  });

  /// Identifiant stable (`Mark.4.39`, LUM-012).
  final String id;

  /// Ordre numérique (`41004039`, LUM-012).
  final int ordre;

  /// Texte affiché, en NFC.
  final String texte;

  /// Texte passé par `normaliser()` du paquet `domain`.
  final String texteNormalise;
}

/// Prépare un verset lu dans un fichier USFM.
VersetCorpus versetCorpus(RawVerse verset) {
  final osis = livreDepuisUsfm(verset.livreUsfm).osis;
  final texte = formeAffichee(verset.texte);
  return VersetCorpus(
    id: idVerset(osis, verset.chapitre, verset.verset),
    ordre: ordreNumerique(osis, verset.chapitre, verset.verset),
    texte: texte,
    texteNormalise: normaliser(texte),
  );
}
