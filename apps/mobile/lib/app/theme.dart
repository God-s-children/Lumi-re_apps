import 'package:material_ui/material_ui.dart';

/// Couleur de départ des thèmes.
///
/// Provisoire : un or chaud, pour évoquer la lumière. La couleur de la
/// marque sera fixée par LUM-106 (identité de l'application) ; il suffira
/// alors de changer cette constante.
const Color couleurMarque = Color(0xFFB7791F);

/// Thème clair (LUM-090).
final ThemeData themeClair = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: couleurMarque),
);

/// Thème sombre (LUM-090).
final ThemeData themeSombre = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: couleurMarque,
    brightness: Brightness.dark,
  ),
);
