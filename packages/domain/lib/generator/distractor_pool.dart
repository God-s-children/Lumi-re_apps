/// Construit le vivier de distracteurs à partir d'un [CorpusRepository].
library;

import '../model/corpus.dart';
import '../ports/corpus_repository.dart';
import '../text/normaliser.dart';
import 'patterns/fill_blank_choice.dart';
import 'patterns/fill_blank_shared.dart';

/// Tous les mots masquables du livre, avec leur rang canonique.
Future<List<DistractorCandidate>> buildDistractorPool(
  CorpusRepository corpus,
  String bookId, {

  /// Annotations du livre, si elles sont déjà lues.
  Map<String, VerseAnnotation>? annotations,
}) async {
  final types = <String, Set<String>>{};
  for (final n in await corpus.properNames()) {
    (types[n.normalizedForm] ??= {}).add(n.type);
  }
  final chapters = await corpus.chapters(bookId);
  final out = <DistractorCandidate>[];
  var ordinal = 0;
  for (final ch in chapters) {
    final verses = await corpus.chapterVerses(bookId, ch.number);
    for (final v in verses) {
      final ann = annotations == null
          ? await corpus.annotation(v.id)
          : annotations[v.id];
      if (ann == null || !ann.eligible) {
        ordinal++;
        continue;
      }
      for (final w in ann.maskableWords) {
        final form = v.text.substring(w.start, w.end + 1);
        if (form.trim().isEmpty) continue;
        // #229 : une forme élidée (`jusqu’`) n'est jamais un leurre.
        if (estElide(v.text, w)) continue;
        out.add(
          DistractorCandidate(
            verseId: v.id,
            chapter: v.chapter,
            ordinal: ordinal,
            form: form,
            category: w.category,
            kinds: switch (w.category) {
              // Seuls les noms propres et les nombres ont un type.
              MaskableCategory.properName || MaskableCategory.number => kindsOf(
                normaliser(form),
                w.category,
                types,
              ),
              _ => const {},
            },
            leftWord: leftWordBefore(v.text, w.start),
          ),
        );
      }
      ordinal++;
    }
  }
  return out;
}
