/// Allocation des versets par niveau (LUM-027, ANN-ALLOC-1 à 4).
///
/// Pour chaque livre :
/// 1. `nbNiveaux = clamp(floor(N_éligibles / VERSETS_MIN_PAR_NIVEAU), 1, 10)`.
/// 2. Les versets éligibles sont triés par (difficulté croissante, ordre du
///    verset dans le livre), puis découpés en `nbNiveaux` tranches contiguës
///    de tailles égales à un près. Le niveau 1 reçoit la tranche la plus
///    facile ; quand la division ne tombe pas juste, ce sont les premiers
///    niveaux qui ont un verset de plus.
/// 3. Le niveau i d'un livre à n niveaux utilise la ligne
///    `round(1 + (i − 1) × 9 / (n − 1))` de la grille (arrondi au plus
///    proche, la moitié vers le haut), et la ligne `GRILLE_LIVRE_UNIQUE` si
///    n = 1.
///
/// Le calcul est déterministe. L'écriture dans `corpus.sqlite`
/// (`verse_annotations.level`, `level_allocation`) et la version dans le
/// manifeste se font à la construction du corpus (LUM-016), avec
/// [versionAllocation].
library;

import 'dart:math' as math;

import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:domain/config/parametres.dart';

/// Version de l'algorithme d'allocation, à écrire dans le manifeste
/// (LUM-016). À incrémenter à chaque changement qui déplace des versets
/// d'un niveau à l'autre (règle, paramètre ou données).
///
/// 2 : corpus 0.2.0, lexique relu (LUM-022) : 1 279 versets changent de
/// niveau dans 38 livres, et Néhémie passe de 9 à 8 niveaux.
/// 3 : corpus 0.2.4, banque de questions des 66 livres.
const int versionAllocation = 3;

/// Nombre maximal de niveaux d'un livre (ANN-ALLOC-1).
const int nbNiveauxMax = 10;

/// Nombre de niveaux d'un livre de [eligibles] versets éligibles
/// (ANN-ALLOC-1).
int nbNiveaux(int eligibles, {int minParNiveau = versetsMinParNiveau}) {
  if (eligibles < 0) throw ArgumentError.value(eligibles, 'eligibles');
  return math.min(math.max(eligibles ~/ minParNiveau, 1), nbNiveauxMax);
}

/// Ligne de la grille utilisée par le niveau [niveau] (de 1 à [nombre])
/// d'un livre à [nombre] niveaux (ANN-ALLOC-4).
int ligneGrille(int niveau, int nombre, {int ligneUnique = grilleLivreUnique}) {
  if (nombre < 1 || nombre > nbNiveauxMax || niveau < 1 || niveau > nombre) {
    throw ArgumentError('Niveau $niveau sur $nombre impossible.');
  }
  if (nombre == 1) return ligneUnique;
  return (1 + (niveau - 1) * 9 / (nombre - 1)).round();
}

/// Tailles des [nombre] tranches qui partagent [total] versets : égales à
/// un près, les premières un peu plus grandes si la division ne tombe pas
/// juste.
List<int> taillesTranches(int total, int nombre) {
  if (total < 0 || nombre < 1) {
    throw ArgumentError('$total versets en $nombre tranches impossible.');
  }
  final base = total ~/ nombre;
  final reste = total % nombre;
  return [for (var i = 0; i < nombre; i++) base + (i < reste ? 1 : 0)];
}

/// Un niveau d'un livre : son numéro, sa ligne de grille et ses versets,
/// du plus facile au plus difficile.
class NiveauAlloue {
  /// Crée un niveau.
  const NiveauAlloue({
    required this.livre,
    required this.niveau,
    required this.ligne,
    required this.versets,
  });

  /// Code OSIS du livre.
  final String livre;

  /// Numéro du niveau, à partir de 1.
  final int niveau;

  /// Ligne de la grille (section 9), de 1 à 10.
  final int ligne;

  /// Identifiants des versets du niveau.
  final List<String> versets;
}

