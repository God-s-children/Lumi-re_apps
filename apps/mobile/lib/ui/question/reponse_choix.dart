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
              // null : pas encore corrigé. true : la bonne réponse.
              // false : le choix tapé, qui n'est pas le bon.
              juste: correctIndex == null
                  ? null
                  : correctIndex == i
                  ? true
                  : selected == i
                  ? false
                  : null,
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
    final (Color fond, Color encre, Color bordure)? teinte = switch (juste) {
      true => (
        const Color(0xFFD7FFB8),
        const Color(0xFF3C7A00),
        const Color(0xFF58A700),
      ),
      false => (
        const Color(0xFFFFDFE0),
        const Color(0xFFB00020),
        const Color(0xFFEA2B2B),
      ),
      null when choisi => (
        const Color(0xFFDDF4FF),
        const Color(0xFF1899D6),
        const Color(0xFF84D8FF),
      ),
      null => null,
    };
    final contenu = Row(
      children: [
        Text('$lettre.', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 12),
        Expanded(child: Text(texte)),
        if (juste == true) const Icon(Icons.check),
        if (juste == false) const Icon(Icons.close),
      ],
    );
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
      alignment: Alignment.centerLeft,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      backgroundColor: teinte == null
          ? null
          : WidgetStatePropertyAll(teinte.$1),
      foregroundColor: teinte == null
          ? null
          : WidgetStatePropertyAll(teinte.$2),
      side: WidgetStatePropertyAll(
        BorderSide(
          color: teinte?.$3 ?? couleurs.outline,
          width: teinte == null ? 1 : 2,
        ),
      ),
    );
    return Semantics(
      selected: choisi,
      child: teinte == null
          ? OutlinedButton(onPressed: onPressed, style: style, child: contenu)
          : FilledButton(onPressed: onPressed, style: style, child: contenu),
    );
  }
}
