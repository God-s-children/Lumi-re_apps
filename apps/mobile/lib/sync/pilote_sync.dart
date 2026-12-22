import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/couche_donnees.dart';
import '../providers/livre.dart';
import '../providers/routeur.dart';
import 'client_api.dart';
import 'service_sync.dart';
import 'session_compte.dart';

/// Vrai pendant qu'une question est à l'écran : la synchronisation attend
/// (LUM-145).
class QuestionEnCours extends Notifier<bool> {
  @override
  bool build() => false;

  void definir(bool valeur) => state = valeur;
}

final questionEnCoursProvider = NotifierProvider<QuestionEnCours, bool>(
  QuestionEnCours.new,
);

/// Incrémenté pour demander une synchronisation (fin de série).
class DemandeSync extends Notifier<int> {
  @override
  int build() => 0;

  void maintenant() => state++;
}

final demandeSyncProvider = NotifierProvider<DemandeSync, int>(DemandeSync.new);

/// Déclenche la synchronisation au démarrage, au retour au premier plan,
/// à la fin d'une série et toutes les cinq minutes.
class PiloteSync extends ConsumerStatefulWidget {
  const PiloteSync({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PiloteSync> createState() => _PiloteSyncState();
}

class _PiloteSyncState extends ConsumerState<PiloteSync>
    with WidgetsBindingObserver {
  Timer? _periode;
  var _enCours = false;

  /// Gardé d'un passage à l'autre : il retient le délai après un échec.
  var _etat = EtatSync();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Sous les tests, un minuteur périodique laisse le test en échec.
    final binding = WidgetsBinding.instance.runtimeType.toString();
    if (!binding.contains('Test')) {
      _periode = Timer.periodic(
        const Duration(minutes: 5),
        (_) => maintenant(),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => maintenant());
  }

  @override
  void dispose() {
    _periode?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState etat) {
    if (etat == AppLifecycleState.resumed) maintenant();
  }

  Future<void> maintenant() async {
    // Sans adresse d'API (tests, versions sans serveur), rien à faire.
    if (_enCours || !mounted || apiBase.isEmpty) return;
    final session = ref.read(sessionCompteProvider);
    if (!session.connecte) return;
    if (_surUneQuestion() && ref.read(questionEnCoursProvider)) return;
    if (!_surUneQuestion() && ref.read(questionEnCoursProvider)) {
      ref.read(questionEnCoursProvider.notifier).definir(false);
    }
    _enCours = true;
    try {
      final donnees = await ref.read(coucheDonneesProvider.future);
      final locaux = await donnees.events.all();
      final journal = _PontJournal(
        [for (final e in locaux) Map<String, Object?>.from(e.toJson())],
        {...session.synchronises},
        {...session.refuses},
        session.dernierSeq,
      );
      if (_etat.compteId != session.compteId) {
        _etat = EtatSync(compteId: session.compteId);
      }
      final etat = _etat..indicateur = session.indicateur;
      final client = ClientApi(
        session: () => ref.read(sessionCompteProvider),
        enregistrer: (suivante) =>
            ref.read(sessionCompteProvider.notifier).remplacer(suivante),
      );
      final service = ServiceSync(client: client, journal: journal, etat: etat);
      final indicateur = await service.synchroniser(
        reseau: true,
        questionEnCours: false,
      );
      if (journal.recus.isNotEmpty) {
        await donnees.events.appendAll([
          for (final recu in journal.recus)
            JournalEvent.fromJson(Map<String, dynamic>.from(recu)),
        ]);
        if (!mounted) return;
        // Les écrans déjà ouverts relisent la progression reçue.
        ref
          ..invalidate(etatDuLivreProvider)
          ..invalidate(revisionsProposeesProvider)
          ..invalidate(catalogueProvider);
      }
      // Déconnecté, ou compte changé, pendant la synchronisation : son
      // résultat n'appartient plus à la session.
      if (!mounted) return;
      if (ref.read(sessionCompteProvider).compteId != session.compteId) return;
      await ref
          .read(sessionCompteProvider.notifier)
          .remplacer(
            ref
                .read(sessionCompteProvider)
                .copyWith(
                  dernierSeq: journal.dernierSeqRecu,
                  synchronises: journal.synchronises,
                  refuses: journal.refuses,
                  indicateur: indicateur,
                ),
          );
    } on Object {
      // Pas de réseau, ou base pas prête : on réessaiera au prochain passage.
    } finally {
      _enCours = false;
    }
  }

  bool _surUneQuestion() {
    try {
      final chemin = ref.read(routeurProvider).state.uri.path;
      return chemin.contains('/niveau/') || chemin.endsWith('/revision');
    } on Object {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(demandeSyncProvider, (avant, apres) {
      if (avant != apres) maintenant();
    });
    return widget.child;
  }
}

class _PontJournal implements JournalSync {
  _PontJournal(
    this.evenements,
    this.synchronises,
    this.refuses,
    this.dernierSeqRecu,
  );

  final List<Map<String, Object?>> evenements;
  final Set<String> synchronises;
  final Set<String> refuses;
  final List<Map<String, Object?>> recus = [];

  @override
  int dernierSeqRecu;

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
  void ajouterRecus(List<Map<String, Object?>> nouveaux, int prochainSeq) {
    final connus = {for (final e in evenements) e['event_id'] as String};
    for (final recu in nouveaux) {
      final id = recu['event_id'] as String;
      synchronises.add(id);
      if (connus.add(id)) {
        evenements.add(recu);
        recus.add(recu);
      }
    }
    dernierSeqRecu = prochainSeq;
  }
}
