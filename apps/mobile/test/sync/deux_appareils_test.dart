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

  group('le serveur a restauré la sauvegarde de la veille (LUM-165)', () {
    late _Serveur serveur;
    late JournalSyncMemoire telephone;
    late JournalSyncMemoire ordinateur;

    setUp(() async {
      serveur = _Serveur();
      telephone = JournalSyncMemoire()..ajouterLocal(evenement('tel-1'));
      ordinateur = JournalSyncMemoire();
      await synchroniser(serveur, telephone);
      serveur.sauvegarder();
      telephone.ajouterLocal(evenement('tel-2'));
      await synchroniser(serveur, telephone);
    });

    test('ce qui manque revient, une seule fois, puis plus rien ne '
        'part', () async {
      serveur.restaurer();
      // D'autres réponses font remonter les numéros : les comparer ne
      // montrerait rien.
      ordinateur
        ..ajouterLocal(evenement('ordi-1'))
        ..ajouterLocal(evenement('ordi-2'));
      await synchroniser(serveur, ordinateur);
      await synchroniser(serveur, telephone);
      await synchroniser(serveur, ordinateur);

      const tous = {'tel-1', 'tel-2', 'ordi-1', 'ordi-2'};
      expect(serveur.ids, unorderedEquals(tous));
      expect(ids(telephone), tous);
      expect(ids(ordinateur), tous);
      expect(telephone.nombre, 4);

      final envois = serveur.envois;
      await synchroniser(serveur, telephone);
      expect(serveur.envois, envois);
    });

    test('une coupure pendant le renvoi ne perd rien', () async {
      serveur
        ..restaurer()
        ..coupe = true;
      await synchroniser(serveur, telephone);
      expect(serveur.ids, ['tel-1']);
      serveur.coupe = false;
      await synchroniser(serveur, telephone);
      expect(serveur.ids, ['tel-1', 'tel-2']);
    });
  });

  test('un appareil d\'avant LUM-165 retient la base sans tout '
      'renvoyer', () async {
    final serveur = _Serveur()..base = null;
    final telephone = JournalSyncMemoire()..ajouterLocal(evenement('tel-1'));
    await synchroniser(serveur, telephone);
    serveur.base = 'base-1';
    await synchroniser(serveur, telephone);
    expect(serveur.envois, 1);
    expect(telephone.base, 'base-1');
  });
}

class _Serveur implements ClientSync {
  final _evenements = <Map<String, Object?>>[];
  var _sauvegarde = <Map<String, Object?>>[];
  String? base = 'base-0';
  var envois = 0;
  var coupe = false;

  List<Object?> get ids => [for (final e in _evenements) e['event_id']];
  void sauvegarder() => _sauvegarde = [..._evenements];
  void restaurer() {
    _evenements
      ..clear()
      ..addAll(_sauvegarde);
    base = '$base-restauree';
  }

  @override
  Future<ReponseEnvoi> envoyer(List<Map<String, Object?>> evenements) async {
    if (coupe) throw StateError('réseau coupé');
    envois++;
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
    base: base,
  );

  @override
  Future<bool> rafraichir() async => true;
}
