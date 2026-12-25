import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../providers/couche_donnees.dart';
import '../providers/livre.dart';
import 'client_api.dart';
import 'http_plateforme.dart';
import 'journal_a_envoyer.dart';
import 'service_sync.dart';
import 'session_compte.dart';

/// L'adresse de l'API ; vide sans serveur. Remplacée dans les tests.
final adresseApiProvider = Provider<String>((ref) => apiBase);

final clientHttpProvider = Provider<http.Client>((ref) {
  final client = clientHttpPlateforme();
  ref.onDispose(client.close);
  return client;
});

/// L'API, avec la session de cet appareil.
final clientApiProvider = Provider<ClientApi>(
  (ref) => ClientApi(
    session: () => ref.read(sessionCompteProvider),
    enregistrer: (suivante) =>
        ref.read(sessionCompteProvider.notifier).remplacer(suivante),
    httpClient: ref.watch(clientHttpProvider),
    base: ref.watch(adresseApiProvider),
  ),
);

final synchroniseurProvider = Provider<Synchroniseur>(Synchroniseur.new);

/// Les écrans déjà ouverts relisent la progression.
void relireProgression(Ref ref) => ref
  ..invalidate(etatDuLivreProvider)
  ..invalidate(revisionsProposeesProvider)
  ..invalidate(catalogueProvider);

/// Un passage de synchronisation, du journal de l'appareil au compte et
/// retour (LUM-145). Un seul à la fois, quel que soit le demandeur : le
/// pilote, ou l'écran Compte (LUM-146).
class Synchroniseur {
  Synchroniseur(this._ref);

  final Ref _ref;
  Future<void>? _enCours;

  /// Gardé d'un passage à l'autre : il retient le délai après un échec.
  var _etat = EtatSync();

  /// Synchronise, ou attend le passage déjà en cours. Ne lève jamais : sans
  /// réseau, on réessaiera au passage suivant.
  Future<void> passer() =>
      _enCours ??= _passer().whenComplete(() => _enCours = null);

  /// Attend la fin du passage en cours, s'il y en a un.
  Future<void> attendre() async => _enCours;

  /// Oublie le délai après un échec : l'utilisateur vient d'agir.
  void repartir() => _etat = EtatSync();

  Future<void> _passer() async {
    final session = _ref.read(sessionCompteProvider);
    if (!session.connecte || _ref.read(adresseApiProvider).isEmpty) return;
    try {
      final donnees = await _ref.read(coucheDonneesProvider.future);
      final locaux = await donnees.events.all();
      final journal = JournalAEnvoyer(
        locaux: locaux,
        synchronises: {...session.synchronises},
        refuses: {...session.refuses},
        dernierSeqRecu: session.dernierSeq,
        base: session.base,
      );
      if (_etat.compteId != session.compteId) {
        _etat = EtatSync(compteId: session.compteId);
      }
      final indicateur = await ServiceSync(
        client: _ref.read(clientApiProvider),
        journal: journal,
        etat: _etat..indicateur = session.indicateur,
      ).synchroniser(reseau: true);
      // Déconnecté pendant la synchronisation : ce qui est arrivé n'appartient
      // plus à cet appareil, dont le journal est peut-être en train d'être
      // effacé.
      if (!_memeCompte(session)) return;
      if (journal.recus.isNotEmpty) {
        await donnees.events.appendAll(journal.recus);
        if (!_ref.mounted) return;
        relireProgression(_ref);
        if (!_memeCompte(session)) return;
      }
      final actuelle = _ref.read(sessionCompteProvider);
      final ajoutees = locaux
          .whereType<AnswerEvent>()
          .where(
            (e) =>
                journal.synchronises.contains(e.eventId) &&
                !session.synchronises.contains(e.eventId),
          )
          .length;
      await _ref
          .read(sessionCompteProvider.notifier)
          .remplacer(
            actuelle.copyWith(
              dernierSeq: journal.seqAGarder,
              base: journal.base,
              synchronises: journal.synchronises,
              refuses: journal.refuses,
              indicateur: indicateur,
              reponsesAjoutees: actuelle.fusionEnCours && ajoutees > 0
                  ? (actuelle.reponsesAjoutees ?? 0) + ajoutees
                  : null,
              fusionEnCours:
                  actuelle.fusionEnCours && indicateur != 'Synchronisé',
            ),
          );
    } on Object {
      // Pas de réseau, ou base pas prête : on réessaiera au prochain passage.
    }
  }

  bool _memeCompte(SessionCompte session) =>
      _ref.mounted &&
      _ref.read(sessionCompteProvider).compteId == session.compteId;
}
