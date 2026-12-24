import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// L'en-tête courant d'une page de Bible : le titre en petites capitales
/// au centre, sous lequel court un double filet, comme en haut des pages
/// imprimées. À gauche, le retour ; le titre peut être un bouton (le choix
/// du chapitre).
class EnTeteCourant extends StatelessWidget {
  const EnTeteCourant({
    required this.titre,
    required this.onRetour,
    required this.tooltipRetour,
    this.onTitre,
    this.tooltipTitre,
    this.action,
    super.key,
  });

  final String titre;
  final VoidCallback onRetour;
  final String tooltipRetour;
  final VoidCallback? onTitre;
  final String? tooltipTitre;

  /// À droite, en face du retour : un bouton de 48 px.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final style = TextStyle(
      fontFamily: policeLecture,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      letterSpacing: 2.2,
      color: palette.encreDouce,
    );
    final texte = Text(
      titre.toUpperCase(),
      style: style,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    Widget centre = texte;
    if (onTitre != null) {
      centre = Tooltip(
        message: tooltipTitre ?? '',
        child: Semantics(
          container: true,
          button: true,
          label: titre,
          hint: tooltipTitre,
          child: InkWell(
            onTap: onTitre,
            borderRadius: const BorderRadius.all(Radius.circular(rayonPierre)),
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: texte),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.expand_more,
                        size: 20,
                        color: palette.lampeTexte,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      centre = Semantics(header: true, child: texte);
    }
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: tooltipRetour,
                  icon: const Icon(Icons.arrow_back),
                  color: palette.encre,
                  onPressed: onRetour,
                ),
                Expanded(child: Center(child: centre)),
                SizedBox(width: 48, child: action),
              ],
            ),
            const SizedBox(height: 4),
            const _DoubleFilet(),
          ],
        ),
      ),
    );
  }
}

class _DoubleFilet extends StatelessWidget {
  const _DoubleFilet();

  @override
  Widget build(BuildContext context) {
    final couleur = Palette.of(context).trait;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(height: 1.4, color: couleur),
          const SizedBox(height: 2),
          Container(height: .7, color: couleur),
        ],
      ),
    );
  }
}

/// Un fleuron discret : un filet, un petit losange, un filet. Il sépare le
/// titre d'un livre de son texte, et marque la fin d'un chapitre.
class Fleuron extends StatelessWidget {
  const Fleuron({this.largeur = 120, super.key});

  final double largeur;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: largeur,
      height: 12,
      child: CustomPaint(painter: _PeintreFleuron(Palette.of(context).lampe)),
    ),
  );
}

class _PeintreFleuron extends CustomPainter {
  _PeintreFleuron(this.couleur);

  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final filet = Paint()
      ..color = couleur.withValues(alpha: .7)
      ..strokeWidth = 1;
    canvas
      ..drawLine(Offset(0, c.dy), Offset(c.dx - 9, c.dy), filet)
      ..drawLine(Offset(c.dx + 9, c.dy), Offset(size.width, c.dy), filet);
    final losange = Path()
      ..moveTo(c.dx, c.dy - 5)
      ..lineTo(c.dx + 5, c.dy)
      ..lineTo(c.dx, c.dy + 5)
      ..lineTo(c.dx - 5, c.dy)
      ..close();
    canvas.drawPath(losange, Paint()..color = couleur);
  }

  @override
  bool shouldRepaint(_PeintreFleuron ancien) => ancien.couleur != couleur;
}
