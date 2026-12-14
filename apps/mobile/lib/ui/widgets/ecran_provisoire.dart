import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import 'largeur_lisible.dart';

/// Écran provisoire du squelette (LUM-090) : un titre, une phrase qui dit
/// que l'écran viendra plus tard, et des liens vers les écrans suivants.
///
/// Chaque écran réel le remplacera dans son propre ticket.
class EcranProvisoire extends StatelessWidget {
  const EcranProvisoire({
    required this.titre,
    this.liens = const [],
    this.texte,
    this.enTete = const [],
    this.enPlus = const [],
    super.key,
  });

  final String titre;

  /// Texte affiché sous le titre ; par défaut, « Cet écran sera construit… ».
  final String? texte;

  final List<LienProvisoire> liens;

  /// Widgets affichés avant le texte (un bandeau, par exemple).
  final List<Widget> enTete;

  /// Widgets affichés après les liens (un diagnostic, par exemple).
  final List<Widget> enPlus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: const EdgeInsets.all(16) + marges,
          children: [
            ...enTete,
            Text(texte ?? l10n.ecranProvisoire),
            const SizedBox(height: 16),
            for (final lien in liens)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.tonal(
                  onPressed: lien.action,
                  child: Text(lien.libelle),
                ),
              ),
            ...enPlus,
          ],
        ),
      ),
    );
  }
}

/// Un bouton de l'écran provisoire.
class LienProvisoire {
  const LienProvisoire(this.libelle, this.action);

  final String libelle;
  final VoidCallback action;
}
