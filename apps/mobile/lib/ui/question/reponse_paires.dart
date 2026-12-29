import 'package:material_ui/material_ui.dart';

/// Association de paires gauche ↔ droite (`match_pairs` / AnswerMode.matching).
///
/// Widget dédié à brancher sur la banque préparée : chaque ligne gauche
/// choisit un libellé droit via un menu déroulant.
class ReponsePaires extends StatelessWidget {
  const ReponsePaires({
    super.key,
    required this.left,
    required this.right,
    required this.selectedRightIndices,
    required this.onChanged,
    this.correctRightIndices,
  });

  final List<String> left;
  final List<String> right;
  final List<int?> selectedRightIndices;
  final ValueChanged<List<int?>> onChanged;
  final List<int>? correctRightIndices;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < left.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    left[i],
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: selectedRightIndices[i],
                    isExpanded: true,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      filled: correctRightIndices != null,
                      fillColor: correctRightIndices == null
                          ? null
                          : (selectedRightIndices[i] == correctRightIndices![i]
                                ? scheme.primaryContainer
                                : scheme.errorContainer),
                    ),
                    items: [
                      for (var j = 0; j < right.length; j++)
                        DropdownMenuItem(
                          value: j,
                          child: Text(
                            right[j],
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: correctRightIndices != null
                        ? null
                        : (v) {
                            final next = [...selectedRightIndices];
                            next[i] = v;
                            onChanged(next);
                          },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
