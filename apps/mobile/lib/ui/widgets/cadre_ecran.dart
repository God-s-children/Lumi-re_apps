import 'package:material_ui/material_ui.dart';

/// Limite la largeur du contenu et le centre (LUM-104). Sur un téléphone
/// la limite ne change rien ; sur un grand écran le texte reste une colonne.
class CadreEcran extends StatelessWidget {
  const CadreEcran({required this.child, super.key});

  static const double largeurMax = 720;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: largeurMax),
        child: child,
      ),
    );
  }
}
