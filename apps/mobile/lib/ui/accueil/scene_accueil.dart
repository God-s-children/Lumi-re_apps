import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../providers/apparence.dart';

/// La scène de l'accueil : une Bible ouverte sur une pierre, au soleil
/// couchant, au bord d'un pré traversé par un ruisseau. Une photo à
/// laquelle sa carte de profondeur donne du relief (`shaders/accueil.frag`) :
/// la caméra flotte doucement, les nuages passent, l'eau scintille. Une
/// brise passe dans l'arbre, court sur le pré et plie les herbes derrière la
/// pierre (modélisées dans Blender) ; du pollen flotte dans la lumière.
/// La nuit, la même scène à l'heure bleue, avec des lucioles.
///
/// - Elle s'allume en deux secondes, depuis la couleur du papier.
/// - Sur un ordinateur, la caméra suit un peu la souris.
/// - [voyage], de 0 à 1 : la caméra plonge dans la page de droite, qui
///   devient la couleur du fond ([Palette.fond]) ; l'écran suivant, posé
///   sur ce fond, continue sans couture.
/// - Elle reste une image fixe quand l'appareil demande de réduire les
///   animations, et dans les tests ([mouvementContinuProvider]).
/// - 30 images par seconde au repos (60 pendant le voyage), rien quand
///   elle n'est pas visible (une autre page la couvre).
/// - Si le shader ne se charge pas, la photo seule la remplace.
///
/// [child] est posé par-dessus ; la souris est suivie sur toute la surface.
/// Purement décorative : les lecteurs d'écran l'ignorent.
class SceneAccueil extends ConsumerStatefulWidget {
  const SceneAccueil({this.voyage, this.child, super.key});

  final ValueListenable<double>? voyage;
  final Widget? child;

  /// La photo (adoucie) et ses données : profondeur, eau et papier, vent,
  /// et la profondeur sur 16 bits du plongeon (voir
  /// `tool/scene_accueil/README.md`).
  static const image = 'assets/images/accueil/scene.jpg';
  static const donnees = 'assets/images/accueil/donnees.png';
  static const relief = 'assets/images/accueil/relief.png';

  /// Les trois rangs d'herbes derrière la pierre, que le vent plie.
  static const herbes = 'assets/images/accueil/herbes.webp';

  /// Sur un écran en hauteur, la part de l'écran que prend la photo : le
  /// reste, en bas, est le papier où se posent les boutons.
  static const partImagePortrait = 0.74;

  @override
  ConsumerState<SceneAccueil> createState() => _SceneAccueilState();
}

/// Ce que le shader reçoit : le programme et les quatre images, chargés une
/// fois pour toute l'application.
class _Ressources {
  _Ressources(
    this.programme,
    this.image,
    this.donnees,
    this.relief,
    this.herbes,
  );

  final ui.FragmentProgram programme;
  final ui.Image image;
  final ui.Image donnees;
  final ui.Image relief;
  final ui.Image herbes;

  static Future<_Ressources>? _chargement;

  static Future<_Ressources> charger() => _chargement ??= () async {
    final programme = await ui.FragmentProgram.fromAsset(
      'shaders/accueil.frag',
    );
    final images = await Future.wait([
      _decoder(SceneAccueil.image),
      _decoder(SceneAccueil.donnees),
      _decoder(SceneAccueil.relief),
      _decoder(SceneAccueil.herbes),
    ]);
    return _Ressources(
      programme,
      images[0],
      images[1],
      images[2],
      images[3],
    );
  }();

  static Future<ui.Image> _decoder(String chemin) async {
    final octets = await rootBundle.load(chemin);
    final codec = await ui.instantiateImageCodec(octets.buffer.asUint8List());
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    return image;
  }
}

