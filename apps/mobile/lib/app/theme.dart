import 'package:material_ui/material_ui.dart';

/// L'identité visuelle de Lumière (LUM-106) : « pierre et lampe ».
///
/// Des surfaces presque monochromes, couleur de pierre claire le jour et
/// de pièce éclairée à la lampe la nuit, jamais noires. La seule chaleur
/// vient de la lumière (le miel d'une lampe à huile), qui désigne ce qui
/// compte : l'action principale, la bonne réponse, le niveau en cours. Pas
/// de couleurs vives : la réussite est vert olivier, l'erreur rouge
/// grenade, tous deux éteints.
///
/// Contrastes (WCAG), vérifiés dans les deux thèmes : le texte dépasse
/// 10:1 sur le fond, le texte secondaire 5:1, le texte des boutons 5:1, les
/// contours et la partie remplie des barres 3:1.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.fond,
    required this.surface,
    required this.surfaceBasse,
    required this.encre,
    required this.encreDouce,
    required this.trait,
    required this.contour,
    required this.lampe,
    required this.surLampe,
    required this.lampeTexte,
    required this.lampeVoile,
    required this.olive,
    required this.oliveFond,
    required this.oliveTexte,
    required this.grenade,
    required this.grenadeFond,
    required this.grenadeTexte,
    required this.brume,
    required this.lueur,
  });

  /// Fond des écrans : la pierre.
  final Color fond;

  /// Cartes et surfaces posées sur le fond, un peu plus éclairées.
  final Color surface;

  /// Surfaces en retrait (rail des barres, éléments inactifs).
  final Color surfaceBasse;

  /// Texte principal.
  final Color encre;

  /// Texte secondaire, versets de contexte.
  final Color encreDouce;

  /// Séparateurs et rail des barres de progression.
  final Color trait;

  /// Contours des champs et des boutons secondaires (3:1 au moins).
  final Color contour;

  /// Fond du bouton principal : la flamme.
  final Color lampe;

  /// Texte sur [lampe].
  final Color surLampe;

  /// La lumière en texte, en icône et en barre de progression (4,5:1).
  final Color lampeTexte;

  /// Un voile de lumière : la sélection, le niveau en cours.
  final Color lampeVoile;

  final Color olive;
  final Color oliveFond;
  final Color oliveTexte;
  final Color grenade;
  final Color grenadeFond;
  final Color grenadeTexte;

  /// La brume de la scène d'accueil.
  final Color brume;

  /// La lumière de la scène d'accueil, au plus clair.
  final Color lueur;

  /// Le jour : le papier d'une vieille Bible, avec sa tranche dorée.
  static const jour = Palette(
    fond: Color(0xFFFBF2E8),
    surface: Color(0xFFFFFAF3),
    surfaceBasse: Color(0xFFF0E3D1),
    encre: Color(0xFF38312B),
    encreDouce: Color(0xFF655A4F),
    trait: Color(0xFFE3D3BE),
    contour: Color(0xFF8A7A66),
    lampe: Color(0xFFD29B52),
    surLampe: Color(0xFF2E2721),
    lampeTexte: Color(0xFF7E5420),
    lampeVoile: Color(0xFFF6E4C8),
    olive: Color(0xFF5D7748),
    oliveFond: Color(0xFFE5EBD8),
    oliveTexte: Color(0xFF33452A),
    grenade: Color(0xFFA6463D),
    grenadeFond: Color(0xFFF6E0DA),
    grenadeTexte: Color(0xFF682821),
    brume: Color(0xFFEEE0CB),
    lueur: Color(0xFFFFF6E6),
  );

  /// La nuit : une veillée à la lampe, brun profond mais pas noir.
  static const nuit = Palette(
    fond: Color(0xFF2B2622),
    surface: Color(0xFF36302B),
    surfaceBasse: Color(0xFF231F1C),
    encre: Color(0xFFECE3D7),
    encreDouce: Color(0xFFB9AC9C),
    trait: Color(0xFF564C43),
    contour: Color(0xFF968877),
    lampe: Color(0xFFD9AF6E),
    surLampe: Color(0xFF2B2622),
    lampeTexte: Color(0xFFE3BE84),
    lampeVoile: Color(0xFF4A3D2E),
    olive: Color(0xFF9DB384),
    oliveFond: Color(0xFF36402D),
    oliveTexte: Color(0xFFD3E2C2),
    grenade: Color(0xFFE09B90),
    grenadeFond: Color(0xFF4C2F2A),
    grenadeTexte: Color(0xFFF4D2CB),
    brume: Color(0xFF3A322B),
    lueur: Color(0xFFE9C083),
  );

  /// La palette du thème de [context] ; celle du jour ou de la nuit si le
  /// thème n'en a pas (un test qui monte un `MaterialApp` sans thème).
  static Palette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<Palette>() ??
        (theme.brightness == Brightness.dark ? nuit : jour);
  }

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color m(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      fond: m(fond, other.fond),
      surface: m(surface, other.surface),
      surfaceBasse: m(surfaceBasse, other.surfaceBasse),
      encre: m(encre, other.encre),
      encreDouce: m(encreDouce, other.encreDouce),
      trait: m(trait, other.trait),
      contour: m(contour, other.contour),
      lampe: m(lampe, other.lampe),
      surLampe: m(surLampe, other.surLampe),
      lampeTexte: m(lampeTexte, other.lampeTexte),
      lampeVoile: m(lampeVoile, other.lampeVoile),
      olive: m(olive, other.olive),
      oliveFond: m(oliveFond, other.oliveFond),
      oliveTexte: m(oliveTexte, other.oliveTexte),
      grenade: m(grenade, other.grenade),
      grenadeFond: m(grenadeFond, other.grenadeFond),
      grenadeTexte: m(grenadeTexte, other.grenadeTexte),
      brume: m(brume, other.brume),
      lueur: m(lueur, other.lueur),
    );
  }
}

