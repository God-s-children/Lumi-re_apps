import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Des raccourcis clavier valables sur tout un écran (LUM-104), sans rien
/// changer au focus : la touche Tab et les champs de saisie gardent leur
/// comportement.
///
/// [onTouche] rend `true` si elle a servi. Elle ne reçoit que des appuis
/// francs : ni répétition d'une touche tenue, ni combinaison du navigateur
/// (Ctrl+1 change d'onglet), ni touche tapée pendant qu'un dialogue ou un
/// autre écran est ouvert par-dessus.
class RaccourcisClavier extends StatefulWidget {
  const RaccourcisClavier({
    required this.onTouche,
    required this.child,
    super.key,
  });

  final bool Function(KeyDownEvent touche) onTouche;
  final Widget child;

  @override
  State<RaccourcisClavier> createState() => _RaccourcisClavierState();
}

class _RaccourcisClavierState extends State<RaccourcisClavier> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_touche);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_touche);
    super.dispose();
  }

  bool _touche(KeyEvent evenement) {
    if (evenement is! KeyDownEvent || !mounted) return false;
    final clavier = HardwareKeyboard.instance;
    if (clavier.isControlPressed ||
        clavier.isAltPressed ||
        clavier.isMetaPressed) {
      return false;
    }
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    return widget.onTouche(evenement);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Le rang (à partir de 0) de la réponse que désigne [touche], ou `null` :
/// les chiffres 1 à 5, ceux du haut du clavier ou du pavé numérique, et les
/// lettres A à E affichées devant les réponses.
///
/// Les chiffres se lisent à la **place** de la touche : sur un clavier
/// français, la touche 1 écrit « & » sans la touche Majuscule.
int? rangDeReponse(KeyEvent touche) {
  final place = switch (touche.physicalKey) {
    PhysicalKeyboardKey.digit1 || PhysicalKeyboardKey.numpad1 => 0,
    PhysicalKeyboardKey.digit2 || PhysicalKeyboardKey.numpad2 => 1,
    PhysicalKeyboardKey.digit3 || PhysicalKeyboardKey.numpad3 => 2,
    PhysicalKeyboardKey.digit4 || PhysicalKeyboardKey.numpad4 => 3,
    PhysicalKeyboardKey.digit5 || PhysicalKeyboardKey.numpad5 => 4,
    _ => null,
  };
  if (place != null) return place;
  return switch (touche.logicalKey) {
    LogicalKeyboardKey.keyA => 0,
    LogicalKeyboardKey.keyB => 1,
    LogicalKeyboardKey.keyC => 2,
    LogicalKeyboardKey.keyD => 3,
    LogicalKeyboardKey.keyE => 4,
    _ => null,
  };
}

/// Vrai pour Entrée, celle du clavier ou du pavé numérique.
bool estEntree(KeyEvent touche) =>
    touche.logicalKey == LogicalKeyboardKey.enter ||
    touche.logicalKey == LogicalKeyboardKey.numpadEnter;
