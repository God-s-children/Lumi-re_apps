// Métadonnées provisoires des 66 livres, **pour les tests seulement** :
// data/livres.yaml est produit par LUM-014. Les noms sont les codes OSIS ;
// testament et catégorie suivent la section 3.4 f.
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/corpus/livres.dart';

/// Catégorie d'un livre d'après son rang (section 3.4 f).
String categorieDuRang(int rang) => switch (rang) {
  <= 5 => 'Pentateuque',
  <= 17 => 'Livres historiques',
  <= 22 => 'Livres poétiques',
  <= 39 => 'Prophètes',
  <= 43 => 'Évangiles',
  44 => 'Actes',
  <= 65 => 'Épîtres',
  _ => 'Apocalypse',
};

/// Les 66 livres, avec des noms provisoires.
final List<MetaLivre> livresProvisoires = [
  for (final l in codesLivres)
    MetaLivre(
      id: l.osis,
      nomCourt: l.osis,
      nomLong: 'Livre ${l.osis}',
      formeNominale: 'le livre ${l.osis}',
      formeGenitive: 'du livre ${l.osis}',
      testament: l.rang <= 39 ? 'AT' : 'NT',
      categorie: categorieDuRang(l.rang),
      rang: l.rang,
    ),
];
