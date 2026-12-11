import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

/// 097a : des boutons larges, A, B, C, D… (CLI-06 : au moins 48 dp de haut,
/// utilisables au clavier). Le choix se valide ensuite avec « Valider ».
class ReponseChoix extends StatelessWidget {
  const ReponseChoix({
    required this.choices,
    required this.selected,
    required this.onSelected,
    this.correctIndex,
    super.key,
  });

  final List<Choice> choices;

  /// L'indice choisi, ou `null`.
  final int? selected;

  /// `null` une fois la réponse validée : les boutons sont alors figés.
  final ValueChanged<int>? onSelected;

  /// Après la validation : la bonne réponse, mise en évidence.
  final int? correctIndex;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, choix) in choices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Bouton(
              lettre: String.fromCharCode(65 + i),
              texte: choix.label,
              choisi: selected == i,
              juste: correctIndex == null ? null : correctIndex == i,
              couleurs: couleurs,
              onPressed: onSelected == null ? null : () => onSelected!(i),
            ),
          ),
      ],
    );
  }
}

class _Bouton extends StatelessWidget {
  const _Bouton({
    required this.lettre,
    required this.texte,
    required this.choisi,
    required this.juste,
    required this.couleurs,
    required this.onPressed,
  });

  final String lettre;
  final String texte;
  final bool choisi;
  final bool? juste;
  final ColorScheme couleurs;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final contenu = Row(
      children: [
        Text('$lettre.', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 12),
        Expanded(child: Text(texte)),
        if (juste == true) const Icon(Icons.check),
      ],
    );
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
      alignment: Alignment.centerLeft,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
    return Semantics(
      selected: choisi,
      child: choisi || juste == true
          ? FilledButton.tonal(
              onPressed: onPressed,
              style: style,
              child: contenu,
            )
          : OutlinedButton(onPressed: onPressed, style: style, child: contenu),
    );
  }
}
