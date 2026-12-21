import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// La largeur au-delà de laquelle la page devient un livre posé sur la
/// table : une marge couleur de table autour, une ombre douce, une tranche
/// plus épaisse.
const double largeurLivrePose = 600;

/// La largeur maximale d'une page : la colonne de texte ne dépasse pas
/// [largeurColonneMax], avec de larges marges autour.
const double largeurPageMax = 760;

/// La colonne de texte : une soixantaine de caractères par ligne au plus,
/// la longueur qui se lit sans fatigue.
const double largeurColonneMax = 620;

/// Les marges d'une page de largeur [largeur] : de quoi centrer une
/// colonne d'au plus [largeurColonneMax] pixels, et jamais moins de 24.
EdgeInsets margesPage(double largeur) {
  final marge = math.max(
    largeur >= largeurLivrePose ? 40.0 : 24.0,
    (largeur - largeurColonneMax) / 2,
  );
  return EdgeInsets.symmetric(horizontal: marge);
}

/// Les couleurs de la tranche dorée : l'or de la tranche d'une vieille
/// Bible le jour, un or éteint la nuit, pour ne pas briller dans le noir.
@immutable
class CouleursTranche {
  const CouleursTranche({
    required this.claire,
    required this.base,
    required this.sombre,
  });

  final Color claire;
  final Color base;
  final Color sombre;

  static const jour = CouleursTranche(
    claire: Color(0xFFEBC889),
    base: Color(0xFFD69E4F),
    sombre: Color(0xFFA8772F),
  );

  static const nuit = CouleursTranche(
    claire: Color(0xFFA8875A),
    base: Color(0xFF86663D),
    sombre: Color(0xFF5E472A),
  );

  static CouleursTranche of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? nuit : jour;
}

/// La couleur de l'ombre des pages : un brun très sombre, jamais du noir.
const Color ombrePage = Color(0xFF2A1C0E);

/// La Bible ouverte : la page, et de chaque côté la tranche dorée des
/// pages, dont l'épaisseur dit où l'on est dans le volume.
///
/// [position] va de 0 (la Genèse : presque toutes les pages à droite) à 1
/// (l'Apocalypse : presque toutes à gauche). Elle peut bouger pendant un
/// feuilletage : seules les tranches se repeignent. Leur place est
/// réservée, de la largeur de la plus épaisse : la page ne change jamais
/// de largeur, et son texte n'est jamais remis en page pendant
/// l'animation.
///
/// Toucher la tranche de gauche ou de droite appelle [onBordGauche] ou
/// [onBordDroit] (le chapitre précédent ou suivant) ; les boutons de la
/// page font la même chose pour les lecteurs d'écran.
class CadreBible extends StatelessWidget {
  const CadreBible({
    required this.position,
    required this.child,
    this.onBordGauche,
    this.onBordDroit,
    super.key,
  });

  final ValueListenable<double> position;
  final Widget child;
  final VoidCallback? onBordGauche;
  final VoidCallback? onBordDroit;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final couleurs = CouleursTranche.of(context);
    return ColoredBox(
      color: palette.surfaceBasse,
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final pose = contraintes.maxWidth >= largeurLivrePose;
          final place = pose ? 18.0 : 10.0;
          Widget tranche(bool gauche) => SizedBox(
            width: place,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: PeintreTranche(
                  position: position,
                  gauche: gauche,
                  couleurs: couleurs,
                  fond: palette.surfaceBasse,
                ),
                size: Size.infinite,
              ),
            ),
          );
          final enHaut = MediaQuery.paddingOf(context).top + 72;
          // Au doigt, la zone à toucher déborde un peu sur la page : la
          // tranche seule serait trop étroite. Sur ordinateur, elle s'en
          // tient à la tranche : la souris est précise, et la barre de
          // défilement de la page longe son bord droit (elle doit rester
          // saisissable, et la molette doit faire défiler partout).
          final deborde = switch (ScrollConfiguration.of(context)
              .getPlatform(context)) {
            TargetPlatform.linux ||
            TargetPlatform.macOS ||
            TargetPlatform.windows => 0.0,
            _ => 14.0,
          };
          Widget bord(bool gauche, VoidCallback? action) => Positioned(
            left: gauche ? 0 : null,
            right: gauche ? null : 0,
            top: enHaut,
            bottom: 0,
            width: place + deborde,
            child: ExcludeSemantics(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: action,
                ),
              ),
            ),
          );
          Widget livre = Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  tranche(true),
                  Expanded(child: child),
                  tranche(false),
                ],
              ),
              if (onBordGauche != null) bord(true, onBordGauche),
              if (onBordDroit != null) bord(false, onBordDroit),
            ],
          );
          if (!pose) return livre;
          // Sur un grand écran, le livre est posé sur la table, centré.
          livre = DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: ombrePage.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? .35
                        : .14,
                  ),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: livre,
          );
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: largeurPageMax + 2 * place,
                ),
                child: livre,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// La tranche dorée d'un côté de la page : les bords des feuilles empilés,
