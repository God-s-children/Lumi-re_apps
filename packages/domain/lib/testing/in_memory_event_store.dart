import '../journal/event_store.dart';
import '../model/journal.dart';

/// Un journal en mémoire, pour les tests (LUM-070).
class InMemoryEventStore implements EventStore {
  InMemoryEventStore([Iterable<JournalEvent> events = const []]) {
    for (final e in events) {
      _events.putIfAbsent(e.eventId, () => e);
    }
  }

  final Map<String, JournalEvent> _events = {};

  @override
  Future<bool> append(JournalEvent event) async {
    if (_events.containsKey(event.eventId)) return false;
    _events[event.eventId] = event;
    return true;
  }

  @override
  Future<int> appendAll(Iterable<JournalEvent> events) async {
    var added = 0;
    for (final e in events) {
      if (await append(e)) added++;
    }
    return added;
  }

  @override
  Future<List<JournalEvent>> all() async =>
      List.unmodifiable(_events.values.toList()..sort(compareJournalEvents));

  @override
  Future<List<JournalEvent>> byBook(String bookId) async => List.unmodifiable(
    _events.values.where((e) => bookIdOf(e) == bookId).toList()
      ..sort(compareJournalEvents),
  );
}
