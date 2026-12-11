import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../calcul/generateur_hors_fil.dart';
import 'calcul.dart';
import 'couche_donnees.dart';

part 'jeu.g.dart';

/// Le générateur de séries, hors du fil d'interface (LUM-093) : le livre
/// est lu une fois, puis la série est construite par l'[executeurProvider].
///
/// **Provisoire** : la fabrique donne le faux générateur de LUM-040 (sept
/// questions fixes sur Marc), comme le prévoit LUM-097 ; le vrai générateur
/// (Elie224, LUM-041 à 053) le remplace dans LUM-094, en changeant
/// [fabriqueGenerateur] et la version.
@Riverpod(keepAlive: true)
SeriesGenerator generateur(Ref ref) => GenerateurHorsFil(
  corpus: () async => (await ref.read(coucheDonneesProvider.future)).corpus,
  fabrique: fabriqueGenerateur,
  executeur: ref.watch(executeurProvider),
  version: const FakeSeriesGenerator().version,
);

/// Le générateur qui travaille sur l'instantané d'un livre. Fonction de
/// premier niveau : elle est envoyée à un autre isolat sur Android.
SeriesGenerator fabriqueGenerateur(
  CorpusRepository corpus,
  Future<void> Function()? pause,
) => const FakeSeriesGenerator();

/// Le validateur des réponses (LUM-060 à 063), avec le lexique des noms
/// propres du corpus.
@Riverpod(keepAlive: true)
Future<AnswerValidator> validateur(Ref ref) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  return LexicalAnswerValidator(
    ProperNameLexicon(await donnees.corpus.properNames()),
  );
}

/// Les encouragements (LUM-083) : la banque publiée dans le corpus, qui ne
/// contient que des messages relus. Tant qu'elle est vide, aucun message
/// n'est affiché.
@Riverpod(keepAlive: true)
Future<BankEncouragementEngine> encouragements(Ref ref) async {
  final donnees = await ref.watch(coucheDonneesProvider.future);
  return BankEncouragementEngine.published(
    await donnees.corpus.encouragements(),
  );
}
