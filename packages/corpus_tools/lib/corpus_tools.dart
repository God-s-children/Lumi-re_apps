/// Outils de construction du corpus de Lumière (`corpus.sqlite`) :
/// import du texte USFM, lexiques, annotations, allocation des niveaux.
library;

/// Aide de la ligne de commande.
const String usage = '''
corpus_tools : outils du corpus de Lumière.

Commandes prévues :
  build    construit build/corpus.sqlite et build/manifest.json (LUM-016)
  check    contrôle l'intégrité du texte (LUM-015)
''';
