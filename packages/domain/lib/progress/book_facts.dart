/// Les faits d'un livre tirés du corpus (LUM-098) : ce dont la progression
/// a besoin pour le pourcentage, les niveaux et le seuil d'une série.
library;

import '../model/projections.dart';
import '../ports/corpus_repository.dart';

/// Les [BookFacts] de [bookId] : nombre de niveaux et ligne de grille de
/// chacun (allocation des niveaux, section 4.3), versets éligibles de
/// chaque niveau (annotations, PROG-03).
///
/// Un livre sans allocation donne `levelCount` 0 : aucun niveau, aucun
/// verset éligible, 0 %.
Future<BookFacts> loadBookFacts(CorpusRepository corpus, String bookId) async {
  final allocations = [...await corpus.levelAllocations(bookId)]
    ..sort((a, b) => a.level.compareTo(b.level));
  return BookFacts(
    bookId: bookId,
    levelCount: allocations.length,
    gridRowByLevel: {for (final a in allocations) a.level: a.gridRow},
    eligibleVerseIdsByLevel: {
      for (final a in allocations)
        a.level: [
          for (final v in await corpus.levelAnnotations(bookId, a.level))
            if (v.eligible) v.verseId,
        ],
    },
  );
}
