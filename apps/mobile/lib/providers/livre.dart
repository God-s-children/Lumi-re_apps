import 'package:domain/domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../livre/etat_livre.dart';
import 'couche_donnees.dart';

part 'livre.g.dart';

/// L'état d'un livre pour son écran (LUM-096), relu dans le journal. À
/// invalider quand une série a changé le journal.
@riverpod
Future<EtatLivre> etatDuLivre(Ref ref, String idLivre) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  return chargerEtatLivre(donnees, idLivre);
}

/// Une révision à proposer : le livre et son nombre de versets dus.
typedef RevisionProposee = ({Book livre, int versetsDus});

/// Les livres dont la révision peut commencer (5 versets dus au moins,
/// PROG-09), pour l'accueil (LUM-099). À invalider quand une série a
/// changé le journal.
@riverpod
Future<List<RevisionProposee>> revisionsProposees(Ref ref) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  final etat = projectJournal(await donnees.events.all());
  final maintenant = DateTime.now().toUtc();
  return [
    for (final livre in await donnees.corpus.books())
      if (isReviewAvailable(etat.book(livre.id), maintenant))
        (
          livre: livre,
          versetsDus: dueItems(etat.book(livre.id), maintenant).length,
        ),
  ];
}
