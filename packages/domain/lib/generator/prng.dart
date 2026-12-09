/// Générateur pseudo-aléatoire 32 bits (Mulberry32), déterministe (LUM-042).
///
/// Toute opération reste dans 32 bits via [_u32] et [_mul32] : la
/// multiplication 32×32 ne passe jamais par un produit > 2⁵³ (sinon Chrome
/// perd des bits, PR-5). Interdit : `dart:math Random`.
library;

/// Mulberry32 : une graine → une suite reproductible d'entiers 32 bits.
class Prng {
  /// [seed] : entier quelconque ; seuls les 32 bits bas sont retenus.
  Prng(int seed) : _state = _u32(seed);

  int _state;

  /// Prochain entier dans `[0, 2³²)`.
  int nextUint32() {
    _state = _u32(_state + 0x6D2B79F5);
    var t = _state;
    t = _mul32(t ^ (t >>> 15), t | 1);
    t = _u32(t ^ _u32(t + _mul32(t ^ (t >>> 7), t | 61)));
    return _u32(t ^ (t >>> 14));
  }

  /// Entier uniforme dans `[0, max)` (rejet pour éviter le biais du modulo).
  ///
  /// Correspond à `entier(max)` du ticket.
  int nextInt(int max) {
    if (max <= 0) {
      throw ArgumentError.value(max, 'max', 'doit être > 0');
    }
    // 0x100000000 et non `1 << 32` : sur le Web, le décalage est tronqué
    // à 5 bits et `1 << 32` vaut 1 → boucle infinie.
    const two32 = 0x100000000;
    final threshold = (two32 ~/ max) * max;
    while (true) {
      final r = nextUint32();
      if (r < threshold) return r % max;
    }
  }

  /// Fisher–Yates : renvoie une nouvelle liste, permutation de [items].
  ///
  /// Correspond à `melanger(liste)` du ticket.
  List<T> shuffle<T>(List<T> items) {
    final list = List<T>.of(items);
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }

  /// Tirage pondéré : index `i` avec poids [weights]`[i]` (entiers ≥ 0).
  ///
  /// Correspond à `tirerPondere(poids)` du ticket. La somme des poids doit
  /// être > 0.
  int weightedIndex(List<int> weights) {
    if (weights.isEmpty) {
      throw ArgumentError.value(weights, 'weights', 'liste vide');
    }
    var total = 0;
    for (final w in weights) {
      if (w < 0) {
        throw ArgumentError.value(w, 'weights', 'poids négatif');
      }
      total += w;
    }
    if (total <= 0) {
      throw ArgumentError.value(weights, 'weights', 'somme nulle');
    }
    var r = nextInt(total);
    for (var i = 0; i < weights.length; i++) {
      r -= weights[i];
      if (r < 0) return i;
    }
    return weights.length - 1;
  }
}

/// Force un entier dans `[0, 2³²)`.
int _u32(int x) => x.toUnsigned(32);

/// Produit 32×32 → 32 bits bas, sans dépasser 2⁵³ en chemin (Web).
int _mul32(int a, int b) {
  a = _u32(a);
  b = _u32(b);
  final aL = a & 0xFFFF;
  final aH = a >>> 16;
  final bL = b & 0xFFFF;
  final bH = b >>> 16;
  final lo = aL * bL;
  final mid = aL * bH + aH * bL;
  return _u32(lo + ((mid & 0xFFFF) << 16));
}
