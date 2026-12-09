/// Normalisation du texte (LUM-013, VAL-01).
///
/// Une seule fonction, partagée par les outils du corpus **et** par le
/// validateur : les deux côtés ne peuvent pas diverger. Elle doit donner le
/// même résultat sur la VM Dart et dans le navigateur.
library;

import 'package:unorm_dart/unorm_dart.dart' as unorm;

final RegExp _diacritiques = RegExp(r'\p{M}', unicode: true);
final RegExp _horsLettresEtChiffres = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Forme comparable d'un texte, pour les lexiques et le validateur.
///
/// Étapes (VAL-01) : décomposition NFD, suppression des diacritiques,
/// minuscules, `’` remplacée par `'`, `œ` par `oe`, `æ` par `ae`, tout ce
/// qui n'est ni lettre ni chiffre (ponctuation, apostrophes, guillemets,
/// tirets, espaces insécables) remplacé par une espace, espaces fusionnées.
///
/// « L’Éternel dit à Moïse : » donne `l eternel dit a moise`.
String normaliser(String texte) => unorm
    .nfd(texte)
    .replaceAll(_diacritiques, '')
    .toLowerCase()
    .replaceAll('\u2019', "'")
    .replaceAll('œ', 'oe')
    .replaceAll('æ', 'ae')
    .replaceAll(_horsLettresEtChiffres, ' ')
    .trim();

/// Forme affichée d'un texte : composée en NFC, sans autre changement
/// (l'apostrophe `’`, les espaces insécables et les guillemets sont gardés).
String formeAffichee(String texte) => unorm.nfc(texte);
