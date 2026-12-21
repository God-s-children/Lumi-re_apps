import 'dart:math' as math;

import 'package:domain/domain.dart';

/// Un endroit de la Bible : un livre (code OSIS) et un de ses chapitres.
class Lieu {
  const Lieu(this.idLivre, this.chapitre);

  /// Code OSIS, par exemple `Ps`.
  final String idLivre;

  /// Numéro du chapitre, à partir de 1.
  final int chapitre;

  /// L'adresse de lecture, par exemple `/bible/Ps/23`.
  String get adresse => '/bible/$idLivre/$chapitre';

  @override
  bool operator ==(Object other) =>
      other is Lieu && other.idLivre == idLivre && other.chapitre == chapitre;

  @override
  int get hashCode => Object.hash(idLivre, chapitre);

  @override
  String toString() => '$idLivre $chapitre';
}

/// Un livre dans le plan de la Bible : ses noms et le nombre de versets de
/// chacun de ses chapitres.
class LivrePlan {
  LivrePlan({
    required this.livre,
    required this.versetsParChapitre,
    required this.versetsAvant,
  });

  final Book livre;

  /// Nombre de versets de chaque chapitre, le premier à l'indice 0.
  final List<int> versetsParChapitre;

  /// Nombre de versets de tous les livres qui précèdent celui-ci.
  final int versetsAvant;

  String get id => livre.id;

  /// Nom court de la Segond, par exemple « Psaumes ».
  ///
  /// Le numéro d'un livre (« 1 Thessaloniciens ») est suivi d'une espace
  /// insécable : il ne se retrouve jamais seul en bout de ligne quand le
  /// texte est agrandi.
  String get nom =>
      livre.shortName.replaceFirstMapped(_numero, (m) => '${m[1]}\u00A0');

  static final _numero = RegExp(r'^(\d) ');

  int get nombreChapitres => versetsParChapitre.length;

  int get nombreVersets => versetsParChapitre.fold(0, (a, b) => a + b);
}

/// Le plan de la Bible, lu une fois dans le corpus : l'ordre des 66 livres,
/// leurs chapitres et le nombre de versets de chacun.
///
/// Il sert à trois choses : la table des livres, la navigation d'un
/// chapitre à l'autre (en passant d'un livre au suivant), et la place d'un
/// chapitre dans l'épaisseur du volume, qui règle la tranche dorée et le
/// nombre de pages feuilletées.
class PlanBible {
  PlanBible._(this.livres, this.totalVersets)
    : _parId = {for (final l in livres) l.id: l};

  /// Construit le plan à partir des livres du corpus et de leurs chapitres
  /// (par code OSIS).
  ///
  /// Un corpus partiel (les tests) peut ne pas lister tous les chapitres
  /// d'un livre : les manquants comptent pour la moyenne des chapitres
  /// connus, pour que la position dans le volume reste plausible.
  factory PlanBible.depuis(
    List<Book> livres,
    Map<String, List<Chapter>> chapitres,
  ) {
    final tries = [...livres]..sort((a, b) => a.rank.compareTo(b.rank));
    final plan = <LivrePlan>[];
    var avant = 0;
    for (final livre in tries) {
      final connus = {
        for (final c in chapitres[livre.id] ?? const <Chapter>[])
          c.number: c.verseCount,
      };
      final nombre = math.max(
        livre.chapterCount,
        connus.keys.fold(0, math.max),
      );
      final moyenne = connus.isEmpty
          ? _versetsParDefaut
          : (connus.values.fold(0, (a, b) => a + b) / connus.length).round();
      final versets = [for (var n = 1; n <= nombre; n++) connus[n] ?? moyenne];
      final l = LivrePlan(
        livre: livre,
        versetsParChapitre: versets,
        versetsAvant: avant,
      );
      plan.add(l);
      avant += l.nombreVersets;
    }
    return PlanBible._(List.unmodifiable(plan), avant);
  }

  /// La taille d'un chapitre inconnu, quand aucun chapitre du livre n'est
  /// connu : à peu près la moyenne de la Bible (31 170 versets pour 1 189
  /// chapitres).
  static const int _versetsParDefaut = 26;

  /// Les livres, dans l'ordre canonique.
  final List<LivrePlan> livres;

  /// Nombre de versets de toute la Bible.
  final int totalVersets;

  final Map<String, LivrePlan> _parId;

  LivrePlan? livre(String id) => _parId[id];

  /// Vrai si [lieu] existe : un livre connu et un chapitre dans ses
  /// limites.
  bool contient(Lieu lieu) {
    final l = _parId[lieu.idLivre];
    return l != null &&
        lieu.chapitre >= 1 &&
        lieu.chapitre <= l.nombreChapitres;
  }

  /// La place du début de [lieu] dans l'épaisseur du volume, de 0 (la
  /// première page de la Genèse) à 1 (la dernière de l'Apocalypse) : la
  /// part des versets qui le précèdent.
  ///
  /// C'est l'épaisseur de la tranche à gauche ; celle de droite est le
  /// reste.
  double position(Lieu lieu) {
    final l = _parId[lieu.idLivre];
    if (l == null || totalVersets == 0) return 0;
    final chapitre = lieu.chapitre.clamp(1, l.nombreChapitres);
    var avant = l.versetsAvant;
    for (var i = 0; i < chapitre - 1; i++) {
      avant += l.versetsParChapitre[i];
    }
    return avant / totalVersets;
  }

  /// Le chapitre qui suit [lieu], dans le livre suivant après le dernier
  /// chapitre ; `null` après l'Apocalypse.
  Lieu? suivant(Lieu lieu) {
    final l = _parId[lieu.idLivre];
    if (l == null) return null;
    if (lieu.chapitre < l.nombreChapitres) {
      return Lieu(l.id, lieu.chapitre + 1);
    }
    final i = livres.indexOf(l);
    return i + 1 < livres.length ? Lieu(livres[i + 1].id, 1) : null;
  }

  /// Le chapitre qui précède [lieu], au dernier chapitre du livre
  /// précédent avant le premier ; `null` avant la Genèse.
  Lieu? precedent(Lieu lieu) {
    final l = _parId[lieu.idLivre];
    if (l == null) return null;
    if (lieu.chapitre > 1) return Lieu(l.id, lieu.chapitre - 1);
    final i = livres.indexOf(l);
    if (i <= 0) return null;
    final avant = livres[i - 1];
    return Lieu(avant.id, avant.nombreChapitres);
  }
}

/// Le nombre de pages tournées pour aller de la position [depuis] à la
/// position [vers] (de 0 à 1) : proportionnel à la distance parcourue dans
/// le volume, de 4 pour un livre voisin à 16 pour toute la Bible.
int pagesFeuilletees(double depuis, double vers) =>
    (4 + 12 * (vers - depuis).abs()).round().clamp(4, 16);
