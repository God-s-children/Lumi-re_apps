import 'dart:math';

/// Un envoi refusé parce que le jeton d'accès n'est plus valable.
class SyncNonAutorise implements Exception {}

/// Un lot refusé pour son contenu (400 ou 413) : le renvoyer tel quel ne
/// servirait à rien.
class SyncLotRefuse implements Exception {
  SyncLotRefuse([this.ids = const []]);

  /// Les événements que le serveur a nommés. Vide s'il n'a pas pu : un
  /// `event_id` qui n'est pas un UUID, ou un lot trop gros.
  final List<String> ids;
}

class ReponseEnvoi {
  const ReponseEnvoi({required this.dernierSeq, this.idsEnConflit = const []});

  final int dernierSeq;

  /// Identifiants refusés par un 409 : déjà pris par un autre compte.
  final List<String> idsEnConflit;
}

class PageRecue {
  const PageRecue({
    required this.evenements,
    required this.prochainSeq,
    required this.encore,
    this.base,
  });

  final List<Map<String, Object?>> evenements;
  final int prochainSeq;
  final bool encore;

  /// Identifie la base du serveur. Il change quand elle est restaurée.
  final String? base;
}

/// Le serveur, vu par l'application. Les tests en fournissent un faux.
abstract class ClientSync {
  Future<ReponseEnvoi> envoyer(List<Map<String, Object?>> evenements);
  Future<PageRecue> recevoir(int depuis);

  /// Renouvelle le jeton d'accès. Faux si le serveur a refusé : la session
  /// est finie. Une panne (réseau, serveur) lève une erreur : la session
  /// vaut toujours, on réessaiera.
  Future<bool> rafraichir();
}

/// Journal local vu par la synchronisation (LUM-145).
abstract class JournalSync {
  List<Map<String, Object?>> nonSynchronises();

  /// Marque [ids] comme envoyés, sans avancer [dernierSeqRecu] : le numéro que
  /// renvoie le serveur compte aussi les événements des autres appareils, pas
  /// encore reçus. Seule la réception avance ce curseur.
  void marquerSynchronises(Iterable<String> ids);

  /// Garde [ids] dans le journal local, hors de la file d'envoi.
  /// Ils ne sont pas sur le compte : ce ne sont pas des événements synchronisés.
  void ecarterRefuses(Iterable<String> ids);
  void ajouterRecus(List<Map<String, Object?>> evenements, int prochainSeq);

  /// Oublie ce qui a été envoyé et reçu : la base du serveur a été restaurée
  /// (LUM-165), il lui manque peut-être des réponses. Il ignore celles qu'il
  /// a déjà.
  void toutRenvoyer();
  int get dernierSeqRecu;

  /// La base du serveur au dernier échange, `null` avant le premier.
  String? base;
  int get nombre;
}

class EtatSync {
  EtatSync({this.compteId});

  String? compteId;
  int echecs = 0;
  DateTime? prochainEssai;
  DateTime? dernierSucces;
  String indicateur = 'Non connecté';

  /// Événements que le serveur ne veut pas maintenant (une date trop en
  /// avance, un type qu'il ne connaît pas encore). Ils restent à envoyer,
  /// mais ne sont plus proposés avant la prochaine ouverture : cette liste
  /// n'est pas enregistrée.
  final Set<String> reportes = {};
}

/// Envoie le journal local et reçoit celui du compte (LUM-145).
class ServiceSync {
  ServiceSync({
    required this.client,
    required this.journal,
    required this.etat,
    DateTime Function()? maintenant,
  }) : _maintenant = maintenant ?? DateTime.now;

  final ClientSync client;
  final JournalSync journal;
  final EtatSync etat;
  final DateTime Function() _maintenant;

  static const _lot = 500;

  /// Envois au plus par passage quand il faut découper un lot refusé. Au
  /// delà, on reprend au passage suivant, sans dépasser le débit permis par
  /// le serveur (600 requêtes par heure).
  static const _decoupesMax = 60;

  Future<String> synchroniser({
    required bool reseau,
    bool questionEnCours = false,
  }) async {
    if (etat.compteId == null) {
      etat.indicateur = 'Non connecté';
      return etat.indicateur;
    }
    if (questionEnCours) return etat.indicateur;
    if (!reseau) {
      etat.indicateur = 'En attente de connexion';
      return etat.indicateur;
    }
    final prevu = etat.prochainEssai;
    if (prevu != null && _maintenant().isBefore(prevu)) {
      etat.indicateur = 'En attente de connexion';
      return etat.indicateur;
    }
    try {
      await _cycle();
      _reussi();
    } on SyncNonAutorise {
      try {
        if (!await client.rafraichir()) {
          etat.indicateur = 'Non connecté';
          return etat.indicateur;
        }
        await _cycle();
        _reussi();
      } on Object {
        _echec();
      }
    } on Object {
      _echec();
    }
    return etat.indicateur;
  }

