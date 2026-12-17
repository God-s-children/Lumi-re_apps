// LUM-102 : les mentions d'attribution sont présentes.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/ui/screens/ecran_a_propos.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Segond 1910, OpenBible.info et la confidentialité', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coucheDonneesProvider.overrideWith(
            (ref) => Future<Never>.error(StateError('pas utilisé')),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: EcranAPropos(),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Louis Segond 1910'), findsOneWidget);
    expect(find.textContaining('66 livres'), findsOneWidget);
    expect(find.textContaining('OpenBible.info'), findsOneWidget);
    expect(find.textContaining('CC-BY'), findsOneWidget);
    expect(find.text('Politique de confidentialité'), findsOneWidget);
    expect(find.text('Licences des bibliothèques'), findsOneWidget);
    expect(find.textContaining('1.0.0'), findsOneWidget);
  });
}
