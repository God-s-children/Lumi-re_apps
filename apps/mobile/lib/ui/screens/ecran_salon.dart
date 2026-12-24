import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/livres_provisoires.dart';
import '../../l10n/gen/app_localizations.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/titre_barre.dart';

/// Entrée du jeu à plusieurs (LUM-151).
class EcranJouerEnsemble extends StatelessWidget {
  const EcranJouerEnsemble({
    required this.connecte,
    required this.onCompte,
    required this.onCreer,
    required this.onRejoindre,
    this.invitations,
    super.key,
  });

  final bool connecte;
  final VoidCallback onCompte;
  final VoidCallback onCreer;
  final VoidCallback onRejoindre;

  /// Invitations de camarades, montrées une fois connecté (LUM-155).
  final Widget? invitations;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: barreTitre(context, l10n.jouerEnsemble),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: marges.add(const EdgeInsets.all(16)),
          children: [
            if (!connecte) ...[
              Text(l10n.jouerSansCompte),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onCompte,
                child: Text(l10n.jouerVersCompte),
              ),
            ] else ...[
              ?invitations,
              FilledButton(onPressed: onCreer, child: Text(l10n.jouerCreer)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onRejoindre,
                child: Text(l10n.jouerRejoindre),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Choix du livre, du niveau et des places.
class EcranCreerPartie extends StatefulWidget {
  const EcranCreerPartie({
    required this.onCreer,
    this.erreur,
    this.occupe = false,
    super.key,
  });

  final void Function(String livre, int niveau, int places) onCreer;
  final String? erreur;
  final bool occupe;

  @override
  State<EcranCreerPartie> createState() => _EcranCreerPartieState();
}

class _EcranCreerPartieState extends State<EcranCreerPartie> {
  String _livre = 'Mark';
  int _niveau = 1;
  int _places = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: barreTitre(context, l10n.jouerCreer),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: marges.add(const EdgeInsets.all(16)),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _livre,
              decoration: InputDecoration(labelText: l10n.jouerLivre),
              items: [
                for (final entree in nomsCourtsProvisoires.entries)
                  DropdownMenuItem(
                    value: entree.key,
                    child: Text(entree.value),
                  ),
              ],
              onChanged: (valeur) {
                if (valeur != null) setState(() => _livre = valeur);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _niveau,
              decoration: InputDecoration(labelText: l10n.jouerNiveau),
              items: [
                for (var n = 1; n <= 10; n++)
                  DropdownMenuItem(value: n, child: Text('$n')),
              ],
              onChanged: (valeur) {
                if (valeur != null) setState(() => _niveau = valeur);
              },
            ),
            const SizedBox(height: 12),
            Text(l10n.jouerPlaces),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 2, label: Text('2')),
                ButtonSegment(value: 3, label: Text('3')),
                ButtonSegment(value: 4, label: Text('4')),
              ],
              selected: {_places},
              onSelectionChanged: (choix) =>
                  setState(() => _places = choix.single),
            ),
            if (widget.erreur != null) ...[
              const SizedBox(height: 12),
              Text(widget.erreur!),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: widget.occupe
                  ? null
                  : () => widget.onCreer(_livre, _niveau, _places),
              child: Text(l10n.jouerCreerBouton),
            ),
          ],
        ),
      ),
    );
  }
}

/// Saisie du code.
class EcranRejoindrePartie extends StatefulWidget {
  const EcranRejoindrePartie({
    required this.onRejoindre,
    this.erreur,
    this.occupe = false,
    super.key,
  });

  final void Function(String code) onRejoindre;
  final String? erreur;
  final bool occupe;

  @override
  State<EcranRejoindrePartie> createState() => _EcranRejoindrePartieState();
}

class _EcranRejoindrePartieState extends State<EcranRejoindrePartie> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: barreTitre(context, l10n.jouerRejoindre),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: marges.add(const EdgeInsets.all(16)),
          children: [
            TextField(
              controller: _code,
              maxLength: 6,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                TextInputFormatter.withFunction((ancien, nouveau) {
                  return nouveau.copyWith(text: nouveau.text.toUpperCase());
                }),
              ],
              decoration: InputDecoration(labelText: l10n.jouerCodeChamp),
            ),
            if (widget.erreur != null) Text(widget.erreur!),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: widget.occupe
                  ? null
                  : () => widget.onRejoindre(_code.text),
              child: Text(l10n.jouerRejoindre),
            ),
          ],
        ),
      ),
    );
  }
}

/// Attente dans la salle.
class EcranAttentePartie extends StatelessWidget {
  const EcranAttentePartie({
    required this.code,
    required this.presents,
    required this.attendus,
    required this.hote,
    required this.onCopier,
    required this.onAnnuler,
    required this.onCommencer,
    this.annulee = false,
    this.ouverte = true,
    this.erreur,
    this.suite,
    super.key,
  });

  final String code;
  final List<String> presents;
  final int attendus;
  final bool hote;
  final bool annulee;
  final bool ouverte;
  final String? erreur;
  final VoidCallback onCopier;
  final VoidCallback onAnnuler;
  final VoidCallback onCommencer;

  /// Sous les boutons, tant que la salle attend (LUM-155).
  final Widget? suite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: barreTitre(context, l10n.jouerEnsemble),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: marges.add(const EdgeInsets.all(16)),
          children: [
            if (annulee)
              Text(l10n.jouerAnnulee)
            else ...[
              Text(l10n.jouerCode),
              Text(
                code,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              TextButton(onPressed: onCopier, child: Text(l10n.jouerCopier)),
              const SizedBox(height: 12),
              Text(l10n.jouerPresents),
              for (final nom in presents) Text(nom),
              const SizedBox(height: 8),
              Text(l10n.jouerAttendus(attendus < 0 ? 0 : attendus)),
              if (erreur != null) ...[
                const SizedBox(height: 12),
                Text(erreur!),
              ],
              if (ouverte) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: onAnnuler,
                  child: Text(hote ? l10n.jouerAnnuler : l10n.jouerQuitter),
                ),
                if (hote && presents.length >= 2 && attendus > 0)
                  FilledButton(
                    onPressed: onCommencer,
                    child: Text(l10n.jouerCommencer),
                  ),
                if (suite != null) ...[const SizedBox(height: 24), suite!],
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Copie le code dans le presse-papiers.
Future<void> copierCode(String code) =>
    Clipboard.setData(ClipboardData(text: code));
