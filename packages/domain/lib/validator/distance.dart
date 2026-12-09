/// Distance entre deux mots et fautes tolérées (LUM-061, VAL-03).
library;

import 'dart:math';

import '../config/parametres.dart';
import '../model/question.dart';

/// Distance de Damerau-Levenshtein, variante « alignement de chaînes
/// optimal » : le nombre minimal de lettres insérées, supprimées,
/// remplacées, ou de paires de lettres voisines inversées, pour passer de
/// [a] à [b]. Calculée sur les caractères Unicode, pas sur les octets.
///
/// `typoDistance('moise', 'mosie')` vaut 1 (inversion).
int typoDistance(String a, String b) {
  final s = a.runes.toList();
  final t = b.runes.toList();
  if (s.isEmpty) return t.length;
  if (t.isEmpty) return s.length;
  // d[i][j] : distance entre les i premières lettres de s et les j
  // premières de t.
  final d = List.generate(s.length + 1, (_) => List.filled(t.length + 1, 0));
  for (var i = 0; i <= s.length; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j <= t.length; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= s.length; i++) {
    for (var j = 1; j <= t.length; j++) {
      final cost = s[i - 1] == t[j - 1] ? 0 : 1;
      var v = min(
        min(d[i - 1][j] + 1, d[i][j - 1] + 1), // suppression, insertion
        d[i - 1][j - 1] + cost, // remplacement
      );
      if (i > 1 && j > 1 && s[i - 1] == t[j - 2] && s[i - 2] == t[j - 1]) {
        v = min(v, d[i - 2][j - 2] + 1); // inversion de deux voisines
      }
      d[i][j] = v;
    }
  }
  return d[s.length][t.length];
}

/// Fautes tolérées sur [expected] (forme normalisée) selon [severity]
/// (table de la section 4.4, lue dans `parametres.dart`).
int typoTolerance(Severity severity, String expected) {
  final thresholds = typoToleranceBySeverity[severity.name]!;
  final length = expected.runes.length;
  if (length <= shortWordMaxLength) return thresholds[0];
  if (length <= mediumWordMaxLength) return thresholds[1];
  return thresholds[2];
}

/// Vrai si [typed] est accepté pour [expected] (formes normalisées) : sa
/// distance ne dépasse pas la tolérance.
bool isWithinTolerance(String typed, String expected, Severity severity) =>
    typoDistance(typed, expected) <= typoTolerance(severity, expected);
