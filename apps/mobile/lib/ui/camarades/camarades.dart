import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/livres_provisoires.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../sync/client_camarades.dart';
import '../../sync/client_salon.dart';
import '../screens/ecran_compte.dart';

/// Dans le compte : camarades, demandes et comptes bloqués (LUM-155).
class SectionCamarades extends ConsumerWidget {
  const SectionCamarades({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _Section(
      titre: l10n.camaradesTitre,
      contenu: (liens) => [
        if (liens.camarades.isEmpty && liens.recues.isEmpty)
          Text(l10n.camaradesAucun),
        for (final joueur in liens.recues)
          _Ligne(
            titre: l10n.camaradesRecue(joueur.nom),
            actions: [
              TextButton(
                onPressed: () => _agir(
                  context,
                  ref,
                  (client) => client.refuserCamarade(joueur.compteId),
                ),
                child: Text(l10n.camaradesRefuser),
              ),
              FilledButton(
                onPressed: () => _agir(
                  context,
                  ref,
                  (client) => client.proposerCamarade(joueur.compteId),
                ),
                child: Text(l10n.camaradesAccepter),
              ),
            ],
          ),
        for (final joueur in liens.camarades)
          _Ligne(
            titre: joueur.nom,
            actions: [
              TextButton(
                onPressed: () => _retirer(context, ref, joueur),
                child: Text(l10n.camaradesRetirer),
              ),
              _BoutonBloquer(joueur),
            ],
          ),
        for (final joueur in liens.envoyees)
          _Ligne(
            titre: joueur.nom,
            detail: l10n.camaradesEnvoyee,
            actions: [
              TextButton(
                onPressed: () => _agir(
                  context,
                  ref,
                  (client) => client.retirerCamarade(joueur.compteId),
                ),
                child: Text(l10n.compteAnnuler),
              ),
            ],
          ),
        for (final joueur in liens.bloques)
          _Ligne(
            titre: joueur.nom,
            detail: l10n.camaradesBloque,
            actions: [
              TextButton(
                onPressed: () => _agir(
                  context,
                  ref,
                  (client) => client.debloquer(joueur.compteId),
                ),
                child: Text(l10n.camaradesDebloquer),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _retirer(
    BuildContext context,
    WidgetRef ref,
    Joueur joueur,
  ) async {
    final question = AppLocalizations.of(context)
        .camaradesRetirerQuestion(joueur.nom);
    if (!await EcranCompte.confirmer(context, question)) return;
    if (!context.mounted) return;
    await _agir(
      context,
      ref,
      (client) => client.retirerCamarade(joueur.compteId),
    );
  }
}

/// Sous le classement : proposer aux [joueurs] de devenir camarades.
class CamaradesDuBilan extends ConsumerWidget {
  const CamaradesDuBilan({required this.joueurs, super.key});

  /// Les autres joueurs de la partie.
  final List<Joueur> joueurs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (joueurs.isEmpty) return const SizedBox.shrink();
    return _Section(
      titre: l10n.camaradesBilan,
      contenu: (liens) => [
        for (final joueur in joueurs)
          if (liens.bloques.contient(joueur))
            _Ligne(titre: joueur.nom, detail: l10n.camaradesBloque)
          else
            _Ligne(
              titre: joueur.nom,
              detail: liens.camarades.contient(joueur)
                  ? l10n.camaradesDeja
                  : liens.envoyees.contient(joueur)
                  ? l10n.camaradesEnvoyee
                  : null,
              actions: [
                _BoutonBloquer(joueur),
                if (!liens.camarades.contient(joueur) &&
                    !liens.envoyees.contient(joueur))
                  FilledButton(
                    onPressed: () => _agir(
                      context,
                      ref,
                      (client) => client.proposerCamarade(joueur.compteId),
                    ),
                    child: Text(
                      liens.recues.contient(joueur)
                          ? l10n.camaradesAccepter
                          : l10n.camaradesProposer,
                    ),
                  ),
              ],
            ),
      ],
    );
  }
}

/// Dans la salle d'attente : inviter ses camarades, sans dicter le code.
class InviterCamarades extends ConsumerStatefulWidget {
  const InviterCamarades({
    required this.code,
    required this.presents,
    super.key,
  });

  final String code;

  /// Identifiants des comptes déjà dans la salle.
  final Set<String> presents;

  @override
  ConsumerState<InviterCamarades> createState() => _InviterCamaradesState();
}

class _InviterCamaradesState extends ConsumerState<InviterCamarades> {
  final _invites = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final absents = [
      for (final joueur
          in ref.watch(camaradesProvider).value?.camarades ?? const <Joueur>[])
        if (!widget.presents.contains(joueur.compteId)) joueur,
    ];
    // Sans camarade à inviter, le code affiché au-dessus suffit.
    if (absents.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titre(l10n.inviterTitre),
        Text(l10n.inviterAide),
        for (final joueur in absents)
          _Ligne(
            titre: joueur.nom,
            detail: _invites.contains(joueur.compteId)
                ? l10n.inviterFait
                : null,
            actions: [
              if (!_invites.contains(joueur.compteId))
                TextButton(
                  onPressed: () async {
                    final fait = await _agir(
                      context,
                      ref,
                      (client) => client.inviter(widget.code, joueur.compteId),
                    );
                    if (fait && mounted) {
                      setState(() => _invites.add(joueur.compteId));
                    }
                  },
                  child: Text(l10n.inviterBouton),
                ),
            ],
          ),
      ],
    );
  }
}

/// En haut de « Jouer ensemble » : les invitations reçues.
class InvitationsRecues extends ConsumerWidget {
  const InvitationsRecues({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final invitations =
        ref.watch(invitationsProvider).value ?? const <Invitation>[];
    if (invitations.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final invitation in invitations)
            _Ligne(
              titre: l10n.invitationRecue(invitation.de),
              detail: l10n.invitationPartie(
                nomsCourtsProvisoires[invitation.livre] ?? invitation.livre,
                invitation.niveau,
              ),
              actions: [
                FilledButton(
                  onPressed: () async {
                    final entre = await _agir(
                      context,
                      ref,
                      (client) => client.rejoindre(invitation.code),
                    );
                    ref.invalidate(invitationsProvider);
                    if (entre && context.mounted) {
                      context.go('/jouer/${invitation.code}');
                    }
                  },
                  child: Text(l10n.jouerRejoindre),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

extension on List<Joueur> {
  /// Le prénom peut avoir changé depuis la partie : seul le compte compte.
  bool contient(Joueur joueur) =>
      any((autre) => autre.compteId == joueur.compteId);
}

/// Fait une action, relit les liens, et dit si elle a échoué.
Future<bool> _agir(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(ClientSalon client) action,
) async {
  final messages = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  var fait = false;
  try {
    await action(ref.read(clientSalonProvider));
    fait = true;
  } on ErreurSalon catch (erreur) {
    messages.showSnackBar(
      SnackBar(
        content: Text(switch (erreur.code) {
          'bloque' => l10n.camaradesImpossible,
          'salle_pleine' || 'en_cours' => l10n.jouerSallePleine,
          'expiree' => l10n.jouerSalleExpiree,
          'annulee' => l10n.jouerSalleAnnulee,
          _ => l10n.camaradesErreur,
        }),
      ),
    );
  } on Object {
    messages.showSnackBar(SnackBar(content: Text(l10n.camaradesErreur)));
  }
  if (context.mounted) ref.invalidate(camaradesProvider);
  return fait;
}

class _BoutonBloquer extends ConsumerWidget {
  const _BoutonBloquer(this.joueur);

  final Joueur joueur;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return TextButton(
      onPressed: () async {
        final question = l10n.camaradesBloquerQuestion(joueur.nom);
        if (!await EcranCompte.confirmer(context, question)) return;
        if (!context.mounted) return;
        await _agir(context, ref, (client) => client.bloquer(joueur.compteId));
      },
      child: Text(l10n.camaradesBloquer),
    );
  }
}

/// Un titre et ce qui dépend des liens du compte, une fois chargés.
class _Section extends ConsumerWidget {
  const _Section({required this.titre, required this.contenu});

  final String titre;
  final List<Widget> Function(Camarades liens) contenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final etat = ref.watch(camaradesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Titre(titre),
        // Pendant une relecture, l'ancienne liste reste à l'écran.
        if (etat.value case final liens? when !etat.hasError)
          ...contenu(liens)
        else if (etat.isLoading)
          Text(l10n.camaradesChargement)
        else ...[
          Text(l10n.camaradesErreur),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => ref.invalidate(camaradesProvider),
              child: Text(l10n.camaradesReessayer),
            ),
          ),
        ],
      ],
    );
  }
}

class _Titre extends StatelessWidget {
  const _Titre(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      header: true,
      child: Text(texte, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// Un joueur et ses actions. Elles passent à la ligne si le texte est grand.
class _Ligne extends StatelessWidget {
  const _Ligne({required this.titre, this.detail, this.actions = const []});

  final String titre;
  final String? detail;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(titre, style: Theme.of(context).textTheme.bodyLarge),
                if (detail != null)
                  Text(detail!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (actions.isNotEmpty) Wrap(spacing: 8, children: actions),
        ],
      ),
    ),
  );
}
