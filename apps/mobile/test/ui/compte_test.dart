import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/screens/ecran_compte.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> monter(WidgetTester tester, EcranCompte ecran) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ecran,
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'première connexion : le bouton existe et l\'app reste sans compte',
    (tester) async {
      var appels = 0;
      await monter(
        tester,
        EcranCompte(connexionConfiguree: true, onConnexion: () => appels++),
      );
      expect(find.textContaining('utilisable sans compte'), findsOneWidget);
      await tester.tap(find.text('Se connecter avec Google'));
      await tester.pump();
      expect(appels, 1);
    },
  );

  testWidgets('les réponses locales sont annoncées après la fusion', (
    tester,
  ) async {
    await monter(
      tester,
      const EcranCompte(connecte: true, reponsesAjoutees: 312),
    );
    expect(find.textContaining('312 réponses de cet appareil'), findsOneWidget);
  });

  testWidgets(
    'un autre compte refuse la fusion, puis la double confirmation efface',
    (tester) async {
      var efface = 0;
      await monter(
        tester,
        EcranCompte(autreCompte: true, onEffacerPuisConnecter: () => efface++),
      );
      expect(find.textContaining('La fusion est refusée'), findsOneWidget);
      await tester.tap(find.textContaining('Effacer les données'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      expect(efface, 1);
    },
  );

  testWidgets('la déconnexion garde la progression par défaut', (tester) async {
    bool? garde;
    await monter(
      tester,
      EcranCompte(connecte: true, onDeconnexion: (valeur) => garde = valeur),
    );
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(
      find.text('Garder la progression sur cet appareil ?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Garder la progression'));
    await tester.pumpAndSettle();
    expect(garde, isTrue);
  });
}