/// Allocation d'un livre à partir de la difficulté de chacun de ses versets
/// éligibles ([difficultes] : identifiant -> difficulté). Tous les
/// identifiants doivent appartenir au même livre, sinon [ArgumentError].
List<NiveauAlloue> allouerLivre(
  Map<String, double> difficultes, {
  int minParNiveau = versetsMinParNiveau,
  int ligneUnique = grilleLivreUnique,
}) {
  if (difficultes.isEmpty) return const [];
  final livres = {for (final id in difficultes.keys) id.split('.').first};
  if (livres.length != 1) {
    throw ArgumentError('Versets de plusieurs livres : ${livres.join(', ')}');
  }
  final livre = livres.single;
  final ordre = {for (final id in difficultes.keys) id: _ordre(id)};
  final tries = difficultes.keys.toList()
    ..sort((a, b) {
      final c = difficultes[a]!.compareTo(difficultes[b]!);
      return c != 0 ? c : ordre[a]!.compareTo(ordre[b]!);
    });
  final n = nbNiveaux(tries.length, minParNiveau: minParNiveau);
  final niveaux = <NiveauAlloue>[];
  var debut = 0;
  final tailles = taillesTranches(tries.length, n);
  for (var i = 0; i < n; i++) {
    niveaux.add(
      NiveauAlloue(
        livre: livre,
        niveau: i + 1,
        ligne: ligneGrille(i + 1, n, ligneUnique: ligneUnique),
        versets: List.unmodifiable(tries.sublist(debut, debut + tailles[i])),
      ),
    );
    debut += tailles[i];
  }
  return niveaux;
}

int _ordre(String id) {
  final parties = id.split('.');
  if (parties.length != 3) throw ArgumentError('Identifiant illisible : $id');
  return ordreNumerique(
    parties[0],
    int.parse(parties[1]),
    int.parse(parties[2]),
  );
}

/// Allocation de tous les livres : code OSIS -> niveaux.
Map<String, List<NiveauAlloue>> allouerTout(Map<String, double> difficultes) {
  final parLivre = <String, Map<String, double>>{};
  for (final MapEntry(:key, :value) in difficultes.entries) {
    parLivre.putIfAbsent(key.split('.').first, () => {})[key] = value;
  }
  return {
    for (final MapEntry(:key, :value) in parLivre.entries)
      key: allouerLivre(value),
  };
}

/// Niveau de chaque verset alloué : identifiant -> numéro de niveau (futur
/// `verse_annotations.level`).
Map<String, int> niveauParVerset(Map<String, List<NiveauAlloue>> allocation) =>
    {
      for (final niveaux in allocation.values)
        for (final n in niveaux)
          for (final id in n.versets) id: n.niveau,
    };

/// Rapport Markdown : nombre de niveaux, lignes de grille et tailles des
/// tranches de chaque livre, dans l'ordre de [livres].
String rapportAllocation(
  Map<String, List<NiveauAlloue>> allocation,
  List<String> livres,
) {
  final total = allocation.values
      .expand((n) => n)
      .fold<int>(0, (s, n) => s + n.versets.length);
  final tampon = StringBuffer()
    ..writeln('# Allocation des versets par niveau (LUM-027)')
    ..writeln()
    ..writeln(
      'Version $versionAllocation ; $versetsMinParNiveau versets au moins '
      'par niveau ; ligne $grilleLivreUnique pour un livre à un seul niveau.',
    )
    ..writeln()
    ..writeln('$total versets éligibles alloués.')
    ..writeln()
    ..writeln('| Livre | Éligibles | Niveaux | Lignes de grille | Tailles |')
    ..writeln('| --- | ---: | ---: | --- | --- |');
  for (final livre in livres) {
    final niveaux = allocation[livre];
    if (niveaux == null || niveaux.isEmpty) continue;
    final eligibles = niveaux.fold<int>(0, (s, n) => s + n.versets.length);
    tampon.writeln(
      '| $livre | $eligibles | ${niveaux.length} '
      '| ${niveaux.map((n) => n.ligne).join(', ')} '
      '| ${niveaux.map((n) => n.versets.length).join(', ')} |',
    );
  }
  return tampon.toString();
}
