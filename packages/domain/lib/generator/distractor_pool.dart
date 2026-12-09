/// Construit le vivier de distracteurs à partir d'un [CorpusRepository].
library;

import '../model/corpus.dart';
import '../ports/corpus_repository.dart';
import 'patterns/fill_blank_choice.dart';

/// Tous les mots masquables du livre, avec leur rang canonique.
Future<List<DistractorCandidate>> buildDistractorPool(
  CorpusRepository corpus,
  String bookId,
) async {
  final chapters = await corpus.chapters(bookId);
  final out = <DistractorCandidate>[];
  var ordinal = 0;
  for (final ch in chapters) {
    final verses = await corpus.chapterVerses(bookId, ch.number);
    for (final v in verses) {
      final ann = await corpus.annotation(v.id);
      if (ann == null || !ann.eligible) {
        ordinal++;
        continue;
      }
      for (final w in ann.maskableWords) {
        final form = v.text.substring(w.start, w.end + 1);
        if (form.trim().isEmpty) continue;
        out.add(
          DistractorCandidate(
            verseId: v.id,
            chapter: v.chapter,
            ordinal: ordinal,
            form: form,
            category: w.category,
          ),
        );
      }
      ordinal++;
    }
  }
  return out;
}