class _SceneAccueilState extends ConsumerState<SceneAccueil>
    with SingleTickerProviderStateMixin {
  _Ressources? _ressources;
  ui.FragmentShader? _shader;
  bool _echec = false;

  late final Ticker _horloge = createTicker(_battement);
  bool _anime = false;

  /// Le temps de la scène et son allumage, lus par le peintre.
  final _etat = ValueNotifier(_EtatScene.fixe);
  final _pointeur = ValueNotifier(Offset.zero);
  Offset _cible = Offset.zero;
  Duration _dernier = Duration.zero;

  /// L'instant fixe montré quand rien ne bouge : nuages et grains posés.
  static const _instantFixe = 12.0;

  /// Durée de l'allumage, à l'ouverture.
  static const _allumage = 2.2;

  @override
  void initState() {
    super.initState();
    _Ressources.charger().then(
      (ressources) {
        if (!mounted) return;
        setState(() {
          _ressources = ressources;
          _shader = ressources.programme.fragmentShader();
        });
        _mettreEnRoute();
      },
      onError: (Object e) {
        // La photo seule reste affichée.
        debugPrint("Scène d'accueil sans shader : $e");
        if (mounted) setState(() => _echec = true);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _anime =
        ref.read(mouvementContinuProvider) &&
        !MediaQuery.disableAnimationsOf(context);
    _mettreEnRoute();
  }

  void _mettreEnRoute() {
    if (_shader == null) return;
    if (_anime && !_horloge.isActive) {
      _etat.value = const _EtatScene(temps: 0, allumage: 0);
      _dernier = Duration.zero;
      _horloge.start();
    } else if (!_anime && _horloge.isActive) {
      _horloge.stop();
      _etat.value = _EtatScene.fixe;
    }
  }

  void _battement(Duration ecoule) {
    // 30 images par seconde suffisent au repos ; pendant le voyage, la
    // caméra avance vite, 60 la gardent fluide.
    final voyage = widget.voyage?.value ?? 0;
    final pas = voyage > 0 && voyage < 1
        ? const Duration(milliseconds: 15)
        : const Duration(milliseconds: 32);
    if (ecoule - _dernier < pas) return;
    _dernier = ecoule;
    final t = ecoule.inMicroseconds / 1e6;
    _pointeur.value = Offset.lerp(_pointeur.value, _cible, 0.05)!;
    _etat.value = _EtatScene(
      temps: _instantFixe + t,
      allumage: (t / _allumage).clamp(0.0, 1.0),
    );
  }

  @override
  void dispose() {
    _horloge.dispose();
    _etat.dispose();
    _pointeur.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final shader = _shader;
    final ressources = _ressources;
    final Widget scene;
    if (shader != null && ressources != null) {
      scene = CustomPaint(
        size: Size.infinite,
        painter: _PeintreScene(
          etat: _etat,
          pointeur: _pointeur,
          voyage: widget.voyage,
          shader: shader,
          ressources: ressources,
          palette: palette,
          pixels: MediaQuery.devicePixelRatioOf(context),
        ),
      );
    } else if (_echec) {
      scene = _Secours(palette: palette, voyage: widget.voyage);
    } else {
      // Pendant le chargement : le papier, d'où la scène s'allumera.
      scene = ColoredBox(color: palette.fond);
    }
    return MouseRegion(
      opaque: false,
      onHover: (e) {
        final taille = context.size;
        if (taille == null || taille.isEmpty) return;
        _cible = Offset(
          e.localPosition.dx / taille.width * 2 - 1,
          e.localPosition.dy / taille.height * 2 - 1,
        );
      },
      onExit: (_) => _cible = Offset.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(child: RepaintBoundary(child: scene)),
          ?widget.child,
        ],
      ),
    );
  }
}

@immutable
class _EtatScene {
  const _EtatScene({required this.temps, required this.allumage});

  static const fixe = _EtatScene(
    temps: _SceneAccueilState._instantFixe,
    allumage: 1,
  );

  final double temps;
  final double allumage;
}

/// Le cadrage de la photo pour un écran : voir `uCadrage` et `uFondu` dans
/// le shader.
@immutable
class _Cadrage {
  const _Cadrage(this.ancrage, this.largeurMin, this.fondu);

  factory _Cadrage.pour(Size taille) {
    final format = taille.width / taille.height;
    if (format < 1) {
      // En hauteur : on garde le livre et le soleil (un peu à droite du
      // milieu), la photo prend le haut de l'écran et se fond en bas dans
      // le papier.
      return _Cadrage(
        const Offset(0.56, 0.22),
        format / (1.5 * SceneAccueil.partImagePortrait),
        0.86,
      );
    }
    // En largeur : tout le paysage, un peu plus de ciel que de pierre.
    return const _Cadrage(Offset(0.5, 0.45), 0, 2);
  }

  final Offset ancrage;
  final double largeurMin;
  final double fondu;
}

class _PeintreScene extends CustomPainter {
  _PeintreScene({
    required this.etat,
    required this.pointeur,
    required this.voyage,
    required this.shader,
    required this.ressources,
    required this.palette,
    required this.pixels,
  }) : super(repaint: Listenable.merge([etat, pointeur, ?voyage]));

  final ValueListenable<_EtatScene> etat;
  final ValueListenable<Offset> pointeur;
  final ValueListenable<double>? voyage;
  final ui.FragmentShader shader;
  final _Ressources ressources;
  final Palette palette;

  /// Pixels physiques par pixel logique.
  final double pixels;

  /// La marge que la parallaxe peut découvrir, de chaque côté.
  static const _marge = 0.03;

  /// La largeur de la photo d'origine, en pixels.
  static const _largeurPhoto = 1536.0;

