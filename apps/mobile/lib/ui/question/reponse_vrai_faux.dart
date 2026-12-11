import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// 097d : deux grands boutons, Vrai et Faux. Toucher l'un d'eux valide la
/// réponse.
class ReponseVraiFaux extends StatelessWidget {
  const ReponseVraiFaux({required this.onAnswer, super.key});

  /// `null` une fois la réponse validée.
  final ValueChanged<bool>? onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget bouton(String texte, bool valeur) => Expanded(
      child: FilledButton.tonal(
        onPressed: onAnswer == null ? null : () => onAnswer!(valeur),
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.fromHeight(72)),
        ),
        child: Text(texte, style: const TextStyle(fontSize: 20)),
      ),
    );
    return Row(
      children: [
        bouton(l10n.questionVrai, true),
        const SizedBox(width: 12),
        bouton(l10n.questionFaux, false),
      ],
    );
  }
}
