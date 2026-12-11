import 'package:domain/domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../livre/etat_livre.dart';
import 'calcul.dart';
import 'outils_test.dart';
import 'couche_donnees.dart';

part 'livre.g.dart';

/// L'état d'un livre pour son écran (LUM-096), relu dans le journal. À
/// invalider quand une série a changé le journal.
@riverpod
Future<EtatLivre> etatDuLivre(Ref ref, String idLivre) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  return chargerEtatLivre(
    donnees,
    idLivre,
    maintenant: ref.watch(horlogeProvider)(),
    executeur: ref.watch(executeurProvider),
  );
}

/// Une révision à proposer : le livre et son nombre de versets dus.
typedef RevisionProposee = ({Book livre, int versetsDus});

/// Les livres dont la révision peut commencer (5 versets dus au moins,
/// PROG-09), pour l'accueil (LUM-099). À invalider quand une série a
/// changé le journal.
@riverpod
Future<List<RevisionProposee>> revisionsProposees(Ref ref) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  final livres = await donnees.corpus.books();
  final dus = await ref.watch(executeurProvider).executer(_versetsDus, (
    journal: await donnees.events.all(),
    livres: [for (final l in livres) l.id],
    maintenant: ref.watch(horlogeProvider)(),
  ));
  return [
    for (final livre in livres)
      if (dus[livre.id] case final n?) (livre: livre, versetsDus: n),
  ];
}

/// Pour chaque livre dont la révision peut commencer, son nombre de versets
/// dus. Projection complète du journal : faite hors du fil d'interface.
Map<String, int> _versetsDus(
  ({List<JournalEvent> journal, List<String> livres, DateTime maintenant}) a,
) {
  final etat = projectJournal(a.journal);
  return {
    for (final id in a.livres)
      if (isReviewAvailable(etat.book(id), a.maintenant))
        id: dueItems(etat.book(id), a.maintenant).length,
  };
}
