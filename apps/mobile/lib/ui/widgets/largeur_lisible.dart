import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Largeur maximale du contenu (LUM-104) : au-delà, les lignes de texte
/// deviennent trop longues pour se lire et les boutons s'étirent.
const double largeurContenuMax = 720;

/// Donne à [builder] les marges qui centrent un contenu d'au plus
/// [largeurMax] pixels dans la place disponible.
///
/// Les marges vont **dans** la liste qui défile (son `padding`) plutôt
/// qu'autour d'elle : la liste garde toute la largeur, donc la molette de
/// la souris fait défiler la page partout, et la barre de défilement reste
/// au bord de la fenêtre.
class LargeurLisible extends StatelessWidget {
  const LargeurLisible({
    required this.builder,
    this.largeurMax = largeurContenuMax,
    super.key,
  });

  final Widget Function(BuildContext context, EdgeInsets marges) builder;

  final double largeurMax;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) {
      final largeur = contraintes.maxWidth;
      final marge = largeur.isFinite
          ? math.max(0.0, (largeur - largeurMax) / 2)
          : 0.0;
      return builder(context, EdgeInsets.symmetric(horizontal: marge));
    },
  );
}
