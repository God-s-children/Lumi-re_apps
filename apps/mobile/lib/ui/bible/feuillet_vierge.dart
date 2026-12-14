import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'cadre_bible.dart';

/// Une page qui passe pendant le feuilletage, trop vite pour être lue.
///
/// Elle ne porte aucune lettre : de fins blocs gris, à la place des lignes,
/// suggèrent une page imprimée sans jamais inventer de texte biblique. La
/// [graine] varie la longueur des lignes et des paragraphes d'une page à
/// l'autre.
class FeuilletVierge extends StatelessWidget {
  const FeuilletVierge({required this.graine, super.key});

  final int graine;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return FondPage(
      child: CustomPaint(
        painter: _Lignes(
          graine: graine,
          encre: palette.encre,
          haut: MediaQuery.paddingOf(context).top,
          interligne: MediaQuery.textScalerOf(context).scale(20) * 1.55,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _Lignes extends CustomPainter {
  _Lignes({
    required this.graine,
    required this.encre,
    required this.haut,
    required this.interligne,
  });

  final int graine;
  final Color encre;
  final double haut;
  final double interligne;

  @override
  void paint(Canvas canvas, Size size) {
    final hasard = math.Random(graine);
    final marges = margesPage(size.width);
    final gauche = marges.left;
    final largeur = size.width - marges.horizontal;
    final pinceau = Paint()..color = encre.withValues(alpha: .11);
    final epaisseur = math.max(2.0, interligne * .16);
    // L'en-tête courant : un mot court au centre, puis un filet.
    final enTete = haut + 28;
    final motEnTete = largeur * (.18 + hasard.nextDouble() * .1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(gauche + largeur / 2, enTete),
          width: motEnTete,
          height: epaisseur,
        ),
        Radius.circular(epaisseur / 2),
      ),
      pinceau,
    );
    canvas.drawLine(
      Offset(gauche, enTete + 22),
      Offset(gauche + largeur, enTete + 22),
      Paint()
        ..color = encre.withValues(alpha: .10)
        ..strokeWidth = 1,
    );
    // Les versets : des paragraphes de lignes presque pleines, la
    // dernière plus courte.
    var y = enTete + 22 + interligne * 1.2;
    while (y < size.height - interligne) {
      final lignes = 1 + hasard.nextInt(4);
      for (var i = 0; i < lignes && y < size.height - interligne; i++) {
        final derniere = i == lignes - 1;
        final retrait = i == 0 ? interligne * .7 : 0.0;
        final longueur =
            (largeur - retrait) *
            (derniere
                ? .25 + hasard.nextDouble() * .6
                : .9 + hasard.nextDouble() * .1);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(gauche + retrait, y, longueur, epaisseur),
            Radius.circular(epaisseur / 2),
          ),
          pinceau,
        );
        y += interligne;
      }
      y += interligne * .3;
    }
  }

  @override
  bool shouldRepaint(_Lignes ancien) =>
      ancien.graine != graine ||
      ancien.encre != encre ||
      ancien.haut != haut ||
      ancien.interligne != interligne;
}
