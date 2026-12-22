import 'package:domain/domain.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../bible/plan_bible.dart';
import 'apparence.dart';
import 'couche_donnees.dart';

part 'bible.g.dart';

/// Le plan de la Bible (livres, chapitres, versets par chapitre), lu une
/// fois dans le corpus et gardé : la table des livres, la tranche dorée et
/// la navigation s'en servent à chaque page.
@Riverpod(keepAlive: true)
Future<PlanBible> planBible(Ref ref) async {
  final corpus = (await ref.watch(coucheDonneesProvider.future)).corpus;
  final livres = await corpus.books();
  return PlanBible.depuis(livres, {
    for (final l in livres) l.id: await corpus.chapters(l.id),
  });
}

/// Les versets d'un chapitre, tels quels dans le corpus (Segond 1910).
///
/// L'écran de lecture surveille aussi le chapitre précédent et le suivant :
/// ils sont prêts quand la page se tourne.
@riverpod
Future<List<Verse>> chapitreBible(Ref ref, String idLivre, int chapitre) async {
  final corpus = (await ref.watch(coucheDonneesProvider.future)).corpus;
  return corpus.chapterVerses(idLivre, chapitre);
}

/// Le dernier chapitre lu, gardé d'une ouverture à l'autre : la table des
/// livres propose de le reprendre.
@Riverpod(keepAlive: true)
class DerniereLecture extends _$DerniereLecture {
  static const cle = 'bible.derniereLecture';

  @override
  Lieu? build() {
    final valeur = ref.watch(preferencesProvider)?.getString(cle);
    final morceaux = valeur?.split('/');
    if (morceaux == null || morceaux.length != 2) return null;
    final chapitre = int.tryParse(morceaux[1]);
    if (chapitre == null || chapitre < 1) return null;
    return Lieu(morceaux[0], chapitre);
  }

  Future<void> noter(Lieu lieu) async {
    if (state == lieu) return;
    state = lieu;
    await ref
        .read(preferencesProvider)
        ?.setString(cle, '${lieu.idLivre}/${lieu.chapitre}');
  }

  /// La progression de l'appareil est effacée (LUM-146).
  Future<void> oublier() async {
    state = null;
    await ref.read(preferencesProvider)?.remove(cle);
  }
}
