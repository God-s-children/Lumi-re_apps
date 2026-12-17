// LUM-104 : le contenu reste dans 720 px à 360, 768 et 1 440 px.
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/ui/widgets/cadre_ecran.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final largeur in const [360.0, 768.0, 1440.0]) {
    testWidgets('largeur $largeur', (tester) async {
      tester.view.physicalSize = Size(largeur, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const cle = Key('contenu');
      await tester.pumpWidget(
        const MaterialApp(
          home: CadreEcran(
            child: ColoredBox(
              key: cle,
              color: Color(0xFF000000),
              child: SizedBox.expand(),
            ),
          ),
        ),
      );
      final taille = tester.getSize(find.byKey(cle));
      final attendue = largeur < CadreEcran.largeurMax
          ? largeur
          : CadreEcran.largeurMax;
      expect(taille.width, attendue);
    });
  }
}
