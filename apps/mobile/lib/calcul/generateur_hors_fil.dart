import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';

import 'executeur.dart';
import 'instantane_livre.dart';

/// Fabrique le générateur qui travaillera sur [corpus]. [pause], si elle
/// est donnée, doit être appelée entre deux questions.
///
/// Ce doit être une fonction de premier niveau ou statique : sur Android,
/// elle est envoyée à un autre isolat.
typedef FabriqueGenerateur = SeriesGenerator Function(
  CorpusRepository corpus,
  Future<void> Function()? pause,
);

/// Un générateur de séries qui ne gèle pas l'écran (LUM-093, CLI-04).
///
/// 1. Le livre demandé est lu une fois dans le corpus et gardé en mémoire
///    ([chargerInstantane]) ; les requêtes passent par l'isolat (Android) ou
///    le worker (Web) de Drift.
/// 2. La série est construite sur cet instantané par l'[Executeur] : dans un
///    autre isolat sur Android ; sur le Web, dans le fil d'interface, en
///    rendant la main entre deux questions.
///
/// La série est la même que celle du générateur appelé directement sur le
/// corpus (GEN-01).
class GenerateurHorsFil implements SeriesGenerator {
  GenerateurHorsFil({
    required this._corpus,
    required this._fabrique,
    required this._executeur,
    required this.version,
    this._ligneDeGrille,
  });

  final Future<CorpusRepository> Function() _corpus;
  final FabriqueGenerateur _fabrique;
  final Executeur _executeur;

  /// La ligne de grille imposée par les outils de test, ou `null`.
  final int? Function()? _ligneDeGrille;

  /// Un instantané par livre (et par ligne de grille imposée) : le corpus
  /// ne change pas tant que l'application est ouverte.
  final Map<String, Future<InMemoryCorpus>> _instantanes = {};

  @override
  final String version;

  @override
  Future<Series?> buildSeries(SeriesRequest request) async {
    final instantane = await _instantane(request.bookId);
    return _executeur.executer(_construire, (
      fabrique: _fabrique,
      corpus: instantane,
      demande: request,
      parEtapes: _executeur.partageLeFil,
    ));
  }

  Future<InMemoryCorpus> _instantane(String bookId) {
    final ligne = _ligneDeGrille?.call();
    final cle = ligne == null ? bookId : '$bookId#$ligne';
    return _instantanes[cle] ??= () async {
      try {
        return await chargerInstantane(
          await _corpus(),
          bookId,
          ligneDeGrille: ligne,
        );
      } on Object {
        // Un échec de lecture n'est pas gardé : le prochain appel relit.
        _instantanes.remove(cle)?.ignore();
        rethrow;
      }
    }();
  }
}

typedef _Construction = ({
  FabriqueGenerateur fabrique,
  InMemoryCorpus corpus,
  SeriesRequest demande,
  bool parEtapes,
});

Future<Series?> _construire(_Construction c) => c
    .fabrique(c.corpus, c.parEtapes ? rendreLaMain : null)
    .buildSeries(c.demande);