  Future<void> _cycle({bool reprise = false}) async {
    final attente = [
      for (final evenement in journal.nonSynchronises())
        if (!etat.reportes.contains(evenement['event_id'])) evenement,
    ];
    // Un seul événement refusé fait refuser tout son lot (LUM-144) : on
    // retire ceux que le serveur nomme. S'il n'en nomme aucun, on coupe le
    // lot en deux jusqu'à isoler le mauvais. Les autres partent.
    final lots = [
      for (var debut = 0; debut < attente.length; debut += _lot)
        attente.sublist(debut, min(debut + _lot, attente.length)),
    ];
    var decoupes = 0;
    while (lots.isNotEmpty) {
      final lot = lots.removeAt(0);
      final ReponseEnvoi reponse;
      try {
        reponse = await client.envoyer(lot);
      } on SyncLotRefuse catch (refus) {
        final nommes = refus.ids.toSet();
        final reste = [
          for (final evenement in lot)
            if (!nommes.contains(evenement['event_id'])) evenement,
        ];
        if (reste.length < lot.length) {
          etat.reportes.addAll(nommes);
          if (reste.isNotEmpty) lots.insert(0, reste);
        } else if (lot.length == 1) {
          etat.reportes.add(lot.single['event_id']! as String);
        } else {
          final milieu = lot.length ~/ 2;
          lots.insertAll(0, [lot.sublist(0, milieu), lot.sublist(milieu)]);
        }
        if (++decoupes >= _decoupesMax) rethrow;
        continue;
      }
      final refuses = reponse.idsEnConflit.toSet();
      journal.marquerSynchronises([
        for (final evenement in lot)
          if (!refuses.contains(evenement['event_id']))
            evenement['event_id'] as String,
      ]);
      if (refuses.isNotEmpty) journal.ecarterRefuses(refuses);
    }
    while (true) {
      final page = await client.recevoir(journal.dernierSeqRecu);
      final connue = journal.base;
      if (page.base != null && page.base != connue) {
        if (reprise) throw StateError('la base change sans cesse');
        journal.base = page.base;
        if (connue != null) {
          journal.toutRenvoyer();
          return _cycle(reprise: true);
        }
      }
      journal.ajouterRecus(page.evenements, page.prochainSeq);
      if (!page.encore) break;
    }
  }

  void _reussi() {
    etat.echecs = 0;
    etat.prochainEssai = null;
    etat.dernierSucces = _maintenant();
    etat.indicateur = 'Synchronisé';
  }

  void _echec() {
    etat.echecs++;
    final secondes = min(30 * pow(2, etat.echecs - 1).toInt(), 30 * 60);
    etat.prochainEssai = _maintenant().add(Duration(seconds: secondes));
    etat.indicateur = 'En attente de connexion';
  }
}

/// Journal en mémoire pour les tests et pour un premier branchement.
class JournalSyncMemoire implements JournalSync {
  final List<Map<String, Object?>> evenements = [];
  final Set<String> synchronises = {};
  final Set<String> refuses = {};
  @override
  int dernierSeqRecu = 0;
  @override
  String? base;

  void ajouterLocal(Map<String, Object?> evenement) =>
      evenements.add(evenement);

  @override
  int get nombre => evenements.length;

  @override
  List<Map<String, Object?>> nonSynchronises() => [
    for (final evenement in evenements)
      if (!synchronises.contains(evenement['event_id']) &&
          !refuses.contains(evenement['event_id']))
        evenement,
  ];

  @override
  void marquerSynchronises(Iterable<String> ids) => synchronises.addAll(ids);

  @override
  void ecarterRefuses(Iterable<String> ids) => refuses.addAll(ids);

  @override
  void toutRenvoyer() {
    synchronises.clear();
    dernierSeqRecu = 0;
  }

  @override
  void ajouterRecus(List<Map<String, Object?>> recus, int prochainSeq) {
    final connus = {for (final e in evenements) e['event_id'] as String};
    for (final recu in recus) {
      final id = recu['event_id'] as String;
      synchronises.add(id);
      if (connus.add(id)) evenements.add(recu);
    }
    dernierSeqRecu = prochainSeq;
  }
}
