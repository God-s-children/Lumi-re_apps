import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/sync/service_sync.dart';

void main() {
  late JournalSyncMemoire journal;
  late _FauxClient client;
  late ServiceSync service;
  var maintenant = DateTime.utc(2026, 12, 13, 12);

  setUp(() {
    journal = JournalSyncMemoire();
    client = _FauxClient();
    maintenant = DateTime.utc(2026, 12, 13, 12);
    service = ServiceSync(
      client: client,
      journal: journal,
      etat: EtatSync(compteId: 'compte'),
      maintenant: () => maintenant,
    );
  });

  Map<String, Object?> evenement(int n) => {
    'event_id':
        '00000000-0000-4000-8000-${n.toRadixString(16).padLeft(12, '0')}',
    'type': 'answer',
  };

  test(
    'les envois partent par lots de 500 et la réception est paginée',
    () async {
      for (var i = 0; i < 600; i++) {
        journal.ajouterLocal(evenement(i));
      }
      client.pages = [
        PageRecue(evenements: [evenement(900)], prochainSeq: 1, encore: true),
        PageRecue(evenements: [evenement(901)], prochainSeq: 2, encore: false),
      ];
      final indicateur = await service.synchroniser(reseau: true);
      expect(indicateur, 'Synchronisé');
      expect(client.lots.map((l) => l.length), [500, 100]);
      expect(journal.nonSynchronises(), isEmpty);
      expect(journal.nombre, 602);
      expect(journal.dernierSeqRecu, 2);
    },
  );

  test('recevoir deux fois le même événement ne le duplique pas', () async {
    client.pages = [
      PageRecue(evenements: [evenement(1)], prochainSeq: 1, encore: false),
    ];
    await service.synchroniser(reseau: true);
    client.pages = [
      PageRecue(evenements: [evenement(1)], prochainSeq: 1, encore: false),
    ];
    await service.synchroniser(reseau: true);
    expect(journal.nombre, 1);
  });

  test(
    'une coupure pendant l\'envoi ne marque rien, le suivant reprend',
    () async {
      journal.ajouterLocal(evenement(1));
      client.couperEnvoi = true;
      expect(
        await service.synchroniser(reseau: true),
        'En attente de connexion',
      );
      expect(journal.nonSynchronises(), hasLength(1));
      client.couperEnvoi = false;
      maintenant = maintenant.add(const Duration(minutes: 1));
      expect(await service.synchroniser(reseau: true), 'Synchronisé');
      expect(journal.nonSynchronises(), isEmpty);
    },
  );

  test('le délai double après un échec, jusqu\'à 30 minutes', () async {
    journal.ajouterLocal(evenement(1));
    client.couperEnvoi = true;
    await service.synchroniser(reseau: true);
    expect(
      service.etat.prochainEssai,
      maintenant.add(const Duration(seconds: 30)),
    );
    maintenant = maintenant.add(const Duration(seconds: 30));
    await service.synchroniser(reseau: true);
    expect(
      service.etat.prochainEssai,
      maintenant.add(const Duration(seconds: 60)),
    );
  });

  test('une erreur 401 rafraîchit le jeton puis réessaie une fois', () async {
    journal.ajouterLocal(evenement(1));
    client.refuserUneFois = true;
    expect(await service.synchroniser(reseau: true), 'Synchronisé');
    expect(client.rafraichissements, 1);
    expect(journal.nonSynchronises(), isEmpty);
  });

  test(
    'si le rafraîchissement échoue, le journal local est conservé',
    () async {
      journal.ajouterLocal(evenement(1));
      client.refuserUneFois = true;
      client.rafraichirReussit = false;
      expect(await service.synchroniser(reseau: true), 'Non connecté');
      expect(journal.nombre, 1);
      expect(journal.nonSynchronises(), hasLength(1));
    },
  );

  test('un 409 marque le reste du lot, écarte les refusés et continue la réception', () async {
    journal.ajouterLocal(evenement(1));
    journal.ajouterLocal(evenement(2));
    client.idsEnConflit = {evenement(1)['event_id'] as String};
    client.pages = [
      PageRecue(evenements: [evenement(9)], prochainSeq: 1, encore: false),
    ];
    expect(await service.synchroniser(reseau: true), 'Synchronisé');
    expect(journal.synchronises, {
      evenement(2)['event_id'],
      evenement(9)['event_id'],
    });
    expect(journal.refuses, {evenement(1)['event_id']});
    expect(journal.synchronises.contains(evenement(1)['event_id']), isFalse);
    expect(journal.nonSynchronises(), isEmpty);
    expect(journal.nombre, 3);
    expect(journal.dernierSeqRecu, 1);
    client.idsEnConflit = {};
    client.pages = [
      const PageRecue(evenements: [], prochainSeq: 1, encore: false),
    ];
    await service.synchroniser(reseau: true);
    expect(client.lots, hasLength(1));
  });

  test('serveur en panne pendant le rafraîchissement : on attend, on n\'est '
      'pas déconnecté', () async {
    journal.ajouterLocal(evenement(1));
    client
      ..refuserUneFois = true
      ..rafraichirEnPanne = true;
    expect(await service.synchroniser(reseau: true), 'En attente de connexion');
    expect(service.etat.prochainEssai, isNotNull);
    expect(journal.nonSynchronises(), hasLength(1));
  });

  test('un seul événement refusé (400) ne bloque pas les autres', () async {
    for (var i = 0; i < 600; i++) {
      journal.ajouterLocal(evenement(i));
    }
    final mauvais = evenement(123)['event_id']! as String;
    client.inacceptables = {mauvais};
    expect(await service.synchroniser(reseau: true), 'Synchronisé');
    expect(journal.synchronises, hasLength(599));
    // Il reste à envoyer, mais n'est plus proposé avant la réouverture.
    expect(journal.nonSynchronises().single['event_id'], mauvais);
    final envois = client.essais;
    expect(envois, lessThan(25));
    await service.synchroniser(reseau: true);
    expect(client.essais, envois);

    final rouverte = ServiceSync(
      client: client..inacceptables = {},
      journal: journal,
      etat: EtatSync(compteId: 'compte'),
      maintenant: () => maintenant,
    );
    await rouverte.synchroniser(reseau: true);
    expect(journal.nonSynchronises(), isEmpty);
  });

  test(
    'les événements nommés par le serveur sont retirés d\'un coup',
    () async {
      for (var i = 0; i < 400; i++) {
        journal.ajouterLocal(evenement(i));
      }
      client
        ..inacceptables = {
          for (final i in [3, 200, 399]) evenement(i)['event_id']! as String,
        }
        ..nommer = true;
      expect(await service.synchroniser(reseau: true), 'Synchronisé');
      expect(client.essais, 2);
      expect(journal.synchronises, hasLength(397));
      expect(journal.nonSynchronises(), hasLength(3));
    },
  );

  test('un serveur qui refuse tout ne reçoit pas des centaines d\'envois, et '
      'le passage suivant reprend où on en était', () async {
    for (var i = 0; i < 500; i++) {
      journal.ajouterLocal(evenement(i));
    }
    client.inacceptables = {
      for (var i = 0; i < 500; i++) evenement(i)['event_id']! as String,
    };
    expect(await service.synchroniser(reseau: true), 'En attente de connexion');
    expect(client.essais, lessThanOrEqualTo(60));
    expect(service.etat.reportes, isNotEmpty);
  });

  test('rien ne part pendant une question', () async {
    journal.ajouterLocal(evenement(1));
    await service.synchroniser(reseau: true, questionEnCours: true);
    expect(client.lots, isEmpty);
  });

  test('sans compte, l\'indicateur reste « Non connecté »', () async {
    service.etat.compteId = null;
    expect(await service.synchroniser(reseau: true), 'Non connecté');
    expect(client.lots, isEmpty);
  });
}

