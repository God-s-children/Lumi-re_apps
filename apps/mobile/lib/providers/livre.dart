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
