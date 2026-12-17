import 'package:domain/domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../livre/catalogue.dart';
import '../livre/etat_livre.dart';
import 'outils_test.dart';
import 'couche_donnees.dart';

part 'livre.g.dart';

/// L'état d'un livre pour son écran (LUM-096), d'après l'état en mémoire
/// du journal. À invalider quand une série a changé le journal.
@riverpod
Future<EtatLivre> etatDuLivre(Ref ref, String idLivre) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  return chargerEtatLivre(
    donnees,
    idLivre,
    maintenant: ref.watch(horlogeProvider)(),
  );
}

/// Une révision à proposer : le livre et son nombre de versets dus.
typedef RevisionProposee = ({Book livre, int versetsDus});

/// Le catalogue des livres (LUM-095) : catégories, pourcentages et
/// révisions dues, d'après l'état en mémoire du journal. À invalider
/// quand une série a changé le journal.
@riverpod
Future<List<GroupeCatalogue>> catalogue(Ref ref) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  return grouperCatalogue(
    categories: await donnees.corpus.categories(),
    livres: await donnees.corpus.books(),
    etat: await donnees.events.etat(),
    eligiblesParLivre: await donnees.corpus.eligibleVerseIdsByBook(),
    maintenant: ref.watch(horlogeProvider)(),
  );
}

/// Les livres dont la révision peut commencer (5 versets dus au moins,
/// PROG-09), pour l'accueil (LUM-099). À invalider quand une série a
/// changé le journal.
@riverpod
Future<List<RevisionProposee>> revisionsProposees(Ref ref) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  final etat = await donnees.events.etat();
  final maintenant = ref.watch(horlogeProvider)();
  return [
    // Seuls les livres déjà commencés peuvent avoir des versets à revoir.
    for (final livre in await donnees.corpus.books())
      if (etat.books[livre.id] case final e?)
        if (isReviewAvailable(e, maintenant))
          (livre: livre, versetsDus: dueItems(e, maintenant).length),
  ];
}
