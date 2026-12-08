/// Lecture de `data/lexiques/noms_propres.yaml` (LUM-022, ANN-A2).
library;

import 'dart:io';

import 'package:yaml/yaml.dart';

/// Types admis pour un nom propre.
const Set<String> typesNomsPropres = {'personne', 'lieu', 'peuple', 'autre'};

/// Un nom propre validé : forme canonique, variantes et type.
class NomPropre {
  /// Crée un nom propre.
  const NomPropre(
    this.canonique,
    this.type,
    this.variantes, {
    this.aVerifier = false,
  });

  /// Forme canonique (`Saül`).
  final String canonique;

  /// `personne`, `lieu`, `peuple` ou `autre`.
  final String type;

  /// Autres formes du même nom (`Saul`).
  final List<String> variantes;

  /// Vrai si le premier jet marque ce nom comme douteux (`a_verifier`).
  final bool aVerifier;

  /// Toutes les formes : la canonique puis les variantes.
  List<String> get formes => [canonique, ...variantes];
}

/// Le lexique des noms propres et l'état de sa relecture.
class LexiqueNomsPropres {
  LexiqueNomsPropres._(
    this.livres,
    this.valides,
    this.relecteur,
    this.date,
    this.noms,
    this.rejetes,
    this.aTrancher,
  );

  /// Lit et valide le fichier. Lève une [FormatException] si le schéma
  /// n'est pas respecté.
  factory LexiqueNomsPropres.lire(File fichier) {
    final racine = loadYaml(fichier.readAsStringSync());
    if (racine is! YamlMap) {
      throw const FormatException('racine attendue : table');
    }
    final relecture = racine['relecture'];
    if (relecture is! YamlMap) {
      throw const FormatException('section « relecture » absente');
    }
    final livres = relecture['livres'];
    if (livres is! YamlList || livres.isEmpty) {
      throw const FormatException('relecture.livres : liste attendue');
    }
    final noms = <NomPropre>[];
    for (final entree in _liste(racine, 'noms')) {
      final canonique = _texte(entree, 'canonique');
      final type = _texte(entree, 'type');
      if (!typesNomsPropres.contains(type)) {
        throw FormatException('type inconnu pour $canonique : $type');
      }
      final variantes = entree['variantes'];
      if (variantes is! YamlList) {
        throw FormatException('$canonique : variantes doit être une liste');
      }
      final aVerifier = entree['a_verifier'] ?? false;
      if (aVerifier is! bool) {
        throw FormatException(
          '$canonique : a_verifier doit valoir true ou false',
        );
      }
      noms.add(
        NomPropre(canonique, type, [
          for (final v in variantes)
            if (v is String && v.isNotEmpty)
              v
            else
              throw FormatException('$canonique : variante invalide « $v »'),
        ], aVerifier: aVerifier),
      );
    }
    final valides = <String, (String, String)>{};
    final listeValides = relecture['valides'];
    if (listeValides != null) {
      if (listeValides is! YamlList) {
        throw const FormatException('relecture.valides : liste attendue');
      }
      for (final v in listeValides) {
        if (v is! YamlMap) {
          throw const FormatException('relecture.valides : entrée invalide');
        }
        valides[_texte(v, 'livre')] = (
          _texte(v, 'relecteur'),
          _texte(v, 'date'),
        );
      }
    }
    return LexiqueNomsPropres._(
      [for (final l in livres) '$l'],
      valides,
      '${relecture['relecteur'] ?? ''}',
      '${relecture['date'] ?? ''}',
      noms,
      [for (final e in _liste(racine, 'rejetes')) _texte(e, 'forme')],
      [for (final e in _liste(racine, 'a_trancher')) _texte(e, 'forme')],
    );
  }

  /// Livres relus (codes OSIS).
  final List<String> livres;

  /// Livres déjà validés à 100 % : code OSIS → (relecteur, date).
  final Map<String, (String, String)> valides;

  /// Nom du relecteur, vide tant que la relecture n'est pas faite.
  final String relecteur;

  /// Date de la relecture, vide tant qu'elle n'est pas faite.
  final String date;

  /// Noms propres validés.
  final List<NomPropre> noms;

  /// Candidats rejetés (pas des noms propres).
  final List<String> rejetes;

  /// Candidats encore à trancher par le relecteur.
  final List<String> aTrancher;

  /// Noms encore marqués `a_verifier`.
  List<NomPropre> get aVerifier => [
    for (final n in noms)
      if (n.aVerifier) n,
  ];

  /// Vrai quand le relecteur a signé et qu'il ne reste rien à trancher ni à
  /// vérifier.
  bool get valide =>
      relecteur.isNotEmpty &&
      date.isNotEmpty &&
      aTrancher.isEmpty &&
      aVerifier.isEmpty;

  /// Formes des noms validés (exclut les entrées `a_verifier`).
  ///
  /// Sert au ratio d'éligibilité, aux mots masquables et à la pré-annotation :
  /// une entrée douteuse ne doit pas compter comme nom propre (revue #142).
  List<String> get formes => [
    for (final n in noms)
      if (!n.aVerifier) ...n.formes,
  ];

  /// Toutes les formes candidates, y compris `a_verifier`.
  ///
  /// Sert aux seuils des motifs de généalogie / liste (vrais noms encore
  /// marqués `a_verifier` dans le premier jet) et aux contrôles du lexique.
  List<String> get formesCandidats => [for (final n in noms) ...n.formes];
}

List<YamlMap> _liste(YamlMap racine, String cle) {
  final valeur = racine[cle];
  if (valeur == null) return const [];
  if (valeur is! YamlList) {
    throw FormatException('« $cle » : liste attendue');
  }
  return [
    for (final e in valeur)
      if (e is YamlMap)
        e
      else
        throw FormatException('« $cle » : entrée invalide'),
  ];
}

String _texte(YamlMap entree, String cle) {
  final valeur = entree[cle];
  if (valeur is! String || valeur.isEmpty) {
    throw FormatException('champ « $cle » manquant dans $entree');
  }
  return valeur;
}
