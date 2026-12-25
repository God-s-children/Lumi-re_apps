import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../partie/voix.dart';

/// « Maintenir pour parler » (LUM-154) : au doigt, à la souris, ou avec
/// Espace et Entrée. Un lecteur d'écran, qui ne peut pas maintenir, touche
/// une fois pour parler et une fois pour couper.
class BoutonParler extends StatefulWidget {
  const BoutonParler({required this.voix, super.key});

  final VoixPartie voix;

  @override
  State<BoutonParler> createState() => _BoutonParlerState();
}

class _BoutonParlerState extends State<BoutonParler> {
  /// Le toucher en cours a déjà ouvert et coupé le micro.
  var _auDoigt = false;

  void _lever() {
    widget.voix.relacher();
    // « onPressed » arrive juste après, dans le même geste.
    Timer.run(() => _auDoigt = false);
  }

  void _toucher() {
    if (_auDoigt) return;
    widget.voix.etat == EtatVoix.repos
        ? widget.voix.appuyer()
        : widget.voix.relacher();
  }

  KeyEventResult _touche(FocusNode _, KeyEvent evenement) {
    if (evenement.logicalKey != LogicalKeyboardKey.space &&
        evenement.logicalKey != LogicalKeyboardKey.enter) {
      return KeyEventResult.ignored;
    }
    if (evenement is KeyDownEvent) widget.voix.appuyer();
    if (evenement is KeyUpEvent) widget.voix.relacher();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final couleurs = Theme.of(context).colorScheme;
    final etat = widget.voix.etat;
    final actif = etat == EtatVoix.connexion || etat == EtatVoix.parle;
    final icone = Icon(etat == EtatVoix.parle ? Icons.mic : Icons.mic_none);
    final texte = Text(switch (etat) {
      EtatVoix.connexion => l10n.voixConnexion,
      EtatVoix.parle => l10n.voixParle,
      _ => l10n.voixParler,
    }, textAlign: TextAlign.center);
    return Listener(
      onPointerDown: (_) {
        _auDoigt = true;
        widget.voix.appuyer();
      },
      onPointerUp: (_) => _lever(),
      onPointerCancel: (_) => _lever(),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _touche,
        // Le focus parti, la touche relâchée n'arriverait plus ici.
        onFocusChange: (dedans) {
          if (!dedans && !_auDoigt) widget.voix.relacher();
        },
        // Un seul bouton, qui change d'aspect : remplacé, il perdrait le
        // focus en plein appui.
        child: OutlinedButton.icon(
          onPressed: _toucher,
          style: actif
              ? OutlinedButton.styleFrom(
                  backgroundColor: couleurs.primary,
                  foregroundColor: couleurs.onPrimary,
                )
              : null,
          icon: icone,
          label: texte,
        ),
      ),
    );
  }
}
