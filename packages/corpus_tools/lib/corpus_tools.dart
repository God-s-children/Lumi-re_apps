/// Outils de construction du corpus de Lumière (`corpus.sqlite`) :
/// import du texte USFM, lexiques, annotations, allocation des niveaux.
library;

/// Aide de la ligne de commande.
const String usage = '''
corpus_tools : outils du corpus de Lumière.

Commandes :
  check    contrôle l'intégrité du texte et de la versification, écrit
           build/rapport_integrite.md et échoue sur toute anomalie non
           justifiée dans data/source/versification.md (LUM-015)

Commandes prévues :
  build    construit build/corpus.sqlite et build/manifest.json (LUM-016)
''';
