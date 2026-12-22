import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// 097c : une liste à remettre dans l'ordre, par glisser-déposer **et** avec
/// des boutons ↑ et ↓ (CLI-06 : utilisable sans glisser-déposer, au clavier
/// et avec un lecteur d'écran).
class ReponseOrdre extends StatefulWidget {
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

  @override
  State<ReponseOrdre> createState() => _ReponseOrdreState();
}

class _ReponseOrdreState extends State<ReponseOrdre> {
  /// Le dernier élément déplacé : le lecteur d'écran annonce sa nouvelle
  /// place.
  int? _deplace;

  @override
  void didUpdateWidget(ReponseOrdre old) {
    super.didUpdateWidget(old);
    // Une autre question : rien n'y a encore été déplacé.
    if (!listEquals(old.items, widget.items)) _deplace = null;
  }

  void _deplacer(int de, int vers) {
    final nouvel = [...widget.order];
    final x = nouvel.removeAt(de);
    nouvel.insert(vers, x);
    setState(() => _deplace = x);
    widget.onChanged!(nouvel);
  }

  /// Un bouton pour déplacer un élément. L'infobulle reste courte ; le
  /// lecteur d'écran, lui, dit quel élément bouge.
  Widget _fleche(
    IconData icone, {
    required String infobulle,
    required String lu,
    required VoidCallback? onPressed,
  }) => Tooltip(
    message: infobulle,
    excludeFromSemantics: true,
    child: IconButton(
      icon: Icon(icone, semanticLabel: lu),
      onPressed: onPressed,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ReponseOrdre(:items, :order, :onChanged) = widget;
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
              leading: ExcludeSemantics(child: Text('${position + 1}.')),
              title: Semantics(
                liveRegion: i == _deplace,
                child: Text(
                  items[i],
                  semanticsLabel: l10n.questionPlace(
                    position + 1,
                    order.length,
                    items[i],
                  ),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _fleche(
                    Icons.arrow_upward,
                    infobulle: l10n.questionMonter,
                    lu: l10n.questionMonterElement(items[i]),
                    onPressed: actif && position > 0
                        ? () => _deplacer(position, position - 1)
                        : null,
                  ),
                  _fleche(
                    Icons.arrow_downward,
                    infobulle: l10n.questionDescendre,
                    lu: l10n.questionDescendreElement(items[i]),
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
