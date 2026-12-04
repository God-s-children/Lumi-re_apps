import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/main.dart';

void main() {
  testWidgets("l'application démarre et affiche son nom", (tester) async {
    await tester.pumpWidget(const LumiereApp());
    expect(find.text('Lumière'), findsOneWidget);
  });
}
