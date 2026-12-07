import '../model/journal.dart';

/// Le journal de l'utilisateur, en ajout seul (LUM-070, décision D2).
///
/// Il n'existe **aucune** méthode pour modifier ou supprimer un événement :
/// une erreur se corrige par un nouvel événement (par exemple
/// `BookResetEvent`), jamais en réécrivant le passé.
///
/// Implémentations : `InMemoryEventStore` (tests), puis Drift sur Android et
/// sur le Web (LUM-091, LUM-092).
abstract interface class EventStore {
  /// Ajoute [event]. Renvoie `false`, sans rien changer, si un événement de
  /// même `eventId` existe déjà : ajouter deux fois le même événement est
  /// sans effet.
  Future<bool> append(JournalEvent event);

  /// Ajoute [events] en une fois ; ignore ceux dont l'`eventId` existe déjà
  /// (y compris en double dans [events]). Renvoie le nombre d'événements
  /// réellement ajoutés. Sert aussi à l'import d'une sauvegarde (CLI-05) :
  /// le résultat est l'union des deux journaux.
  Future<int> appendAll(Iterable<JournalEvent> events);

  /// Tous les événements, dans l'ordre de lecture : `occurredAt` croissant,
  /// puis `eventId` pour départager. Cet ordre ne dépend pas de l'ordre
  /// d'arrivée, et il est le même sur tous les appareils.
  Future<List<JournalEvent>> all();

  /// Les événements d'un livre, dans l'ordre de lecture. Les événements sans
  /// livre (encouragement affiché) n'y figurent pas.
  Future<List<JournalEvent>> byBook(String bookId);
}

/// Le livre concerné par un événement, ou `null`.
String? bookIdOf(JournalEvent event) => switch (event) {
  AnswerEvent(:final bookId) => bookId,
  SeriesEvent(:final bookId) => bookId,
  MilestoneEvent(:final bookId) => bookId,
  BookResetEvent(:final bookId) => bookId,
  EncouragementShownEvent() => null,
};

/// L'ordre de lecture du journal : date, puis identifiant.
int compareJournalEvents(JournalEvent a, JournalEvent b) {
  final parDate = a.occurredAt.compareTo(b.occurredAt);
  return parDate != 0 ? parDate : a.eventId.compareTo(b.eventId);
}
