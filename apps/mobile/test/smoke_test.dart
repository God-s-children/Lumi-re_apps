import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/app.dart';

void main() {
  testWidgets("l'application démarre sur l'accueil", (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LumiereApp()));
    await tester.pumpAndSettle();
    expect(find.text('Lumière'), findsOneWidget);
    expect(find.text('Bienvenue dans Lumière'), findsOneWidget);
  });
}
