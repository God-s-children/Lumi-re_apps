/// Journal « live » : un [UserState] tenu en mémoire (PERF-01).
///
/// [EventStore.all] / [projectJournal] ne sont appelés qu'à l'ouverture (ou
/// après un import massif). Chaque réponse passe par [append] + [applyEvent],
/// sans relire tout le journal SQLite.
library;

import '../journal/event_store.dart';
import '../model/journal.dart';
import 'projection.dart';
import 'user_state.dart';

/// Session de progression branchée sur un [EventStore].
class LiveJournal {
  LiveJournal._(this._store, this._state);

  final EventStore _store;
  UserState _state;

  /// L'état projeté courant (jamais lu depuis le magasin tant qu'on [append]).
  UserState get state => _state;

  /// Charge le journal une seule fois, puis garde la projection à jour.
  static Future<LiveJournal> open(EventStore store) async =>
      LiveJournal._(store, projectJournal(await store.all()));

  /// Ajoute [event] au magasin et met à jour [state] via [applyEvent].
  ///
  /// Si l'`eventId` existait déjà, le magasin ignore l'ajout et [state] ne
  /// change pas (idempotence LUM-070).
  Future<bool> append(JournalEvent event) async {
    final added = await _store.append(event);
    if (added) _state = applyEvent(_state, event);
    return added;
  }

  /// Union avec un autre journal (import / sync). Relit le magasin **une**
  /// fois si au moins un événement a été ajouté, pour rester identique à
  /// [projectJournal] même avec des arrivées hors ordre.
  Future<int> appendAll(Iterable<JournalEvent> events) async {
    final added = await _store.appendAll(events);
    if (added > 0) {
      _state = projectJournal(await _store.all());
    }
    return added;
  }

  /// Recharge [state] depuis le magasin (après sync externe rare).
  Future<void> reload() async {
    _state = projectJournal(await _store.all());
  }
}
