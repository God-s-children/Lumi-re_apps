import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import 'case_corrigee.dart';

/// 097d : deux grands boutons, Vrai et Faux. Toucher l'un d'eux valide la
/// réponse.
///
/// Après la réponse ([bonne] connue), les boutons deviennent des
/// [CaseCorrigee] : la bonne valeur en vert, la valeur choisie et fausse en
/// rouge.
class ReponseVraiFaux extends StatelessWidget {
  const ReponseVraiFaux({
    required this.onAnswer,
    this.choisie,
    this.bonne,
    super.key,
  });

  /// `null` une fois la réponse validée.
  final ValueChanged<bool>? onAnswer;

  /// La valeur touchée, si on la connaît.
  final bool? choisie;

  /// Après la réponse : la bonne valeur (vrai ou faux).
  final bool? bonne;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const taille = TextStyle(fontSize: 20);
    Widget bouton(String texte, bool valeur) {
      final juste = bonne;
      if (juste != null) {
        final (etat, semantique) = switch ((
          valeur == juste,
          valeur == choisie,
        )) {
          (true, true) => (
            EtatCorrige.bonne,
            l10n.questionCaseVotreBonne(texte),
          ),
          (true, false) => (EtatCorrige.bonne, l10n.questionCaseBonne(texte)),
          (false, true) => (
            EtatCorrige.fausseChoisie,
            l10n.questionCaseVotreFausse(texte),
          ),
          (false, false) => (EtatCorrige.autre, texte),
        };
        return Expanded(
          child: CaseCorrigee(
            etat: etat,
            semantique: semantique,
            hauteurMin: 72,
            child: Text(texte, style: taille, textAlign: TextAlign.center),
          ),
        );
      }
      return Expanded(
        child: FilledButton.tonal(
          onPressed: onAnswer == null ? null : () => onAnswer!(valeur),
          style: const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size.fromHeight(72)),
          ),
          child: Text(texte, style: taille),
        ),
      );
    }

    return Row(
      children: [
        bouton(l10n.questionVrai, true),
        const SizedBox(width: 12),
        bouton(l10n.questionFaux, false),
      ],
    );
  }
}
