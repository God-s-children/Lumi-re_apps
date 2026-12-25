import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// Le temps qu'il reste pour répondre (LUM-169), compté depuis l'arrivée du
/// message du serveur. Donner une clé par message : le compte repart alors
/// de la nouvelle durée.
class TempsRestant extends StatefulWidget {
  const TempsRestant({required this.duree, super.key});

  final Duration duree;

  @override
  State<TempsRestant> createState() => _TempsRestantState();
}

class _TempsRestantState extends State<TempsRestant> {
  static const _pas = Duration(milliseconds: 250);
  late final Timer _horloge;
  late int _secondes = _reste(0);

  @override
  void initState() {
    super.initState();
    // `tick` compte aussi les tours manqués : le temps reste juste si
    // l'appareil a pris du retard.
    _horloge = Timer.periodic(_pas, (horloge) {
      final secondes = _reste(horloge.tick);
      if (secondes != _secondes) setState(() => _secondes = secondes);
      if (secondes == 0) horloge.cancel();
    });
  }

  int _reste(int tours) {
    final ms = (widget.duree - _pas * tours).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  @override
  void dispose() {
    _horloge.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(
      _secondes == 0
          ? l10n.partieTempsEcoule
          : l10n.partieTempsRestant(_secondes),
      semanticsLabel: _secondes == 0
          ? null
          : l10n.partieTempsRestantLu(_secondes),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}
