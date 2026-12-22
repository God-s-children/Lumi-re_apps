import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../widgets/titre_barre.dart';

/// Écran Compte (LUM-146, LUM-147). Les actions sont fournies par l'appelant
/// pour que chaque parcours se teste sans serveur.
class EcranCompte extends StatelessWidget {
  const EcranCompte({
    super.key,
    this.connecte = false,
    this.autreCompte = false,
    this.reponsesAjoutees,
    this.indicateur,
    this.connexionConfiguree = false,
    this.onConnexion,
    this.onDeconnexion,
    this.onEffacerPuisConnecter,
    this.onExporter,
    this.onSupprimer,
    this.suite,
  });

  final bool connecte;
  final bool autreCompte;
  final int? reponsesAjoutees;
  final String? indicateur;
  final bool connexionConfiguree;
  final VoidCallback? onConnexion;
  final void Function(bool garder)? onDeconnexion;
  final VoidCallback? onEffacerPuisConnecter;
  final VoidCallback? onExporter;
  final VoidCallback? onSupprimer;

  /// Camarades et demandes, sous le compte (LUM-155).
  final Widget? suite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: TitreBarre(l10n.compteTitre)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(indicateur ?? l10n.compteIndicateurNonConnecte),
          const SizedBox(height: 12),
          Text(l10n.compteExplication),
          const SizedBox(height: 16),
          if (!connecte && !autreCompte) ...[
            FilledButton(
              onPressed: () {
                if (!connexionConfiguree) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.compteNonConfigure)),
                  );
                  return;
                }
                onConnexion?.call();
              },
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
              ),
              child: Text(l10n.compteConnexion),
            ),
          ],
          if (reponsesAjoutees != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l10n.compteFusion(reponsesAjoutees!)),
            ),
          if (autreCompte) ...[
            Text(l10n.compteAutre),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _confirmerEffacement(context),
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
              ),
              child: Text(l10n.compteEffacer),
            ),
          ],
          if (connecte) ...[
            FilledButton(
              onPressed: onExporter,
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
              ),
              child: Text(l10n.compteExporter),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _confirmerSuppression(context),
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
              ),
              child: Text(l10n.compteSupprimer),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _confirmerDeconnexion(context),
              child: Text(l10n.compteDeconnexion),
            ),
          ],
          const SizedBox(height: 16),
          Text(l10n.aProposConfidentialite, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l10n.aProposConfidentialiteTexte),
          if (suite != null) ...[const SizedBox(height: 24), suite!],
        ],
      ),
    );
  }

  Future<void> _confirmerDeconnexion(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final garder = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.compteGarderQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.compteOublier),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.compteGarder),
          ),
        ],
      ),
    );
    if (garder != null) onDeconnexion?.call(garder);
  }

  Future<void> _confirmerEffacement(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final premiere = await _ouiNon(context, l10n.compteAutre);
    if (!premiere || !context.mounted) return;
    final seconde = await _ouiNon(context, l10n.compteEffacer);
    if (seconde) onEffacerPuisConnecter?.call();
  }

  Future<void> _confirmerSuppression(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final premiere = await _ouiNon(context, l10n.compteSupprimer1);
    if (!premiere || !context.mounted) return;
    final seconde = await _ouiNon(context, l10n.compteSupprimer2);
    if (seconde) onSupprimer?.call();
  }

  Future<bool> _ouiNon(BuildContext context, String message) async {
    final l10n = AppLocalizations.of(context);
    final reponse = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.compteAnnuler),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.compteContinuer),
          ),
        ],
      ),
    );
    return reponse ?? false;
  }
}
