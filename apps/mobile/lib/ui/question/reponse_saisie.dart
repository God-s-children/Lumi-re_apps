import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// 097b : un champ par trou. La correction automatique et les suggestions du
/// clavier sont désactivées (elles « corrigeraient » les noms propres) ; la
/// touche Entrée passe au champ suivant, puis valide.
class ReponseSaisie extends StatelessWidget {
  const ReponseSaisie({
    required this.controllers,
    required this.onSubmit,
    this.enabled = true,
    this.label,
    this.maxLines = 1,
    this.capitalization = TextCapitalization.none,
    super.key,
  });

  /// Un contrôleur par trou, dans l'ordre des trous.
  final List<TextEditingController> controllers;

  /// Appelé par Entrée sur le dernier champ.
  final VoidCallback onSubmit;
  final bool enabled;

  /// Libellé du champ quand il n'y en a qu'un. Sinon, « Mot manquant ».
  final String? label;

  /// Plusieurs lignes pour écrire un verset entier.
  final int maxLines;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final n = controllers.length;
    final plusieursLignes = maxLines > 1;
    return Column(
      children: [
        for (var i = 0; i < n; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: controllers[i],
              enabled: enabled,
              autofocus: i == 0,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: plusieursLignes
                  ? TextInputType.multiline
                  : TextInputType.text,
              minLines: plusieursLignes ? 3 : 1,
              maxLines: maxLines,
              textCapitalization: capitalization,
              textInputAction: plusieursLignes
                  ? TextInputAction.newline
                  : (i == n - 1 ? TextInputAction.done : TextInputAction.next),
              scrollPadding: const EdgeInsets.only(bottom: 96),
              onSubmitted: plusieursLignes
                  ? null
                  : (_) {
                      if (i == n - 1) onSubmit();
                    },
              decoration: InputDecoration(
                labelText:
                    label ??
                    (n == 1
                        ? l10n.questionTrouUnique
                        : l10n.questionTrou(i + 1)),
                alignLabelWithHint: plusieursLignes,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
      ],
    );
  }
}
