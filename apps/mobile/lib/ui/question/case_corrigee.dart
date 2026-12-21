import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Ce qu'une réponse proposée est devenue après la correction.
enum EtatCorrige {
  /// La bonne réponse, choisie ou non.
  bonne,

  /// La réponse choisie, et elle est fausse.
  fausseChoisie,

  /// Une autre réponse, ni choisie ni bonne.
  autre,
}

/// Une réponse proposée, après la correction (choix A, B, C… ou Vrai/Faux).
///
/// Ce n'est plus un bouton : un bouton désactivé serait grisé par Material,
/// et on ne distinguerait plus sa propre réponse de la bonne. Ici :
/// - la bonne réponse est verte, avec une coche ;
/// - la réponse choisie et fausse est rouge, avec une croix ;
/// - les autres gardent un texte lisible, sans couleur.
///
/// Sans les couleurs, la coche et la croix suffisent ; [semantique] dit la
/// même chose aux lecteurs d'écran.
class CaseCorrigee extends StatelessWidget {
  const CaseCorrigee({
    required this.etat,
    required this.semantique,
    required this.child,
    this.hauteurMin = 56,
    super.key,
  });

  final EtatCorrige etat;

  /// Ce que lit un lecteur d'écran : la réponse et son état.
  final String semantique;

  /// Le contenu (lettre et texte, ou « Vrai »).
  final Widget child;

  final double hauteurMin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = theme.colorScheme;
    final reussite = CouleursReponse.of(context);
    final (fond, texte, bord, epaisseur, icone) = switch (etat) {
      EtatCorrige.bonne => (
        reussite.fond,
        reussite.texte,
        reussite.bord,
        2.0,
        Icons.check,
      ),
      EtatCorrige.fausseChoisie => (
        couleurs.errorContainer,
        couleurs.onErrorContainer,
        couleurs.error,
        2.0,
        Icons.close,
      ),
      EtatCorrige.autre => (
        Colors.transparent,
        couleurs.onSurface,
        couleurs.outlineVariant,
        1.0,
        null,
      ),
    };
    return Semantics(
      container: true,
      label: semantique,
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(minHeight: hauteurMin),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: ShapeDecoration(
          color: fond,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(rayonPierre)),
            side: BorderSide(color: bord, width: epaisseur),
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: texte),
          child: DefaultTextStyle.merge(
            style: (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(
              color: texte,
            ),
            child: Row(
              children: [
                Expanded(child: child),
                if (icone != null) ...[const SizedBox(width: 8), Icon(icone)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
