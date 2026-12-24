import 'package:material_ui/material_ui.dart';

import '../../data/livres_provisoires.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../sync/client_salon.dart';

/// Parties ouvertes à tous, à rejoindre sans code (LUM-161).
class PartiesOuvertes extends StatefulWidget {
  const PartiesOuvertes({
    required this.charger,
    required this.rejoindre,
    super.key,
  });

  final Future<List<PartieOuverte>> Function() charger;

  /// Rend le message à montrer si la partie ne peut pas être rejointe.
  final Future<String?> Function(String code) rejoindre;

  @override
  State<PartiesOuvertes> createState() => _PartiesOuvertesState();
}

class _PartiesOuvertesState extends State<PartiesOuvertes> {
  List<PartieOuverte>? _parties;
  String? _message;
  var _occupe = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    List<PartieOuverte>? parties;
    try {
      parties = await widget.charger();
    } on Object {
      parties = null;
    }
    if (!mounted) return;
    setState(() {
      _parties = parties;
      _occupe = false;
    });
  }

  void _actualiser() {
    setState(() {
      _occupe = true;
      _message = null;
    });
    _charger();
  }

  Future<void> _rejoindre(String code) async {
    setState(() {
      _occupe = true;
      _message = null;
    });
    final message = await widget.rejoindre(code);
    if (!mounted) return;
    if (message == null) {
      setState(() => _occupe = false);
      return;
    }
    // La partie vient sans doute de se remplir : la liste n'est plus à jour.
    setState(() => _message = message);
    await _charger();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textes = Theme.of(context).textTheme;
    final parties = _parties;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(l10n.jouerOuvertes, style: textes.titleMedium),
              ),
            ),
            IconButton(
              onPressed: _occupe ? null : _actualiser,
              icon: const Icon(Icons.refresh),
              tooltip: l10n.jouerActualiser,
            ),
          ],
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(liveRegion: true, child: Text(_message!)),
          ),
        if (parties == null)
          Text(_occupe ? l10n.jouerOuvertesAttente : l10n.jouerOuvertesErreur)
        else if (parties.isEmpty)
          Text(l10n.jouerOuvertesAucune)
        else ...[
          Text(l10n.jouerOuvertesPrenom),
          const SizedBox(height: 8),
          for (final partie in parties)
            Card(
              child: ListTile(
                title: Text(
                  l10n.jouerPartieOuverte(
                    nomsCourtsProvisoires[partie.livre] ?? partie.livre,
                    partie.niveau,
                  ),
                ),
                subtitle: Text(
                  l10n.jouerPlacesPrises(partie.joueurs, partie.places),
                ),
                trailing: TextButton(
                  onPressed: _occupe ? null : () => _rejoindre(partie.code),
                  child: Text(l10n.jouerRejoindre),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
