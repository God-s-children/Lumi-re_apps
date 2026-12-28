import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';

/// Tout ce que le corpus sait d'un livre, lu une fois et gardé en mémoire
/// (LUM-093).
///
/// Le générateur interroge le corpus verset par verset : sur la base, une
/// série coûte des centaines de requêtes. Sur cet instantané, il n'en fait
/// plus aucune, et comme l'instantané n'est fait que de données, il peut
/// être envoyé à un autre isolat.
///
/// Il répond comme le corpus pour [bookId] ; pour un autre livre, il ne
/// connaît rien.
///
/// [ligneDeGrille], si elle est donnée, remplace la ligne de grille de tous
/// les niveaux du livre : c'est l'outil de test qui fait apparaître les 7
/// patrons (LUM-094). Le reste de l'instantané ne change pas.
Future<InMemoryCorpus> chargerInstantane(
  CorpusRepository corpus,
  String bookId, {
  int? ligneDeGrille,
}) async {
  final manifest = await corpus.manifest();
  final book = await corpus.book(bookId);
  if (book == null) return InMemoryCorpus(manifest: manifest);

  final chapters = await corpus.chapters(bookId);
  final verses = [
    for (final c in chapters) ...await corpus.chapterVerses(bookId, c.number),
  ];
  final allocations = [
    for (final a in await corpus.levelAllocations(bookId))
      ligneDeGrille == null ? a : a.copyWith(gridRow: ligneDeGrille),
  ];

  // Les annotations des niveaux viennent en une requête par niveau ; celles
  // des versets hors niveau (non éligibles), une par une.
  final annotations = <String, VerseAnnotation>{
    for (final a in allocations)
      for (final n in await corpus.levelAnnotations(bookId, a.level))
        n.verseId: n,
  };
  for (final v in verses) {
    if (annotations.containsKey(v.id)) continue;
    final n = await corpus.annotation(v.id);
    if (n != null) annotations[v.id] = n;
  }

  return InMemoryCorpus(
    manifest: manifest,
    books: [book],
    chapters: chapters,
    verses: verses,
    annotations: [for (final v in verses) ?annotations[v.id]],
    levelAllocations: allocations,
    entities: await corpus.entities(bookId),
    mentions: await corpus.mentions(bookId),
    speakers: await corpus.speakers(bookId),
    storyEvents: await corpus.storyEvents(bookId),
    pericopes: await corpus.pericopes(bookId),
    // Les leurres se trient par type de nom : personne, lieu… (D26).
    properNames: await corpus.properNames(),
    // Banque préparée du livre : même source que le générateur direct
    // (GEN-01), sinon hors-fil retomberait toujours sur le v10.
    preparedQuestions: await corpus.preparedQuestions(bookId),
  );
}
