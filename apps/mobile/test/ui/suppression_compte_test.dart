import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/screens/ecran_compte.dart';
import 'package:lumiere/ui/screens/ecran_supprimer_compte.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('la suppression demande deux confirmations', (tester) async {
    var suppressions = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EcranCompte(connecte: true, onSupprimer: () => suppressions++),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Supprimer mon compte'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('progression de cet appareil est conservée'),
      findsOneWidget,
    );
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(suppressions, 1);
  });

  testWidgets('la page web explique la suppression sans l\'application', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EcranSupprimerCompte(),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Paramètres, Compte'), findsOneWidget);
    expect(find.textContaining('Aucun domaine n\'est acheté'), findsOneWidget);
  });
}
