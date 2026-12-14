import 'package:material_ui/material_ui.dart';

/// Couleur de départ des thèmes.
///
/// Provisoire : un or chaud, pour évoquer la lumière. La couleur de la
/// marque sera fixée par LUM-106 (identité de l'application) ; il suffira
/// alors de changer cette constante.
const Color couleurMarque = Color(0xFFB7791F);

/// Les couleurs d'une bonne réponse. Material 3 n'a pas de couleur de
/// réussite : sans elle, « Juste ! » prenait la couleur de la marque, la
/// même qu'une réponse simplement sélectionnée. L'erreur garde les couleurs
/// `error` du thème.
///
/// Contrastes (WCAG) : [texte] sur [fond] dépasse 8:1, et [bord] sur la
/// surface de l'écran dépasse 3:1, dans les deux thèmes.
@immutable
class CouleursReponse extends ThemeExtension<CouleursReponse> {
  const CouleursReponse({
    required this.fond,
    required this.texte,
    required this.bord,
  });

  /// Fond d'une bonne réponse.
  final Color fond;

  /// Texte et icône sur [fond].
  final Color texte;

  /// Contour d'une bonne réponse.
  final Color bord;

  static const clair = CouleursReponse(
    fond: Color(0xFFDCF3DF),
    texte: Color(0xFF0D3B1E),
    bord: Color(0xFF2E7D32),
  );

  static const sombre = CouleursReponse(
    fond: Color(0xFF1F4A2A),
    texte: Color(0xFFC9F0CF),
    bord: Color(0xFF7FCB8A),
  );

  /// Les couleurs du thème de [context] ; celles du thème clair si le thème
  /// n'en a pas (un test qui monte un `MaterialApp` sans thème, par exemple).
  static CouleursReponse of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<CouleursReponse>() ??
        (theme.brightness == Brightness.dark ? sombre : clair);
  }

  @override
  CouleursReponse copyWith({Color? fond, Color? texte, Color? bord}) =>
      CouleursReponse(
        fond: fond ?? this.fond,
        texte: texte ?? this.texte,
        bord: bord ?? this.bord,
      );

  @override
  CouleursReponse lerp(CouleursReponse? other, double t) {
    if (other == null) return this;
    return CouleursReponse(
      fond: Color.lerp(fond, other.fond, t)!,
      texte: Color.lerp(texte, other.texte, t)!,
      bord: Color.lerp(bord, other.bord, t)!,
    );
  }
}

/// Thème clair (LUM-090).
final ThemeData themeClair = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: couleurMarque),
  extensions: const [CouleursReponse.clair],
);

/// Thème sombre (LUM-090).
final ThemeData themeSombre = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: couleurMarque,
    brightness: Brightness.dark,
  ),
  extensions: const [CouleursReponse.sombre],
);
