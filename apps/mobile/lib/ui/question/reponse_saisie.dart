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
    super.key,
  });

  /// Un contrôleur par trou, dans l'ordre des trous.
  final List<TextEditingController> controllers;

  /// Appelé par Entrée sur le dernier champ.
  final VoidCallback onSubmit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final n = controllers.length;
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
              textCapitalization: TextCapitalization.none,
              textInputAction: i == n - 1
                  ? TextInputAction.done
                  : TextInputAction.next,
              onSubmitted: (_) {
                if (i == n - 1) onSubmit();
              },
              decoration: InputDecoration(
                labelText: n == 1
                    ? l10n.questionTrouUnique
                    : l10n.questionTrou(i + 1),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
      ],
    );
  }
}
