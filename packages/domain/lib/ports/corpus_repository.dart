import '../encouragements/bank.dart';
import '../model/corpus.dart';
import '../model/tier_b.dart';

/// Lecture du corpus (`corpus.sqlite`, LUM-016), en lecture seule.
///
/// Implémentations : `InMemoryCorpus` (tests, LUM-040 / LUM-041),
/// `SqlCorpusRepository` (tests via `package:sqlite3`, LUM-008 / LUM-041),
/// puis Drift sur Android et sur le Web (LUM-091, LUM-092). Toute
/// modification est relue par les deux développeurs (CODEOWNERS).
///
/// Les listes sont renvoyées dans l'ordre canonique (livres, chapitres,
/// versets). Un identifiant inconnu donne `null` ou une liste vide, jamais
/// une exception.
///
/// Les deux implémentations de test passent la même batterie
/// `test/corpus/corpus_contract_test.dart` (LUM-041).
abstract interface class CorpusRepository {
  /// Version du corpus et de l'allocation des niveaux.
  Future<CorpusManifest> manifest();

  Future<List<Category>> categories();

  Future<List<Book>> books();

  Future<Book?> book(String bookId);

  Future<List<Chapter>> chapters(String bookId);

  Future<Verse?> verse(String verseId);

  /// Les versets demandés, dans l'ordre canonique ; les identifiants
  /// inconnus sont ignorés.
  Future<List<Verse>> verses(List<String> verseIds);

  /// Les versets d'un chapitre.
  Future<List<Verse>> chapterVerses(String bookId, int chapter);

  Future<VerseAnnotation?> annotation(String verseId);

  /// Les annotations des versets éligibles d'un niveau : son budget (D5).
  Future<List<VerseAnnotation>> levelAnnotations(String bookId, int level);

  /// Identifiants des versets éligibles, par livre, dans l'ordre canonique.
  ///
  /// Sert au pourcentage du catalogue (PROG-03, LUM-095) sans charger les
  /// mots masquables de chaque verset. Un livre sans verset éligible est
  /// absent.
  Future<Map<String, List<String>>> eligibleVerseIdsByBook();

  /// Ligne de grille et taille de chaque niveau du livre.
  Future<List<LevelAllocation>> levelAllocations(String bookId);

  /// Le lexique des noms propres, pour le validateur (VAL-04).
  Future<List<ProperName>> properNames();

  // Palier B : listes vides pour un livre non annoté à la main.

  Future<List<Entity>> entities(String bookId);

  Future<List<Mention>> mentions(String bookId);

  Future<List<SpeakerAnnotation>> speakers(String bookId);

  Future<List<StoryEvent>> storyEvents(String bookId);

  Future<List<Pericope>> pericopes(String bookId);

  /// La banque d'encouragements publiée (LUM-081) : le corpus n'en contient
  /// que les messages actifs, tous relus (contrôlé par `bankProblems` avant
  /// la construction). Vide tant qu'aucun message n'est relu.
  Future<List<EncouragementMessage>> encouragements();
}
