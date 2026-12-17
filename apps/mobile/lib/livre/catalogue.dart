import 'package:domain/domain.dart';

/// Une ligne du catalogue (LUM-095) : le livre, son pourcentage exact et
/// les versets à revoir aujourd'hui.
class LigneCatalogue {
  const LigneCatalogue({
    required this.livre,
    required this.pourcentage,
    required this.couvert,
    required this.versetsDus,
  });

  final Book livre;

  /// Pourcentage affiché, arrondi à l'inférieur (PROG-03).
  final int pourcentage;

  /// Vrai quand tous les versets éligibles ont été vus.
  final bool couvert;

  /// Versets dont la révision est arrivée à échéance (PROG-09).
  final int versetsDus;
}

/// Une catégorie de livres, dans l'ordre d'affichage.
class GroupeCatalogue {
  const GroupeCatalogue({required this.categorie, required this.livres});

  final Category categorie;
  final List<LigneCatalogue> livres;
}

/// Range les livres par catégorie, dans l'ordre canonique.
///
/// Le pourcentage vient des mêmes règles que l'écran livre
/// ([coverageProgress]) : un verset vu qui n'est plus éligible ne compte
/// pas. Les identifiants éligibles sont regroupés dans un seul niveau
/// fictif, le catalogue n'affiche pas les niveaux.
List<GroupeCatalogue> grouperCatalogue({
  required List<Category> categories,
  required List<Book> livres,
  required UserState etat,
  required Map<String, List<String>> eligiblesParLivre,
  required DateTime maintenant,
}) {
  final parCategorie = <String, List<LigneCatalogue>>{};
  for (final livre in livres) {
    final ids = eligiblesParLivre[livre.id] ?? const <String>[];
    final progression = coverageProgress(
      etat.book(livre.id),
      BookFacts(
        bookId: livre.id,
        levelCount: livre.levelCount,
        gridRowByLevel: const {},
        eligibleVerseIdsByLevel: {0: ids},
      ),
    );
    final dus = dueItems(etat.book(livre.id), maintenant.toUtc()).length;
    (parCategorie[livre.categoryId] ??= []).add(
      LigneCatalogue(
        livre: livre,
        pourcentage: progression.displayedPercentage,
        couvert: progression.state == BookProgressState.covered,
        versetsDus: dus,
      ),
    );
  }
  return [
    for (final categorie in categories)
      if (parCategorie[categorie.id] case final lignes?)
        GroupeCatalogue(categorie: categorie, livres: lignes),
  ];
}
