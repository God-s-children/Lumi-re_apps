/// Métadonnées des livres (`data/livres.yaml`, LUM-014), lues par la
/// construction du corpus (LUM-016).
///
/// Format attendu (section 3.4 et ticket LUM-014) :
///
/// ```yaml
/// relecture:
///   relecteur: Djo145
///   date: 2026-12-05
/// livres:
///   - id: Mark
///     nom_court: Marc
///     nom_long: Évangile selon Marc
///     forme_nominale: l'Évangile selon Marc
///     forme_genitive: de l'Évangile selon Marc
///     testament: NT
///     categorie: Évangiles
///     rang: 41
/// ```
///
/// Le fichier peut ne contenir qu'une partie des livres (Marc d'abord, en
/// J1) : le corpus ne contient alors que ces livres.
library;

import 'dart:io';

import 'package:corpus_tools/books/osis_codes.dart';
import 'package:domain/domain.dart';
import 'package:yaml/yaml.dart';

/// Une catégorie de livres (section 3.4 a).
typedef Categorie = ({String id, String nom, String testament, int rang});

/// Les 8 catégories, dans l'ordre. L'identifiant est le nom normalisé.
final List<Categorie> categoriesLivres = [
  for (final (i, (nom, testament)) in const [
    ('Pentateuque', 'AT'),
    ('Livres historiques', 'AT'),
    ('Livres poétiques', 'AT'),
    ('Prophètes', 'AT'),
    ('Évangiles', 'NT'),
    ('Actes', 'NT'),
    ('Épîtres', 'NT'),
    ('Apocalypse', 'NT'),
  ].indexed)
    (
      id: normaliser(nom).replaceAll(' ', '_'),
      nom: nom,
      testament: testament,
      rang: i + 1,
    ),
];

/// Les deux testaments : identifiant et nom.
const List<(String, String)> testaments = [
  ('AT', 'Ancien Testament'),
  ('NT', 'Nouveau Testament'),
];

/// Les métadonnées d'un livre.
class MetaLivre {
  /// Crée des métadonnées.
  const MetaLivre({
    required this.id,
    required this.nomCourt,
    required this.nomLong,
    required this.formeNominale,
    required this.formeGenitive,
    required this.testament,
    required this.categorie,
    required this.rang,
  });

  /// Code OSIS.
  final String id;

  /// Nom court (« Marc »).
  final String nomCourt;

  /// Nom long (« Évangile selon Marc »).
  final String nomLong;

  /// Forme nominale (« l'Évangile selon Marc »).
  final String formeNominale;

  /// Forme génitive (« de l'Évangile selon Marc »).
  final String formeGenitive;

  /// `AT` ou `NT`.
  final String testament;

  /// Nom de la catégorie, parmi [categoriesLivres].
  final String categorie;

  /// Rang canonique, de 1 à 66.
  final int rang;

  /// Identifiant de la catégorie.
  String get idCategorie =>
      categoriesLivres.firstWhere((c) => c.nom == categorie).id;
}

/// Lit `data/livres.yaml`. Lève une [FormatException] sur un champ absent
/// ou vide, un testament, une catégorie ou un code inconnus, un rang qui ne
/// correspond pas au code OSIS, ou un livre en double. Les livres sont rendus
/// dans l'ordre canonique.
List<MetaLivre> lireLivres(File fichier) {
  final racine = loadYaml(fichier.readAsStringSync());
  final liste = racine is YamlMap ? racine['livres'] : null;
  if (liste is! YamlList || liste.isEmpty) {
    throw FormatException('${fichier.path} : liste « livres » attendue.');
  }
  final livres = <MetaLivre>[];
  final vus = <String>{};
  for (final entree in liste) {
    if (entree is! YamlMap) throw FormatException('Entrée illisible : $entree');
    String champ(String cle) {
      final valeur = entree[cle];
      if (valeur is! String || valeur.trim().isEmpty) {
        throw FormatException('${entree['id']} : champ « $cle » vide.');
      }
      return valeur;
    }

    final id = champ('id');
    final code = codesLivres.where((l) => l.osis == id).firstOrNull;
    if (code == null) throw FormatException('Code OSIS inconnu : $id');
    if (!vus.add(id)) throw FormatException('$id figure deux fois.');
    if (entree['rang'] != code.rang) {
      throw FormatException(
        '$id : rang ${entree['rang']}, attendu ${code.rang}.',
      );
    }
    final testament = champ('testament');
    if (!testaments.any((t) => t.$1 == testament)) {
      throw FormatException('$id : testament inconnu « $testament ».');
    }
    final categorie = champ('categorie');
    final cat = categoriesLivres.where((c) => c.nom == categorie).firstOrNull;
    if (cat == null) {
      throw FormatException('$id : catégorie inconnue « $categorie ».');
    }
    if (cat.testament != testament) {
      throw FormatException("$id : « $categorie » n'est pas dans $testament.");
    }
    livres.add(
      MetaLivre(
        id: id,
        nomCourt: champ('nom_court'),
        nomLong: champ('nom_long'),
        formeNominale: champ('forme_nominale'),
        formeGenitive: champ('forme_genitive'),
        testament: testament,
        categorie: categorie,
        rang: code.rang,
      ),
    );
  }
  return livres..sort((a, b) => a.rang.compareTo(b.rang));
}
