/// Échantillons de relecture du palier A (LUM-028, ANN-A6).
///
/// `corpus_tools sample --livre X --n 50 --graine Y` tire n versets d'un
/// livre (tous ses versets s'il en a moins) et écrit
/// `docs/relectures/<livre>.csv`, que les relecteurs remplissent (LUM-029).
///
/// Le tirage est reproductible : même livre, même n et même graine donnent
/// toujours le même échantillon, sur toute machine et avec toute version de
/// Dart. Il n'utilise donc pas `Random` de `dart:math`, dont l'algorithme
/// n'est pas garanti, mais un générateur xorshift32 écrit ici.
library;

import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/annotation/masquables.dart';

/// Générateur pseudo-aléatoire xorshift32 (Marsaglia, 2003) : simple,
/// déterministe et indépendant de la plateforme (machine virtuelle Dart).
class Hasard {
  /// Crée un générateur à partir de [graine] (n'importe quel entier).
  Hasard(int graine) : _etat = _melanger(graine);

  int _etat;

  static const int _masque = 0xFFFFFFFF;

  // Mélange de la graine (constante du nombre d'or), pour que deux graines
  // voisines donnent des suites différentes dès le premier tirage. L'état
  // ne doit jamais être nul.
  static int _melanger(int graine) {
    final x = ((graine & _masque) * 0x9E3779B1) & _masque;
    return x == 0 ? 0x6D2B79F5 : x;
  }

  /// Entier suivant, entre 0 inclus et [borne] exclu.
  int entier(int borne) {
    if (borne <= 0) throw ArgumentError.value(borne, 'borne');
    var x = _etat;
    x ^= (x << 13) & _masque;
    x ^= x >> 17;
    x ^= (x << 5) & _masque;
    _etat = x;
    return x % borne;
  }
}

/// Tire [n] éléments de [elements] sans remise (mélange de Fisher-Yates
/// partiel) et les rend **dans leur ordre d'origine**. Si [n] dépasse la
/// taille de la liste, tous les éléments sont rendus.
List<T> tirerEchantillon<T>(List<T> elements, int n, int graine) {
  if (n < 0) throw ArgumentError.value(n, 'n');
  final indices = [for (var i = 0; i < elements.length; i++) i];
  final k = n < indices.length ? n : indices.length;
  final hasard = Hasard(graine);
  for (var i = 0; i < k; i++) {
    final j = i + hasard.entier(indices.length - i);
    final t = indices[i];
    indices[i] = indices[j];
    indices[j] = t;
  }
  final choisis = indices.sublist(0, k)..sort();
  return [for (final i in choisis) elements[i]];
}

/// Une ligne du fichier de relecture.
typedef LigneRelecture = ({
  String id,
  String texte,
  bool eligible,
  String? motif,
  List<String> masquables,
});

/// Lignes de relecture de [versets] (identifiant et texte, dans l'ordre du
/// livre) : statut d'éligibilité (LUM-023) et, pour un verset éligible, ses
/// mots masquables par score décroissant (LUM-024). Lève une
/// [ArgumentError] si un verset n'a pas de statut.
List<LigneRelecture> lignesRelecture(
  List<(String, String)> versets,
  Map<String, StatutEligibilite> statuts,
  CalculMasquables masquables,
) => [
  for (final (id, texte) in versets)
    if (statuts[id] case final s?)
      (
        id: id,
        texte: texte,
        eligible: s.eligible,
        motif: s.motif,
        masquables: s.eligible
            ? [for (final m in masquables.pour(texte)) m.forme]
            : const [],
      )
    else
      throw ArgumentError("$id : pas de statut d'éligibilité"),
];

/// En-tête du fichier de relecture. Les deux dernières colonnes sont à
/// remplir par le relecteur.
const List<String> enteteRelecture = [
  'id',
  'texte',
  'éligible',
  'motif',
  'mots masquables',
  'ok ?',
  'commentaire',
];

/// Séparateur des colonnes : le point-virgule, que les tableurs réglés en
/// français attendent.
const String separateurCsv = ';';

/// Contenu du fichier de relecture : UTF-8 **avec BOM** (sinon Excel
/// affiche mal les accents), séparateur `;`, une ligne par verset, les
/// colonnes « ok ? » et « commentaire » vides.
String echantillonEnCsv(List<LigneRelecture> lignes) {
  final b = StringBuffer('﻿')
    ..writeln(enteteRelecture.map(_champ).join(separateurCsv));
  for (final l in lignes) {
    b.writeln(
      [
        l.id,
        l.texte,
        l.eligible ? 'oui' : 'non',
        l.motif ?? '',
        l.masquables.join(', '),
        '',
        '',
      ].map(_champ).join(separateurCsv),
    );
  }
  return b.toString();
}

String _champ(String texte) => texte.contains(RegExp('[";\n\r]'))
    ? '"${texte.replaceAll('"', '""')}"'
    : texte;
