// LUM-093 : pendant un calcul lourd, l'écran de série montre qu'il
// travaille ; rien ne bouge quand le calcul commence ou finit.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/calcul.dart';
import 'package:lumiere/ui/widgets/indicateur_calcul.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<ProviderContainer> afficher(WidgetTester tester) async {
    final conteneur = ProviderContainer();
    addTearDown(conteneur.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: conteneur,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            appBar: AppBar(
              title: const Text('Série'),
              bottom: const IndicateurCalcul(),
            ),
            body: const Text('contenu'),
          ),
        ),
      ),
    );
    await tester.pump();
    return conteneur;
  }

  testWidgets('aucun calcul : pas de barre', (tester) async {
    await afficher(tester);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('un calcul en cours : la barre, annoncée aux lecteurs d\'écran', (
    tester,
  ) async {
    final poignee = tester.ensureSemantics();
    final conteneur = await afficher(tester);
    conteneur.read(calculsEnCoursProvider.notifier).debut();
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Calcul en cours'), findsOneWidget);

    conteneur.read(calculsEnCoursProvider.notifier).fin();
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    poignee.dispose();
  });

  testWidgets('la barre ne déplace rien : le contenu reste à sa place', (
    tester,
  ) async {
    final conteneur = await afficher(tester);
    final avant = tester.getTopLeft(find.text('contenu'));
    conteneur.read(calculsEnCoursProvider.notifier).debut();
    await tester.pump();
    expect(tester.getTopLeft(find.text('contenu')), avant);
  });
}
