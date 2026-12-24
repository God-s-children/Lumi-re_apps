import 'package:domain/domain.dart';

/// Un livre dans le catalogue (LUM-095, CLI-01).
class LivreCatalogue {
  const LivreCatalogue({
    required this.id,
    required this.nom,
    required this.pourcentage,
    required this.versetsDus,
    this.commence = false,
  });

  /// Code OSIS, par exemple `Mark`.
  final String id;

  /// Nom court de la Segond, par exemple « Marc ».
  final String nom;

  /// Pourcentage de versets éligibles vus, arrondi à l'inférieur (PROG-03),
  /// le même que sur l'écran du livre.
  final int pourcentage;

  /// Versets à revoir aujourd'hui (révision Leitner, PROG-09).
  final int versetsDus;

  /// Au moins une réponse donnée, même si le livre affiche encore 0 %.
  final bool commence;

  /// Tous les versets éligibles du livre ont été vus.
  bool get couvert => pourcentage == 100;
}

/// Une catégorie du catalogue (Pentateuque, Évangiles…) et ses livres, dans
/// l'ordre canonique.
class SectionCatalogue {
  const SectionCatalogue({required this.categorie, required this.livres});

  /// Nom de la catégorie, par exemple « Évangiles ».
  final String categorie;

  final List<LivreCatalogue> livres;
}

/// Le catalogue : les [categories] dans leur ordre, et dans chacune ses
/// livres dans l'ordre canonique, avec leur progression d'après l'[etat]
/// projeté du journal.
///
/// Un livre jamais commencé est à 0 % sans rien lire du corpus : [faits]
/// ne contient que les livres commencés (ceux de `etat.books`).
List<SectionCatalogue> construireCatalogue({
  required List<Category> categories,
  required List<Book> livres,
  required UserState etat,
  required Map<String, BookFacts> faits,
  required DateTime maintenant,
}) {
  final tries = [...categories]..sort((a, b) => a.rank.compareTo(b.rank));
  final parRang = [...livres]..sort((a, b) => a.rank.compareTo(b.rank));
  return [
    for (final c in tries)
      SectionCatalogue(
        categorie: c.name,
        livres: [
          for (final l in parRang)
            if (l.categoryId == c.id) _livre(l, etat, faits, maintenant),
        ],
      ),
  ];
}

LivreCatalogue _livre(
  Book livre,
  UserState etat,
  Map<String, BookFacts> faits,
  DateTime maintenant,
) {
  final etatLivre = etat.books[livre.id];
  final faitsLivre = faits[livre.id];
  if (etatLivre == null || faitsLivre == null) {
    return LivreCatalogue(
      id: livre.id,
      nom: livre.shortName,
      pourcentage: 0,
      versetsDus: 0,
    );
  }
  return LivreCatalogue(
    id: livre.id,
    nom: livre.shortName,
    pourcentage: bookProgress(etatLivre, faitsLivre).displayedPercentage,
    versetsDus: dueItems(etatLivre, maintenant.toUtc()).length,
    commence: true,
  );
}
