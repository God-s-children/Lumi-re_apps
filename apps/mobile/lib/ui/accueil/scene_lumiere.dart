import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../providers/apparence.dart';

/// La scène de l'accueil (LUM-106) : une lumière qui descend dans la brume,
/// avec des poussières dans ses rayons. C'est le seul mouvement qui ne
/// répond pas à un geste ; partout ailleurs, l'interface reste calme.
///
/// - Elle s'allume en deux secondes à l'ouverture, puis respire lentement.
/// - Sur un ordinateur, la lumière suit un peu la souris.
/// - Elle reste une image fixe quand l'appareil demande de réduire les
///   animations, et dans les tests ([mouvementContinuProvider]).
/// - Sans shader (un navigateur qui le refuse), un dégradé la remplace.
///
/// Purement décorative : les lecteurs d'écran l'ignorent.
class SceneLumiere extends ConsumerStatefulWidget {
  const SceneLumiere({super.key});

  @override
  ConsumerState<SceneLumiere> createState() => _SceneLumiereState();
}

class _SceneLumiereState extends ConsumerState<SceneLumiere>
    with SingleTickerProviderStateMixin {
  /// Chargé une fois pour toute l'application.
  static Future<ui.FragmentProgram>? _programme;

  ui.FragmentShader? _shader;
  late final Ticker _horloge = createTicker(_battement);

  /// Ce que le peintre lit à chaque image : le temps, la force de la
  /// lumière et la position lissée de la souris.
  final _etat = ValueNotifier(const _EtatScene(temps: 12, force: 1));
  Offset _cible = Offset.zero;
  Offset _pointeur = Offset.zero;
  Duration _dernier = Duration.zero;

  /// Durée de l'allumage, à l'ouverture.
  static const _allumage = 2.2;

  @override
  void initState() {
    super.initState();
    _programme ??= ui.FragmentProgram.fromAsset('shaders/lumiere.frag');
    _programme!.then(
      (programme) {
        if (mounted) setState(() => _shader = programme.fragmentShader());
      },
      onError: (Object e) {
        // Le dégradé de secours reste affiché.
        debugPrint('Scène de lumière sans shader : $e');
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final anime =
        ref.read(mouvementContinuProvider) &&
        !MediaQuery.disableAnimationsOf(context);
    if (anime && !_horloge.isActive) {
      _etat.value = const _EtatScene(temps: 0, force: 0);
      _dernier = Duration.zero;
      _horloge.start();
    } else if (!anime && _horloge.isActive) {
      _horloge.stop();
      _etat.value = const _EtatScene(temps: 12, force: 1);
    }
  }

  void _battement(Duration ecoule) {
    // 30 images par seconde suffisent à une brume ; la batterie dure plus.
    if (ecoule - _dernier < const Duration(milliseconds: 33)) return;
    _dernier = ecoule;
    final t = ecoule.inMicroseconds / 1e6;
    _pointeur = Offset.lerp(_pointeur, _cible, 0.06)!;
    final allumage = (t / _allumage).clamp(0.0, 1.0);
    _etat.value = _EtatScene(
      temps: t,
      force: Curves.easeOutCubic.transform(allumage),
      pointeur: _pointeur,
    );
  }

  @override
  void dispose() {
    _horloge.dispose();
    _etat.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: MouseRegion(
        onHover: (e) {
          final taille = context.size;
          if (taille == null || taille.isEmpty) return;
          _cible = Offset(
            e.localPosition.dx / taille.width * 2 - 1,
            e.localPosition.dy / taille.height * 2 - 1,
          );
        },
        onExit: (_) => _cible = Offset.zero,
        child: CustomPaint(
          size: Size.infinite,
          painter: _PeintreLumiere(
            etat: _etat,
            shader: _shader,
            palette: Palette.of(context),
          ),
        ),
      ),
    );
  }
}

@immutable
class _EtatScene {
  const _EtatScene({
    required this.temps,
    required this.force,
    this.pointeur = Offset.zero,
  });

  final double temps;
  final double force;
  final Offset pointeur;
}

class _PeintreLumiere extends CustomPainter {
  _PeintreLumiere({
    required this.etat,
    required this.shader,
    required this.palette,
  }) : super(repaint: etat);

  final ValueListenable<_EtatScene> etat;
  final ui.FragmentShader? shader;
  final Palette palette;

  /// La source de lumière, en haut, un peu à droite du centre : le titre,
  /// aligné à gauche, reste dans la partie calme.
  static const _source = Offset(0.58, 0.16);

  @override
  void paint(Canvas canvas, Size size) {
    final e = etat.value;
    final rect = Offset.zero & size;
    final s = shader;
    if (s == null) {
      _secours(canvas, rect, e.force);
      return;
    }
    var i = 0;
    void f(double v) => s.setFloat(i++, v);
    void c(Color couleur) {
      f(couleur.r);
      f(couleur.g);
      f(couleur.b);
    }

    f(size.width);
    f(size.height);
    f(e.temps);
    f(_source.dx);
    f(_source.dy);
    c(palette.fond);
    c(palette.brume);
    c(palette.lueur);
    f(e.force);
    f(e.pointeur.dx);
    f(e.pointeur.dy);
    canvas.drawRect(rect, Paint()..shader = s);
  }

  /// Sans shader : la brume, le fond, et un halo.
  void _secours(Canvas canvas, Rect rect, double force) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.brume, palette.fond],
        ).createShader(rect),
    );
    final centre = Offset(rect.width * _source.dx, rect.height * _source.dy);
    canvas.drawCircle(
      centre,
      rect.shortestSide * 0.8,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                palette.lueur.withValues(alpha: 0.85 * force),
                palette.lueur.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: centre, radius: rect.shortestSide * 0.8),
            ),
    );
  }

  @override
  bool shouldRepaint(_PeintreLumiere ancien) =>
      ancien.shader != shader || ancien.palette != palette;
}
