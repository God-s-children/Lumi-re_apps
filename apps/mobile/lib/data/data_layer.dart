import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';

import 'journal_vivant.dart';

/// Progression du premier téléchargement du corpus sur le Web, de 0 à 1 ;
/// `null` quand il n'y a rien à télécharger (LUM-092). L'écran de
/// chargement l'affiche.
final ValueNotifier<double?> corpusDownloadProgress = ValueNotifier(null);

/// La couche de données de l'application (LUM-091, LUM-092) : le corpus en
/// lecture seule, le journal et les séries de l'utilisateur.
///
/// Elle s'ouvre avec `openDataLayer()` (open_data_layer.dart), qui choisit
/// l'implémentation de la plateforme : SQLite natif sur Android, SQLite en
/// WebAssembly sur le Web.
class DataLayer {
  DataLayer({
    required this.corpus,
    required EventStore events,
    required this.series,
    required this.storage,
    required Future<void> Function() close,
    this._eraseProgress,
    this.persistentStorage,
    this.showStorageWarning = false,
    void Function()? markStorageWarningSeen,
  }) : events = JournalVivant(events),
       _closeDatabases = close,
       _onStorageWarningSeen = markStorageWarningSeen;

  final CorpusRepository corpus;

  /// Le journal, avec l'état de l'utilisateur tenu à jour en mémoire
  /// (PERF-01) : tout ajout d'événement passe par lui.
  final JournalVivant events;

  /// Les séries **en cours** seulement : une série finie ou abandonnée en
  /// est retirée, le journal suffit ensuite (PERF-02).
  final SeriesStore series;

  /// Le stockage utilisé, pour le diagnostic : « SQLite natif », ou sur le
  /// Web celui que Drift a choisi (OPFS, IndexedDB…).
  final String storage;

  /// Sur le Web : vrai si le navigateur a accordé un stockage persistant,
  /// faux s'il l'a refusé, `null` s'il ne sait pas le dire.
  final bool? persistentStorage;

  /// Vrai s'il faut afficher, une seule fois, le bandeau qui conseille
  /// d'exporter une sauvegarde (stockage persistant refusé, LUM-092).
  final bool showStorageWarning;

  final Future<void> Function() _closeDatabases;
  final Future<void> Function()? _eraseProgress;
  final void Function()? _onStorageWarningSeen;

  /// Note que le bandeau a été vu : il ne s'affichera plus.
  void markStorageWarningSeen() => _onStorageWarningSeen?.call();

  /// Efface **tout** le journal et toutes les séries de cet appareil
  /// (LUM-146). Le journal reste en ajout seul (D2) : aucun événement n'est
  /// jamais modifié ni retiré seul. Seul l'écran Compte appelle ceci, quand la
  /// personne demande d'oublier la progression.
  Future<void> effacerProgression() async {
    final effacer = _eraseProgress;
    if (effacer == null) throw UnsupportedError('effacement non fourni');
    await effacer();
    events.repartir();
  }

  /// Ferme les bases.
  Future<void> close() => _closeDatabases();
}