  /// La part de la résolution de l'écran à laquelle calculer la scène.
  ///
  /// Au-delà d'un pixel calculé par pixel de la photo, on ne gagne aucun
  /// détail : sur un téléphone, l'écran a souvent deux fois plus de pixels
  /// que la partie visible de la photo. La scène se calcule alors en plus
  /// petit, puis s'agrandit : trois à quatre fois moins de calcul, pour la
  /// batterie, sans perte visible.
  double _echelleRendu(Size taille, _Cadrage cadrage) {
    final format = taille.width / taille.height;
    var visible = format > 1.5 ? 1.0 : format / 1.5;
    if (visible < cadrage.largeurMin) visible = cadrage.largeurMin;
    final pixelsPhoto = visible * (1 - _marge) * _largeurPhoto * 1.1;
    return (pixelsPhoto / (taille.width * pixels)).clamp(0.5, 1.0);
  }

  /// 0 le jour, 1 la nuit, et entre les deux pendant que le thème change :
  /// lu sur la clarté du fond.
  double get _nuit {
    final jour = Palette.jour.fond.computeLuminance();
    final nuit = Palette.nuit.fond.computeLuminance();
    return ((jour - palette.fond.computeLuminance()) / (jour - nuit)).clamp(
      0.0,
      1.0,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cadrage = _Cadrage.pour(size);
    final echelle = _echelleRendu(size, cadrage);
    if (echelle > 0.9) {
      _peindre(canvas, size, cadrage);
      return;
    }
    final rendu = Size(
      (size.width * pixels * echelle).ceilToDouble(),
      (size.height * pixels * echelle).ceilToDouble(),
    );
    final enregistreur = ui.PictureRecorder();
    _peindre(Canvas(enregistreur), rendu, cadrage);
    final dessin = enregistreur.endRecording();
    final image = dessin.toImageSync(rendu.width.toInt(), rendu.height.toInt());
    dessin.dispose();
    canvas.drawImageRect(
      image,
      Offset.zero & rendu,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
    // Le dessin garde sa propre référence à l'image.
    image.dispose();
  }

  void _peindre(Canvas canvas, Size size, _Cadrage cadrage) {
    final e = etat.value;
    var i = 0;
    void f(double v) => shader.setFloat(i++, v);
    f(size.width);
    f(size.height);
    f(e.temps);
    f(e.allumage);
    f((voyage?.value ?? 0).clamp(0.0, 1.0));
    f(_nuit);
    f(pointeur.value.dx);
    f(pointeur.value.dy);
    f(cadrage.ancrage.dx);
    f(cadrage.ancrage.dy);
    f(cadrage.largeurMin);
    f(_marge);
    f(cadrage.fondu);
    f(palette.fond.r);
    f(palette.fond.g);
    f(palette.fond.b);
    shader
      ..setImageSampler(0, ressources.image, filterQuality: FilterQuality.low)
      ..setImageSampler(1, ressources.donnees, filterQuality: FilterQuality.low)
      // Interpolée (bilinéaire) sans mipmaps : le shader relit la
      // profondeur sur ses deux octets (voir `profondeur`).
      ..setImageSampler(2, ressources.relief, filterQuality: FilterQuality.low)
      ..setImageSampler(3, ressources.herbes, filterQuality: FilterQuality.low);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_PeintreScene ancien) =>
      ancien.shader != shader ||
      ancien.palette != palette ||
      ancien.voyage != voyage ||
      ancien.pixels != pixels;
}

/// Sans shader : la photo, cadrée comme la scène, qui se fond dans le
/// papier ; pendant le voyage, le papier la recouvre.
class _Secours extends StatelessWidget {
  const _Secours({required this.palette, this.voyage});

  final Palette palette;
  final ValueListenable<double>? voyage;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, contraintes) {
        final portrait = contraintes.maxWidth < contraintes.maxHeight;
        final photo = Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.fond),
            if (portrait)
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height:
                      contraintes.maxHeight * SceneAccueil.partImagePortrait,
                  width: double.infinity,
                  child: Image.asset(
                    SceneAccueil.image,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.12, 0),
                  ),
                ),
              )
            else
              Image.asset(SceneAccueil.image, fit: BoxFit.cover),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: portrait ? const [0, 0.45, 0.7] : const [0, 0.6, 1],
                  colors: [
                    palette.fond.withValues(alpha: 0),
                    palette.fond.withValues(alpha: 0),
                    palette.fond,
                  ],
                ),
              ),
            ),
          ],
        );
        final v = voyage;
        if (v == null) return photo;
        return ValueListenableBuilder(
          valueListenable: v,
          builder: (context, valeur, photo) => Stack(
            fit: StackFit.expand,
            children: [
              photo!,
              Opacity(
                opacity: valeur.clamp(0.0, 1.0),
                child: ColoredBox(color: palette.fond),
              ),
            ],
          ),
          child: photo,
        );
      },
    );
  }
}
