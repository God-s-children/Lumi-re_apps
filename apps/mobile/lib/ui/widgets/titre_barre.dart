import 'package:material_ui/material_ui.dart';

/// Le titre d'une barre du haut (LUM-101) : plutôt que d'être coupé par des
/// points de suspension quand la place manque, il se resserre.
class TitreBarre extends StatelessWidget {
  const TitreBarre(this.texte, {super.key});

  final String texte;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(texte),
  );
}