/// Les couleurs d'une bonne réponse : l'olivier de la [Palette]. Material 3
/// n'a pas de couleur de réussite ; l'erreur garde les couleurs `error` du
/// thème, c'est-à-dire la grenade.
///
/// Contrastes (WCAG) : [texte] sur [fond] dépasse 8:1, et [bord] sur la
/// surface de l'écran dépasse 4,5:1, dans les deux thèmes.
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

  static final clair = CouleursReponse(
    fond: Palette.jour.oliveFond,
    texte: Palette.jour.oliveTexte,
    bord: Palette.jour.olive,
  );

  static final sombre = CouleursReponse(
    fond: Palette.nuit.oliveFond,
    texte: Palette.nuit.oliveTexte,
    bord: Palette.nuit.olive,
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

/// Police de l'interface : Lumiere Sans, c'est-à-dire Andika de SIL
/// International, dessinée pour les lecteurs débutants et les personnes qui
/// lisent difficilement. Chaque lettre se distingue (I, l et 1 ; O et 0),
/// sans le zéro barré des polices « techniques ». Renommée et réduite aux
/// caractères latins, comme sa licence le demande.
const String policeInterface = 'LumiereSans';

/// Police des versets et des titres : Literata, faite pour la lecture
/// longue sur écran.
const String policeLecture = 'Literata';

/// Les styles de lecture des versets, à côté du `TextTheme` de
/// l'interface.
@immutable
class StylesLecture extends ThemeExtension<StylesLecture> {
  const StylesLecture({required this.verset, required this.contexte});

  /// Le verset de la question : le texte à lire en premier.
  final TextStyle verset;

  /// Les versets autour, plus discrets mais lisibles (5:1 au moins).
  final TextStyle contexte;

  factory StylesLecture.pour(Palette p) => StylesLecture(
    verset: TextStyle(
      fontFamily: policeLecture,
      fontSize: 20,
      height: 1.55,
      color: p.encre,
    ),
    contexte: TextStyle(
      fontFamily: policeLecture,
      fontSize: 17,
      height: 1.55,
      color: p.encreDouce,
    ),
  );

  static StylesLecture of(BuildContext context) =>
      Theme.of(context).extension<StylesLecture>() ??
      StylesLecture.pour(Palette.of(context));

  @override
  StylesLecture copyWith({TextStyle? verset, TextStyle? contexte}) =>
      StylesLecture(
        verset: verset ?? this.verset,
        contexte: contexte ?? this.contexte,
      );

  @override
  StylesLecture lerp(StylesLecture? other, double t) {
    if (other == null) return this;
    return StylesLecture(
      verset: TextStyle.lerp(verset, other.verset, t)!,
      contexte: TextStyle.lerp(contexte, other.contexte, t)!,
    );
  }
}

/// Un rayon unique pour les éléments taillés dans la pierre (boutons,
/// cases de réponse, champs) ; les cartes, plus grandes, en ont un peu
/// plus.
const double rayonPierre = 16;
const double rayonCarte = 20;

ThemeData _theme(Palette p, Brightness luminosite) {
  final sombre = luminosite == Brightness.dark;
  final schema = ColorScheme(
    brightness: luminosite,
    primary: p.lampeTexte,
    onPrimary: sombre ? p.surLampe : const Color(0xFFFFF8EE),
    primaryContainer: p.lampeVoile,
    onPrimaryContainer: p.encre,
    secondary: p.encreDouce,
    onSecondary: p.surface,
    secondaryContainer: p.surfaceBasse,
    onSecondaryContainer: p.encre,
    tertiary: p.olive,
    onTertiary: p.surface,
    tertiaryContainer: p.oliveFond,
    onTertiaryContainer: p.oliveTexte,
    error: p.grenade,
    onError: sombre ? p.surLampe : const Color(0xFFFFF8EE),
    errorContainer: p.grenadeFond,
    onErrorContainer: p.grenadeTexte,
    surface: p.fond,
    onSurface: p.encre,
    onSurfaceVariant: p.encreDouce,
    surfaceContainerLowest: sombre
        ? const Color(0xFF26221E)
        : const Color(0xFFFBF8F4),
    surfaceContainerLow: p.surface,
    surfaceContainer: sombre
        ? const Color(0xFF3A332D)
        : const Color(0xFFF1ECE5),
    surfaceContainerHigh: sombre
        ? const Color(0xFF3F3832)
        : const Color(0xFFE8E1D8),
    surfaceContainerHighest: p.surfaceBasse,
    outline: p.contour,
    outlineVariant: p.trait,
    inverseSurface: p.encre,
    onInverseSurface: p.fond,
    inversePrimary: p.lampe,
    shadow: const Color(0xFF2A1C0E),
    scrim: const Color(0xFF1C1612),
    surfaceTint: Colors.transparent,
  );

  final base = ThemeData(
    colorScheme: schema,
    brightness: luminosite,
    fontFamily: policeInterface,
  ).textTheme;
  TextStyle? lecture(TextStyle? s, {FontWeight poids = FontWeight.w500}) =>
      s?.copyWith(fontFamily: policeLecture, fontWeight: poids, color: p.encre);
  final texte = base.copyWith(
    displaySmall: lecture(base.displaySmall),
    headlineLarge: lecture(base.headlineLarge),
    headlineMedium: lecture(base.headlineMedium),
    headlineSmall: lecture(base.headlineSmall),
    titleLarge: lecture(base.titleLarge),
    // L'interface en 16 à 18 px : lisible sans lunettes.
    titleMedium: base.titleMedium?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 18, height: 1.45),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 16, height: 1.45),
    bodySmall: base.bodySmall?.copyWith(fontSize: 14, color: p.encreDouce),
    labelLarge: base.labelLarge?.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w700,
    ),
  );

  const formePierre = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(rayonPierre)),
  );
  const tailleBouton = WidgetStatePropertyAll(Size(64, 52));
  const margeBouton = WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  );

  return ThemeData(
    colorScheme: schema,
    brightness: luminosite,
    fontFamily: policeInterface,
    textTheme: texte,
    scaffoldBackgroundColor: p.fond,
    canvasColor: p.fond,
    dividerColor: p.trait,
    splashFactory: InkRipple.splashFactory,
    extensions: [
      p,
      sombre ? CouleursReponse.sombre : CouleursReponse.clair,
      StylesLecture.pour(p),
    ],
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.fond,
      foregroundColor: p.encre,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: texte.titleLarge?.copyWith(fontSize: 22),
    ),
    // Le bouton principal est la flamme : un fond miel, un texte sombre,
    // et une lueur chaude au lieu d'une ombre grise.
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: tailleBouton,
        padding: margeBouton,
        shape: const WidgetStatePropertyAll(formePierre),
        textStyle: WidgetStatePropertyAll(texte.labelLarge),
        backgroundColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.disabled) ? p.surfaceBasse : p.lampe,
        ),
        // Désactivé, le texte reste lisible (5:1) : on comprend ce qui manque.
        foregroundColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.disabled) ? p.encreDouce : p.surLampe,
        ),
        overlayColor: WidgetStatePropertyAll(p.surLampe.withValues(alpha: .08)),
        elevation: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.disabled)
              ? 0
              : e.contains(WidgetState.pressed)
              ? 1
              : 4,
        ),
        shadowColor: WidgetStatePropertyAll(
          p.lampe.withValues(alpha: sombre ? .35 : .55),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: tailleBouton,
        padding: margeBouton,
        shape: const WidgetStatePropertyAll(formePierre),
        textStyle: WidgetStatePropertyAll(texte.labelLarge),
        foregroundColor: WidgetStatePropertyAll(p.encre),
        side: WidgetStatePropertyAll(BorderSide(color: p.contour)),
        overlayColor: WidgetStatePropertyAll(p.lampe.withValues(alpha: .12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        shape: const WidgetStatePropertyAll(formePierre),
        textStyle: WidgetStatePropertyAll(texte.labelLarge),
        foregroundColor: WidgetStatePropertyAll(p.lampeTexte),
        overlayColor: WidgetStatePropertyAll(p.lampe.withValues(alpha: .12)),
      ),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(rayonCarte)),
        side: BorderSide(color: p.trait.withValues(alpha: sombre ? .7 : .8)),
      ),
    ),
    // Le rail se voit sur le fond, et la partie remplie sur le rail (3:1).
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.lampeTexte,
      linearTrackColor: p.trait,
      linearMinHeight: 6,
      borderRadius: const BorderRadius.all(Radius.circular(3)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.lampeVoile,
      side: BorderSide.none,
      labelStyle: texte.bodyMedium?.copyWith(color: p.encre),
      iconTheme: IconThemeData(color: p.lampeTexte, size: 18),
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
      titleTextStyle: texte.headlineSmall,
      contentTextStyle: texte.bodyLarge?.copyWith(color: p.encre),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: texte.bodyLarge?.copyWith(color: p.encre),
      subtitleTextStyle: texte.bodyMedium?.copyWith(color: p.encreDouce),
      iconColor: p.encreDouce,
      shape: formePierre,
    ),
    dividerTheme: DividerThemeData(color: p.trait, space: 32),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: sombre ? const Color(0xFF26221E) : const Color(0xFFFBF8F4),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(rayonPierre)),
        borderSide: BorderSide(color: p.contour),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(rayonPierre)),
        borderSide: BorderSide(color: p.contour),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(rayonPierre)),
        borderSide: BorderSide(color: p.lampeTexte, width: 2),
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (e) => e.contains(WidgetState.selected) ? p.lampeTexte : p.contour,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.encre,
      contentTextStyle: texte.bodyMedium?.copyWith(color: p.fond),
      behavior: SnackBarBehavior.floating,
      shape: formePierre,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: p.encre,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      textStyle: texte.bodySmall?.copyWith(color: p.fond),
    ),
  );
}

/// Thème clair : le jour (LUM-090, LUM-106).
final ThemeData themeClair = _theme(Palette.jour, Brightness.light);

/// Thème sombre : la nuit (LUM-090, LUM-106).
final ThemeData themeSombre = _theme(Palette.nuit, Brightness.dark);
