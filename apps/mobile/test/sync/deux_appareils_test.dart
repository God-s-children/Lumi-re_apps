import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/sync/service_sync.dart';

/// Deux appareils d'un même compte, contre un serveur en mémoire qui numérote
/// les événements comme le vrai : `dernierSeq` est le plus grand numéro du
/// compte, tous appareils confondus.
void main() {
  Map<String, Object?> evenement(String id) => {'event_id': id};

  Future<void> synchroniser(_Serveur serveur, JournalSyncMemoire journal) =>
      ServiceSync(
        client: serveur,
        journal: journal,
        etat: EtatSync(compteId: 'compte'),
      ).synchroniser(reseau: true);

  Set<Object?> ids(JournalSyncMemoire journal) => {
    for (final e in journal.evenements) e['event_id'],
  };

  test('un envoi ne fait pas sauter ce que l\'autre appareil a joué', () async {
    final serveur = _Serveur();
    final telephone = JournalSyncMemoire()..ajouterLocal(evenement('tel-1'));
    final ordinateur = JournalSyncMemoire()..ajouterLocal(evenement('ordi-1'));

    await synchroniser(serveur, telephone);
    // L'ordinateur envoie sa réponse alors qu'il n'a pas encore reçu celle du
    // téléphone, plus ancienne sur le serveur.
    await synchroniser(serveur, ordinateur);
    await synchroniser(serveur, telephone);

    expect(ids(ordinateur), {'tel-1', 'ordi-1'});
    expect(ids(telephone), {'tel-1', 'ordi-1'});
    expect(telephone.nombre, 2);
    expect(ordinateur.nombre, 2);
  });
}

class _Serveur implements ClientSync {
  final _evenements = <Map<String, Object?>>[];

  @override
  Future<ReponseEnvoi> envoyer(List<Map<String, Object?>> evenements) async {
    for (final e in evenements) {
      if (!_evenements.any((x) => x['event_id'] == e['event_id'])) {
        _evenements.add(e);
      }
    }
    return ReponseEnvoi(dernierSeq: _evenements.length);
  }

  @override
  Future<PageRecue> recevoir(int depuis) async => PageRecue(
    evenements: _evenements.skip(depuis).toList(),
    prochainSeq: _evenements.length,
    encore: false,
  );

  @override
  Future<bool> rafraichir() async => true;
}