/// plus épais du côté où il reste le plus de pages.
class PeintreTranche extends CustomPainter {
  PeintreTranche({
    required this.position,
    required this.gauche,
    required this.couleurs,
    required this.fond,
  }) : super(repaint: position);

  final ValueListenable<double> position;
  final bool gauche;
  final CouleursTranche couleurs;
  final Color fond;

  /// L'épaisseur de la tranche, de 0 à 1, pour une [position] donnée :
  /// à gauche les pages déjà lues, à droite celles qui restent. Jamais
  /// tout à fait nulle : la couverture et la dernière feuille restent.
  static double epaisseur(double position, {required bool gauche}) {
    final p = position.clamp(0.0, 1.0);
    return 0.12 + 0.88 * (gauche ? p : 1 - p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final epaisseurMax = size.width;
    final t = epaisseurMax * epaisseur(position.value, gauche: gauche);
    final x0 = gauche ? size.width - t : 0.0;
    final rect = Rect.fromLTWH(x0, 0, t, size.height);
    final rayon = Radius.circular(math.min(4, t));
    final forme = RRect.fromRectAndCorners(
      rect,
      topLeft: gauche ? rayon : Radius.zero,
      bottomLeft: gauche ? rayon : Radius.zero,
      topRight: gauche ? Radius.zero : rayon,
      bottomRight: gauche ? Radius.zero : rayon,
    );
    // L'or, plus clair contre la page, plus sombre vers l'extérieur.
    canvas.drawRRect(
      forme,
      Paint()
        ..shader = LinearGradient(
          begin: gauche ? Alignment.centerRight : Alignment.centerLeft,
          end: gauche ? Alignment.centerLeft : Alignment.centerRight,
          colors: [couleurs.claire, couleurs.base, couleurs.sombre],
          stops: const [0, .55, 1],
        ).createShader(rect),
    );
    // Les bords des feuilles : de fines lignes serrées.
    final ligne = Paint()
      ..color = couleurs.sombre.withValues(alpha: .35)
      ..strokeWidth = .6;
    canvas.save();
    canvas.clipRRect(forme);
    for (var x = 1.4; x < t; x += 1.6) {
      final xx = gauche ? size.width - x : x;
      canvas.drawLine(Offset(xx, 0), Offset(xx, size.height), ligne);
    }
    // Un reflet en haut et en bas, comme sur une tranche bombée.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            couleurs.sombre.withValues(alpha: .25),
            couleurs.claire.withValues(alpha: 0),
            couleurs.claire.withValues(alpha: 0),
            couleurs.sombre.withValues(alpha: .25),
          ],
          stops: const [0, .06, .94, 1],
        ).createShader(rect),
    );
    canvas.restore();
    // Le pli entre la page et la tranche.
    final xPli = gauche ? size.width - .5 : .5;
    canvas.drawLine(
      Offset(xPli, 0),
      Offset(xPli, size.height),
      Paint()
        ..color = ombrePage.withValues(alpha: .18)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(PeintreTranche ancien) =>
      ancien.position != position ||
      ancien.gauche != gauche ||
      ancien.couleurs != couleurs ||
      ancien.fond != fond;
}

/// Le fond d'une page : le papier, un peu ombré contre la reliure, à
/// gauche.
class FondPage extends StatelessWidget {
  const FondPage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final nuit = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.fond,
        gradient: LinearGradient(
          colors: [
            Color.alphaBlend(
              ombrePage.withValues(alpha: nuit ? .22 : .07),
              palette.fond,
            ),
            palette.fond,
            palette.fond,
          ],
          stops: const [0, .06, 1],
        ),
      ),
      child: child,
    );
  }
}
