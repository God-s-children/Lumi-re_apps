import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// 097c : une liste à remettre dans l'ordre, par glisser-déposer **et** avec
/// des boutons ↑ et ↓ (CLI-06 : utilisable sans glisser-déposer, au clavier
/// et avec un lecteur d'écran).
class ReponseOrdre extends StatelessWidget {
  const ReponseOrdre({
    required this.items,
    required this.order,
    required this.onChanged,
    super.key,
  });

  /// Les éléments, dans leur ordre d'affichage initial.
  final List<String> items;

  /// L'ordre choisi : des indices de [items].
  final List<int> order;

  /// `null` une fois la réponse validée.
  final ValueChanged<List<int>>? onChanged;

  void _deplacer(int de, int vers) {
    final nouvel = [...order];
    final x = nouvel.removeAt(de);
    nouvel.insert(vers, x);
    onChanged!(nouvel);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actif = onChanged != null;
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: actif,
      onReorderItem: (de, vers) {
        if (actif) _deplacer(de, vers);
      },
      children: [
        for (final (position, i) in order.indexed)
          Card(
            key: ValueKey(i),
            child: ListTile(
              minTileHeight: 56,
              leading: Text('${position + 1}.'),
              title: Text(items[i]),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    tooltip: l10n.questionMonter,
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: actif && position > 0
                        ? () => _deplacer(position, position - 1)
                        : null,
                  ),
                  IconButton(
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    tooltip: l10n.questionDescendre,
                    icon: const Icon(Icons.arrow_downward),
                    onPressed: actif && position < order.length - 1
                        ? () => _deplacer(position, position + 1)
                        : null,
                  ),
                  if (actif) const SizedBox(width: 32),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
