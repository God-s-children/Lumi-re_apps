/// Distance d'édition (Levenshtein), plafonnée (LUM-043, distracteurs
/// « très proches »).
library;

/// Nombre minimal d'insertions, suppressions et substitutions pour passer
/// de [a] à [b]. Si la distance dépasse [limit], renvoie `limit + 1`.
int editDistance(String a, String b, {int limit = 3}) {
  if (a == b) return 0;
  if ((a.length - b.length).abs() > limit) return limit + 1;
  if (a.isEmpty) return b.length > limit ? limit + 1 : b.length;
  if (b.isEmpty) return a.length > limit ? limit + 1 : a.length;

  var prev = [for (var j = 0; j <= b.length; j++) j];
  var curr = List<int>.filled(b.length + 1, 0);
  for (var i = 1; i <= a.length; i++) {
    curr[0] = i;
    var rowMin = curr[0];
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      curr[j] = _min3(prev[j] + 1, curr[j - 1] + 1, prev[j - 1] + cost);
      if (curr[j] < rowMin) rowMin = curr[j];
    }
    if (rowMin > limit) return limit + 1;
    final tmp = prev;
    prev = curr;
    curr = tmp;
  }
  return prev[b.length];
}

int _min3(int a, int b, int c) {
  final m = a < b ? a : b;
  return m < c ? m : c;
}
