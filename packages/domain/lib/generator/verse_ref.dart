/// Références de versets (`Gen.1.1`) et appartenance à un épisode.
library;

import '../model/tier_b.dart';

/// Livre, chapitre et numéro d'un identifiant de verset ; `null` s'il est
/// mal formé.
(String, int, int)? parseVerseRef(String id) {
  final parts = id.split('.');
  if (parts.length != 3) return null;
  final c = int.tryParse(parts[1]);
  final n = int.tryParse(parts[2]);
  if (c == null || n == null) return null;
  return (parts[0], c, n);
}

/// Rang d'une référence dans son livre.
int verseRefKey((String, int, int) ref) => ref.$2 * 1000 + ref.$3;

/// Vrai si [verseId] est dans l'épisode [p].
bool inPericope(String verseId, Pericope p) {
  final v = parseVerseRef(verseId);
  return v != null && _bounds(p, v) != null;
}

/// Premier et dernier rang de [p] s'il contient [v], sinon `null`.
(int, int)? _bounds(Pericope p, (String, int, int) v) {
  final a = parseVerseRef(p.firstVerseId);
  final b = parseVerseRef(p.lastVerseId);
  if (a == null || b == null || v.$1 != a.$1) return null;
  final bounds = (verseRefKey(a), verseRefKey(b));
  final key = verseRefKey(v);
  return key >= bounds.$1 && key <= bounds.$2 ? bounds : null;
}

/// Les versets du même épisode qu'un verset donné.
///
/// Tout le livre est comparé au même verset : les épisodes de ce verset sont
/// cherchés une seule fois, à la première question (LUM-053).
class SamePericope {
  SamePericope(this.verseId, this._pericopes);

  final String verseId;
  final List<Pericope> _pericopes;

  late final (String, int, int)? _ref = parseVerseRef(verseId);
  late final List<(int, int)> _ranges = [
    if (_ref case final v?)
      for (final p in _pericopes) ?_bounds(p, v),
  ];

  // Les candidats d'un même verset se suivent : la dernière réponse sert.
  String? _lastId;
  bool _last = false;

  /// Vrai si [otherId] partage un épisode avec [verseId].
  bool contains(String otherId) {
    if (_ranges.isEmpty) return false;
    if (otherId == _lastId) return _last;
    _lastId = otherId;
    final o = parseVerseRef(otherId);
    if (o == null || o.$1 != _ref!.$1) return _last = false;
    final key = verseRefKey(o);
    return _last = _ranges.any((r) => key >= r.$1 && key <= r.$2);
  }
}
