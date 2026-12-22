import 'package:material_ui/material_ui.dart';

import 'largeur_lisible.dart';
import 'titre_barre.dart';

/// Écran simple (LUM-090) : un titre, une phrase et des liens. Il ne sert
/// plus qu'à la page introuvable.
class EcranProvisoire extends StatelessWidget {
  const EcranProvisoire({
    required this.titre,
    required this.texte,
    this.liens = const [],
    this.enTete = const [],
    this.enPlus = const [],
    super.key,
  });

  final String titre;

  /// Texte affiché sous le titre.
  final String texte;

  final List<LienProvisoire> liens;

  /// Widgets affichés avant le texte (un bandeau, par exemple).
  final List<Widget> enTete;

  /// Widgets affichés après les liens (un diagnostic, par exemple).
  final List<Widget> enPlus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TitreBarre(titre)),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: const EdgeInsets.all(16) + marges,
          children: [
            ...enTete,
            Text(texte),
            const SizedBox(height: 16),
            for (final lien in liens)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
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
