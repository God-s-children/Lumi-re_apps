import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Une barre du haut dont le titre suit la taille de texte choisie par
/// l'utilisateur (LUM-101, WCAG 1.4.4).
///
/// Quand la place manque, le titre passe sur deux lignes et la barre
/// grandit ; il ne se resserre qu'en dernier recours, si deux lignes ne
/// suffisent pas ou si un mot est plus large que l'écran. La barre de
/// Flutter, elle, arrête le titre à 134 % et le coupe sur une ligne.
///
/// [placeActions] est la largeur que prennent les [actions].
AppBar barreTitre(
  BuildContext context,
  String titre, {
  List<Widget>? actions,
  double placeActions = 0,
  PreferredSizeWidget? bottom,
}) {
  final theme = Theme.of(context);
  final style = theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge!;
  final base = style.fontSize!;
  final voulue = MediaQuery.textScalerOf(context).scale(base) / base;
  // La même règle que la barre de Flutter pour montrer « Retour ».
  final retour = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
  final marges = MediaQuery.paddingOf(context).horizontal;
  final largeur = max(
    80.0,
    MediaQuery.sizeOf(context).width -
        marges -
        (retour ? kToolbarHeight : 0) -
        2 * NavigationToolbar.kMiddleSpacing -
        placeActions,
  );

  final mesure = TextPainter(
    text: TextSpan(text: titre, style: style),
    textDirection: Directionality.of(context),
    maxLines: 2,
  );
  var echelle = voulue;
  double hauteur;
  while (true) {
    mesure
      ..textScaler = TextScaler.linear(echelle)
      ..layout(maxWidth: largeur);
    hauteur = mesure.height;
    // `minIntrinsicWidth` : la largeur du mot le plus long.
    final tient =
        !mesure.didExceedMaxLines && mesure.minIntrinsicWidth <= largeur;
    if (tient || echelle <= 0.5) break;
    echelle -= 0.05;
  }
  mesure.dispose();

  return AppBar(
    toolbarHeight: max(kToolbarHeight, hauteur + 12),
    title: Text(
      titre,
      maxLines: 2,
      softWrap: true,
      textScaler: TextScaler.linear(echelle),
    ),
    actions: actions,
    bottom: bottom,
  );
}