class _FauxClient implements ClientSync {
  final lots = <List<Map<String, Object?>>>[];
  var pages = <PageRecue>[
    const PageRecue(evenements: [], prochainSeq: 0, encore: false),
  ];
  var couperEnvoi = false;
  var idsEnConflit = <String>{};
  var refuserUneFois = false;
  var inacceptables = <String>{};
  var nommer = false;
  var essais = 0;
  var rafraichirEnPanne = false;
  var rafraichirReussit = true;
  var rafraichissements = 0;
  var _seq = 0;

  @override
  Future<ReponseEnvoi> envoyer(List<Map<String, Object?>> evenements) async {
    if (refuserUneFois) {
      refuserUneFois = false;
      throw SyncNonAutorise();
    }
    if (couperEnvoi) throw StateError('réseau coupé');
    essais++;
    final mauvais = [
      for (final e in evenements)
        if (inacceptables.contains(e['event_id'])) e['event_id']! as String,
    ];
    if (mauvais.isNotEmpty) throw SyncLotRefuse(nommer ? mauvais : const []);
    lots.add(evenements);
    _seq += evenements.length;
    return ReponseEnvoi(
      dernierSeq: _seq,
      idsEnConflit: [
        for (final evenement in evenements)
          if (idsEnConflit.contains(evenement['event_id']))
            evenement['event_id'] as String,
      ],
    );
  }

  @override
  Future<PageRecue> recevoir(int depuis) async {
    if (pages.isEmpty) {
      return PageRecue(
        evenements: const [],
        prochainSeq: depuis,
        encore: false,
      );
    }
    return pages.removeAt(0);
  }

  @override
  Future<bool> rafraichir() async {
    rafraichissements++;
    if (rafraichirEnPanne) throw StateError('serveur en panne');
    return rafraichirReussit;
  }
}
