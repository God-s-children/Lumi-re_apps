import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'case_corrigee.dart';

/// 097a : des boutons larges, A, B, C, D… (CLI-06 : au moins 48 dp de haut,
/// utilisables au clavier). Le choix se valide ensuite avec « Valider ».
///
/// Après la validation, les boutons deviennent des [CaseCorrigee] : la bonne
/// réponse en vert, la réponse choisie et fausse en rouge, les autres
/// lisibles. Ainsi on voit ce qu'on a répondu et ce qu'il fallait répondre.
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
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, choix) in choices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: switch (correctIndex) {
              final bonne? => _corrigee(l10n, i, choix, bonne),
              null => _Bouton(
                lettre: _lettre(i),
                texte: choix.label,
                choisi: selected == i,
                onPressed: onSelected == null ? null : () => onSelected!(i),
              ),
            },
          ),
      ],
    );
  }

  Widget _corrigee(AppLocalizations l10n, int i, Choice choix, int bonne) {
    final reponse = '${_lettre(i)}. ${choix.label}';
    final (etat, semantique) = switch ((i == bonne, i == selected)) {
      (true, true) => (EtatCorrige.bonne, l10n.questionCaseVotreBonne(reponse)),
      (true, false) => (EtatCorrige.bonne, l10n.questionCaseBonne(reponse)),
      (false, true) => (
        EtatCorrige.fausseChoisie,
        l10n.questionCaseVotreFausse(reponse),
      ),
      (false, false) => (EtatCorrige.autre, reponse),
    };
    return CaseCorrigee(
      etat: etat,
      semantique: semantique,
      child: _Contenu(lettre: _lettre(i), texte: choix.label),
    );
  }

  static String _lettre(int i) => String.fromCharCode(65 + i);
}

class _Contenu extends StatelessWidget {
  const _Contenu({required this.lettre, required this.texte});

  final String lettre;
  final String texte;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text('$lettre.', style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(width: 12),
      Expanded(
        child: Text(texte, style: const TextStyle(fontWeight: FontWeight.w400)),
      ),
    ],
  );
}

class _Bouton extends StatelessWidget {
  const _Bouton({
    required this.lettre,
    required this.texte,
    required this.choisi,
    required this.onPressed,
  });

  final String lettre;
  final String texte;
  final bool choisi;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final contenu = _Contenu(lettre: lettre, texte: texte);
    final p = Palette.of(context);
    // La réponse choisie s'éclaire : un voile de lumière et un contour
    // plus marqué, avant la correction.
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
      alignment: Alignment.centerLeft,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      backgroundColor: WidgetStatePropertyAll(
        choisi ? p.lampeVoile : Colors.transparent,
      ),
      side: WidgetStatePropertyAll(
        choisi
            ? BorderSide(color: p.lampeTexte, width: 2)
            : BorderSide(color: p.contour),
      ),
    );
    // Fusionnés : « choisi » s'annonce avec le bouton, pas à côté.
    return MergeSemantics(
      child: Semantics(
        selected: choisi,
        child: OutlinedButton(
          onPressed: onPressed,
          style: style,
          child: contenu,
        ),
      ),
    );
  }
}
