import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/livres_provisoires.dart';
import '../../l10n/gen/app_localizations.dart';
import '../partie/discussion.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/titre_barre.dart';

/// Entrée du jeu à plusieurs (LUM-151).
class EcranJouerEnsemble extends StatelessWidget {
  const EcranJouerEnsemble({
    required this.connecte,
    required this.onCompte,
    required this.onCreer,
    required this.onRejoindre,
    this.ouvertes,
    this.invitations,
    super.key,
  });

  final bool connecte;
  final VoidCallback onCompte;
  final VoidCallback onCreer;
  final VoidCallback onRejoindre;

  /// Liste des parties ouvertes à tous, montrée une fois connecté.
  final Widget? ouvertes;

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
            Text(l10n.jouerIntro),
            const SizedBox(height: 16),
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
                child: Text(l10n.jouerEntrerCode),
              ),
              if (ouvertes != null) ...[const SizedBox(height: 24), ouvertes!],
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

  final void Function(String livre, int niveau, int places, bool libre) onCreer;
  final String? erreur;
  final bool occupe;

  @override
  State<EcranCreerPartie> createState() => _EcranCreerPartieState();
}

class _EcranCreerPartieState extends State<EcranCreerPartie> {
  String _livre = 'Mark';
  int _niveau = 1;
  int _places = 2;
  bool _libre = false;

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
            const SizedBox(height: 8),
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
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.jouerLibre),
              subtitle: Text(_libre ? l10n.jouerLibreOui : l10n.jouerLibreNon),
              value: _libre,
              onChanged: (valeur) => setState(() => _libre = valeur),
            ),
            if (widget.erreur != null) ...[
              const SizedBox(height: 12),
              Text(widget.erreur!),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: widget.occupe
                  ? null
                  : () => widget.onCreer(_livre, _niveau, _places, _libre),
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
    this.libre = false,
    this.erreur,
    this.suite,
    this.discussion,
    super.key,
  });

  final String code;
  final List<String> presents;
  final int attendus;
  final bool hote;
  final bool annulee;
  final bool ouverte;

  /// Dans la liste des parties ouvertes à tous.
  final bool libre;
  final String? erreur;
  final VoidCallback onCopier;
  final VoidCallback onAnnuler;
  final VoidCallback onCommencer;

  /// Sous les boutons, tant que la salle attend (LUM-155).
  final Widget? suite;

  /// En bas de l'écran (LUM-153).
  final Widget? discussion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textes = Theme.of(context).textTheme;
    return Scaffold(
      appBar: barreTitre(context, l10n.jouerEnsemble),
      body: avecDiscussion(
        LargeurLisible(
          builder: (context, marges) => ListView(
            padding: marges.add(const EdgeInsets.all(16)),
            children: [
              if (annulee)
                Text(l10n.jouerAnnulee)
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(l10n.jouerCode),
                        Text(
                          code,
                          textAlign: TextAlign.center,
                          style: textes.displaySmall,
                        ),
                        TextButton(
                          onPressed: onCopier,
                          child: Text(l10n.jouerCopier),
                        ),
                        Text(
                          libre
                              ? l10n.jouerAttenteLibre
                              : l10n.jouerAttenteCode,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.jouerPresents, style: textes.titleMedium),
                for (final nom in presents)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: Text(nom),
                  ),
                Text(l10n.jouerAttendus(attendus < 0 ? 0 : attendus)),
                if (erreur != null) ...[
                  const SizedBox(height: 12),
                  Text(erreur!),
                ],
                if (ouverte) ...[
                  const SizedBox(height: 16),
                  if (hote && presents.length >= 2 && attendus > 0) ...[
                    FilledButton(
                      onPressed: onCommencer,
                      child: Text(l10n.jouerCommencer),
                    ),
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton(
                    onPressed: onAnnuler,
                    child: Text(hote ? l10n.jouerAnnuler : l10n.jouerQuitter),
                  ),
                  if (suite != null) ...[const SizedBox(height: 24), suite!],
                ],
              ],
            ],
          ),
        ),
        annulee ? null : discussion,
      ),
    );
  }
}

/// Copie le code dans le presse-papiers.
Future<void> copierCode(String code) =>
    Clipboard.setData(ClipboardData(text: code));
