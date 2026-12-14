import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// Le sens d'un feuilletage : vers la fin de la Bible (les pages partent
/// vers la gauche) ou vers son début (elles reviennent par la gauche).
enum Sens { avant, arriere }

/// L'horaire d'un feuilletage : quand chaque feuille commence à tourner et
/// combien de temps elle y met, en secondes.
///
/// Une seule feuille pour passer au chapitre voisin. Pour aller plus loin,
/// on feuillette comme avec le pouce : les premières pages partent vite,
/// celles du milieu presque ensemble, puis le pouce les retient et les
/// dernières tombent une à une, plus lentement, jusqu'à la bonne page.
class Feuilletage {
  Feuilletage._({
    required this.sens,
    required this.debuts,
    required this.durees,
  }) : duree = [for (var k = 0; k < debuts.length; k++) debuts[k] + durees[k]]
           .reduce(math.max);

  /// Une seule page tournée : le chapitre précédent ou suivant.
  factory Feuilletage.unePage(Sens sens) =>
      Feuilletage._(sens: sens, debuts: const [0], durees: const [0.62]);

  /// [pages] pages feuilletées (de 2 à 16), en 1,2 à 1,8 seconde selon
  /// leur nombre.
  factory Feuilletage.pages(int pages, Sens sens) {
    final n = pages.clamp(2, 16);
    final total = 1.2 + 0.6 * ((n - 4) / 12).clamp(0.0, 1.0);
    // La durée d'une feuille : la première se soulève, celles du milieu
    // filent, les dernières se posent lentement.
    final durees = [
      for (var k = 0; k < n; k++)
        k == 0 ? 0.40 : 0.30 + 0.32 * math.pow(k / (n - 1), 4),
    ];
    // L'écart entre deux départs : moyen au début, court au milieu (le
    // pouce lâche les pages en rafale), long à la fin (il les retient).
    final ecarts = [for (var k = 1; k < n; k++) _ecartRelatif(k / (n - 1))];
    final somme = ecarts.fold(0.0, (a, b) => a + b);
    final fenetre = total - durees.last;
    final debuts = <double>[0];
    for (final e in ecarts) {
      debuts.add(debuts.last + fenetre * e / somme);
    }
    return Feuilletage._(sens: sens, debuts: debuts, durees: durees);
  }

  static double _ecartRelatif(double x) =>
      1.0 - 0.45 * math.sin(math.pi * x) + 2.2 * math.pow(x, 4);

  final Sens sens;

  /// Le départ de chaque feuille, dans l'ordre où elles tournent.
  final List<double> debuts;

  /// La durée de chaque feuille.
  final List<double> durees;

  /// La durée totale.
  final double duree;

  int get nombre => debuts.length;

  /// L'avancée de la feuille [k] à l'instant [t] : 0 avant son départ, 1
  /// quand elle est posée. Adoucie : la feuille se soulève, file, puis se
  /// pose.
  double avancee(int k, double t) {
    if (t <= debuts[k]) return 0;
    if (t >= debuts[k] + durees[k] - 1e-9) return 1;
    return Curves.easeInOutSine.transform((t - debuts[k]) / durees[k]);
  }

  /// L'avancée de tout le feuilletage, de 0 à 1 : la tranche dorée passe
  /// d'un côté à l'autre à ce rythme.
  double avanceeGlobale(double t) {
    var somme = 0.0;
    for (var k = 0; k < nombre; k++) {
      somme += avancee(k, t);
    }
    return somme / nombre;
  }
}
