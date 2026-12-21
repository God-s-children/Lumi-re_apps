import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../bible/feuilletage.dart';
import 'cadre_bible.dart';

/// Les pages de la Bible, l'une sur l'autre, qui tournent autour de la
/// reliure (le bord gauche) selon un [Feuilletage].
///
/// - Vers l'avant, [dessous] est la page d'arrivée ; les [feuilles]
///   (la page de départ, puis les pages qui passent) la recouvrent et
///   partent une à une vers la gauche en se soulevant.
/// - Vers l'arrière, [dessous] est la page de départ ; les [feuilles]
///   (les pages qui passent, puis la page d'arrivée) reviennent de la
///   gauche et se posent dessus.
///
/// Chaque feuille garde son contenu sous une transformation (rotation
/// autour de l'axe vertical, avec perspective) : son texte n'est ni
/// reconstruit ni remis en page pendant l'animation, seule la
/// transformation change, et chaque contenu a son propre calque
/// (`RepaintBoundary`). Un dégradé qui suit l'angle ombre la feuille qui
/// se courbe, et une ombre douce tombe sur la page en dessous.
///
/// Sans [feuilletage], seule [dessous] s'affiche.
class PileDeFeuillets extends StatelessWidget {
  const PileDeFeuillets({
    required this.dessous,
    this.feuilletage,
    this.feuilles = const [],
    this.temps,
    super.key,
  });

  final Widget dessous;
  final Feuilletage? feuilletage;
  final List<Widget> feuilles;

  /// L'avancée du feuilletage, de 0 à 1 (sur sa durée).
  final Animation<double>? temps;

  @override
  Widget build(BuildContext context) {
    final f = feuilletage;
    final temps = this.temps;
    if (f == null || temps == null) {
      return Stack(
        fit: StackFit.expand,
        children: [_Feuille(angle: 0, visible: true, child: dessous)],
      );
    }
    final palette = Palette.of(context);
    return LayoutBuilder(
      builder: (context, contraintes) {
        final largeur = contraintes.maxWidth;
        return AnimatedBuilder(
          animation: temps,
          builder: (context, _) {
            final t = temps.value * f.duree;
            final p = [for (var k = 0; k < f.nombre; k++) f.avancee(k, t)];
            final couches = <Widget>[];
            if (f.sens == Sens.avant) {
              // De bas en haut : l'arrivée, puis les feuilles de la
              // dernière à tourner à la première.
              couches.add(
                _Feuille(angle: 0, visible: p.last > 0, child: dessous),
              );
              for (var k = f.nombre - 1; k >= 0; k--) {
                final angle = p[k] * math.pi / 2;
                final visible = p[k] < 1 && (k == 0 || p[k - 1] > 0);
                couches
                  ..add(
                    _OmbrePortee(
                      angle: visible ? angle : 0,
                      largeur: largeur,
                      key: ValueKey('ombre$k'),
                    ),
                  )
                  ..add(
                    _Feuille(
                      angle: angle,
                      visible: visible,
                      largeur: largeur,
                      reflet: palette.lueur,
                      key: ValueKey('feuille$k'),
                      child: feuilles[k],
                    ),
                  );
              }
            } else {
              // De bas en haut : le départ, puis les feuilles dans
              // l'ordre où elles se posent.
              couches.add(
                _Feuille(angle: 0, visible: p.first < 1, child: dessous),
              );
              for (var k = 0; k < f.nombre; k++) {
                final angle = (1 - p[k]) * math.pi / 2;
                final visible = p[k] > 0 && (k == f.nombre - 1 || p[k + 1] < 1);
                couches
                  ..add(
                    _OmbrePortee(
                      angle: visible ? angle : 0,
                      largeur: largeur,
                      key: ValueKey('ombre$k'),
                    ),
                  )
                  ..add(
                    _Feuille(
                      angle: angle,
                      visible: visible,
                      largeur: largeur,
                      reflet: palette.lueur,
                      key: ValueKey('feuille$k'),
                      child: feuilles[k],
                    ),
                  );
              }
            }
            return Stack(fit: StackFit.expand, children: couches);
          },
        );
      },
    );
  }
}

/// La perspective d'une feuille de [largeur] pixels tournée de [angle] :
/// son bord libre se soulève vers le lecteur.
Matrix4 transformationFeuille(double angle, double largeur) {
  if (angle == 0) return Matrix4.identity();
  return Matrix4.identity()
    ..setEntry(3, 2, 0.3 / math.max(largeur, 1))
    ..rotateY(angle);
}

class _Feuille extends StatelessWidget {
  const _Feuille({
    required this.angle,
    required this.visible,
    required this.child,
    this.largeur = 0,
    this.reflet = const Color(0xFFFFF6E6),
    super.key,
  });

  final double angle;
  final bool visible;
  final double largeur;
  final Color reflet;
  final Widget child;

  @override
  Widget build(BuildContext context) => Offstage(
    offstage: !visible,
    child: Transform(
      alignment: Alignment.centerLeft,
      transform: transformationFeuille(angle, largeur),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: child),
          IgnorePointer(
            child: CustomPaint(
              painter: _Courbure(angle: angle, reflet: reflet),
            ),
          ),
        ],
      ),
    ),
  );
}

/// La feuille qui se soulève se courbe : un reflet près de la reliure, une
/// ombre qui gagne vers le bord libre, plus marqués à mesure qu'elle se
/// dresse.
class _Courbure extends CustomPainter {
  _Courbure({required this.angle, required this.reflet});

  final double angle;
  final Color reflet;

  @override
  void paint(Canvas canvas, Size size) {
    if (angle <= 0) return;
    final a = math.sin(angle);
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            ombrePage.withValues(alpha: .10 * a),
            reflet.withValues(alpha: .22 * a),
            reflet.withValues(alpha: 0),
            ombrePage.withValues(alpha: .32 * a),
          ],
          stops: const [0, .18, .45, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_Courbure ancien) =>
      ancien.angle != angle || ancien.reflet != reflet;
}

/// L'ombre qu'une feuille soulevée de [angle] jette sur la page en
/// dessous : une bande douce qui suit son bord libre, la plus sombre à
/// mi-course.
class _OmbrePortee extends StatelessWidget {
  const _OmbrePortee({required this.angle, required this.largeur, super.key});

  final double angle;
  final double largeur;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      painter: _PeintreOmbre(angle: angle, largeur: largeur),
    ),
  );
}

class _PeintreOmbre extends CustomPainter {
  _PeintreOmbre({required this.angle, required this.largeur});

  final double angle;
  final double largeur;

  @override
  void paint(Canvas canvas, Size size) {
    if (angle <= 0 || angle >= math.pi / 2) return;
    final m = transformationFeuille(angle, size.width);
    final bord = MatrixUtils.transformPoint(m, Offset(size.width, 0)).dx;
    final force = math.sin(2 * angle);
    final etendue = size.width * (.06 + .16 * math.sin(angle));
    final rect = Rect.fromLTWH(bord, 0, etendue, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            ombrePage.withValues(alpha: .30 * force),
            ombrePage.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
    // La page en dessous reçoit moins de lumière tant que la feuille est
    // levée au-dessus d'elle.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, bord, size.height),
      Paint()..color = ombrePage.withValues(alpha: .10 * force),
    );
  }

  @override
  bool shouldRepaint(_PeintreOmbre ancien) =>
      ancien.angle != angle || ancien.largeur != largeur;
}
