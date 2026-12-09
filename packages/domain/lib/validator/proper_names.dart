/// Noms propres et noms voisins (LUM-062, VAL-04) : le garde-fou contre la
/// pire erreur possible, accepter le mauvais personnage.
library;

import '../config/parametres.dart';
import '../model/corpus.dart';
import '../text/normaliser.dart';
import 'distance.dart';

/// Un nom du lexique, avec ses formes.
class _Name {
  _Name(this.canonical, Iterable<String> normalizedForms)
    : keys = {accentKey(canonical)},
      norms = {normaliser(canonical), ...normalizedForms};

  /// Forme de référence, par exemple « Saül ».
  final String canonical;

  /// Formes en minuscules, **avec** leurs accents (« saül »).
  final Set<String> keys;

  /// Formes normalisées, sans accents (« saul »).
  final Set<String> norms;
}

/// Le lexique des noms propres, pour le validateur.
///
/// Il se construit à partir de `CorpusRepository.properNames()`. Les formes
/// de même `canonicalForm` sont un seul nom (ses variantes). Les entrées non
/// relues du premier jet (`a_verifier`) ne doivent pas y figurer.
class ProperNameLexicon {
  ProperNameLexicon(Iterable<ProperName> entries) {
    final forms = <String, Set<String>>{};
    for (final e in entries) {
      (forms[e.canonicalForm] ??= {}).add(e.normalizedForm);
    }
    _names = [
      for (final MapEntry(key: canonical, value: f) in forms.entries)
        _Name(canonical, f),
    ];
    _allNorms = {for (final n in _names) ...n.norms};
  }

  late final List<_Name> _names;
  late final Set<String> _allNorms;

  /// Nombre de noms distincts.
  int get length => _names.length;

  /// Vrai si [normalized] (forme sans accents, un ou plusieurs mots) est un
  /// nom du lexique.
  bool isProperName(String normalized) => _allNorms.contains(normalized);

  /// Vrai si [typed] est accepté pour le nom attendu, donné par ses formes
  /// acceptées ([acceptedForms] : la forme du verset, puis les variantes).
  ///
  /// 1. Accents, majuscules et ponctuation sont ignorés pour compter les
  ///    fautes ; une seule faute au plus (`properNameMaxTypos`), quelle que
  ///    soit la sévérité. Une variante du nom attendu est acceptée sans
  ///    faute.
  /// 2. Anti-confusion : refus si la typedNorm est aussi proche, ou plus
  ///    proche, d'un **autre** nom du lexique (Abram et Abraham, Marie et
  ///    Marthe).
  /// 3. Deux noms qui ne diffèrent que par les accents (Saul et Saül) :
  ///    taper exactement l'autre est refusé.
  bool accepts(String typed, List<String> acceptedForms) =>
      check(typed, acceptedForms).accepted;

  /// Comme [accepts], avec la raison d'un refus.
  ProperNameCheck check(String typed, List<String> acceptedForms) {
    final typedNorm = normaliser(typed);
    final typedKey = accentKey(typed);
    final expectedNorms = {for (final f in acceptedForms) normaliser(f)};
    final expectedKeys = {for (final f in acceptedForms) accentKey(f)};
    // Le nom attendu et ses variantes du lexique. Une forme acceptée est
    // d'abord cherchée parmi les formes de référence (avec accents) ; sinon,
    // parmi les variantes (le verset peut porter « Nabuchodonosor » pour
    // « Nebucadnetsar »), mais seulement si un seul nom correspond : deux
    // noms qui ne diffèrent que par l'accent (Saul, Saül) ne sont jamais
    // confondus.
    final expected = <_Name>{};
    for (final f in acceptedForms) {
      final byKey = _names.where((n) => n.keys.contains(accentKey(f)));
      if (byKey.isNotEmpty) {
        expected.addAll(byKey);
        continue;
      }
      final byNorm = _names.where((n) => n.norms.contains(normaliser(f)));
      if (byNorm.length == 1) expected.add(byNorm.single);
    }
    for (final n in expected) {
      expectedNorms.addAll(n.norms);
      expectedKeys.addAll(n.keys);
    }
    final distance = [for (final f in expectedNorms) typoDistance(typedNorm, f)]
        .fold<int>(1 << 30, (a, b) => b < a ? b : a);
    if (distance > properNameMaxTypos) {
      return ProperNameCheck.refused(
        'plus de $properNameMaxTypos faute sur un nom propre',
      );
    }
    for (final other in _names) {
      if (other.keys.any(expectedKeys.contains)) continue; // le même nom
      if (other.norms.any(expectedNorms.contains)) {
        // Même nom sans les accents : seuls les accents les distinguent.
        if (other.keys.contains(typedKey)) {
          return ProperNameCheck.refused('autre nom : ${other.canonical}');
        }
        continue;
      }
      for (final f in other.norms) {
        if ((f.length - typedNorm.length).abs() > distance) continue;
        if (typoDistance(typedNorm, f) <= distance) {
          return ProperNameCheck.refused('trop proche de ${other.canonical}');
        }
      }
    }
    return const ProperNameCheck.accepted();
  }
}

/// Le résultat du contrôle d'un nom propre.
class ProperNameCheck {
  const ProperNameCheck.accepted() : accepted = true, reason = null;
  const ProperNameCheck.refused(String this.reason) : accepted = false;

  final bool accepted;

  /// Pourquoi la typedNorm est refusée, pour le retour à l'utilisateur.
  final String? reason;
}

final RegExp _nonLetters = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

/// Forme d'un nom en minuscules, composée (NFC), **avec** ses accents,
/// sans ponctuation : « Saül » donne `saül`, « Saul » donne `saul`.
String accentKey(String text) =>
    formeAffichee(text)
        .toLowerCase()
        .replaceAll('’', "'")
        .replaceAll(_nonLetters, ' ')
        .trim();
