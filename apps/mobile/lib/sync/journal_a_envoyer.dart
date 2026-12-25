import 'package:domain/domain.dart';

import 'service_sync.dart';

/// Le journal de l'appareil pendant une synchronisation (LUM-145) : ce qui
/// reste à envoyer, et ce qui arrive du compte.
class JournalAEnvoyer implements JournalSync {
  JournalAEnvoyer({
    required Iterable<JournalEvent> locaux,
    required this.synchronises,
    required this.refuses,
    required this.dernierSeqRecu,
    this.base,
  }) : _evenements = [
         for (final e in locaux) Map<String, Object?>.from(e.toJson()),
       ],
       _connus = {for (final e in locaux) e.eventId};

  final List<Map<String, Object?>> _evenements;
  final Set<String> _connus;
  final Set<String> synchronises;
  final Set<String> refuses;

  /// Les événements reçus qui n'étaient pas sur l'appareil, à enregistrer.
  final List<JournalEvent> recus = [];

  int? _seqAvantIllisible;

  @override
  int dernierSeqRecu;
  @override
  String? base;

  /// Le numéro à retenir pour la prochaine fois. Un événement écrit par une
  /// version plus récente de l'application est illisible ici : on s'arrête
  /// avant lui, pour le recevoir de nouveau une fois l'application à jour.
  int get seqAGarder => _seqAvantIllisible ?? dernierSeqRecu;

  @override
  int get nombre => _connus.length;

  @override
  List<Map<String, Object?>> nonSynchronises() => [
    for (final evenement in _evenements)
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
    _seqAvantIllisible = null;
  }

  @override
  void ajouterRecus(List<Map<String, Object?>> nouveaux, int prochainSeq) {
    for (final recu in nouveaux) {
      final JournalEvent evenement;
      try {
        evenement = JournalEvent.fromJson(Map<String, dynamic>.from(recu));
      } on Object {
        _seqAvantIllisible ??= dernierSeqRecu;
        continue;
      }
      synchronises.add(evenement.eventId);
      if (_connus.add(evenement.eventId)) recus.add(evenement);
    }
    dernierSeqRecu = prochainSeq;
  }
}
