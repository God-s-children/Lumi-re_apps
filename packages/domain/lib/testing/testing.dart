/// Doublures de test du contrat de domaine (LUM-040) : un corpus en mémoire
/// et un faux générateur. À importer seulement dans les tests et pendant le
/// développement, jamais dans l'application publiée.
library;

export 'fake_series_generator.dart';
export 'in_memory_corpus.dart';
export 'in_memory_event_store.dart';
export 'in_memory_series_store.dart';
export 'mark_sample_verses.dart';
