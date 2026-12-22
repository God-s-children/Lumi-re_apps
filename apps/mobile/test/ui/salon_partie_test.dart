import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/screens/ecran_salon.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> monter(WidgetTester tester, Widget ecran, {Size? taille}) async {
    if (taille != null) {
      tester.view.physicalSize = taille;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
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

  testWidgets('sans compte, Jouer ensemble mène au compte', (tester) async {
    var compte = 0;
    var cree = 0;
    await monter(
      tester,
      EcranJouerEnsemble(
        connecte: false,
        onCompte: () => compte++,
        onCreer: () => cree++,
        onRejoindre: () {},
      ),
    );
    expect(
      find.text('Connectez-vous pour jouer avec d\'autres personnes'),
      findsOneWidget,
    );
    expect(find.text('Créer la partie'), findsNothing);
    await tester.tap(find.text('Aller au compte'));
    expect(compte, 1);
    expect(cree, 0);
  });

  testWidgets('le choix des places est 2, 3 ou 4', (tester) async {
    String? livre;
    int? niveau;
    int? places;
    await monter(
      tester,
      EcranCreerPartie(
        onCreer: (l, n, p) {
          livre = l;
          niveau = n;
          places = p;
        },
      ),
    );
    expect(find.widgetWithText(SegmentedButton<int>, '2'), findsOneWidget);
    expect(find.widgetWithText(SegmentedButton<int>, '3'), findsOneWidget);
    expect(find.widgetWithText(SegmentedButton<int>, '4'), findsOneWidget);
    expect(find.widgetWithText(SegmentedButton<int>, '5'), findsNothing);
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Créer la partie'));
    expect(livre, 'Mark');
    expect(niveau, 1);
    expect(places, 4);
  });

  testWidgets('un second toucher ne crée pas une autre salle', (tester) async {
    var appels = 0;
    await monter(
      tester,
      EcranCreerPartie(occupe: true, onCreer: (_, _, _) => appels++),
    );
    await tester.tap(find.text('Créer la partie'));
    expect(appels, 0);
  });

  testWidgets('l\'attente montre le code et les présents', (tester) async {
    await monter(
      tester,
      EcranAttentePartie(
        code: 'AB23CD',
        presents: const ['Anne', 'Paul'],
        attendus: 1,
        hote: true,
        onCopier: () {},
        onAnnuler: () {},
        onCommencer: () {},
      ),
    );
    expect(find.text('AB23CD'), findsOneWidget);
    expect(find.text('Anne'), findsOneWidget);
    expect(find.text('Paul'), findsOneWidget);
    expect(find.text('Encore 1 joueur.'), findsOneWidget);
    expect(find.text('Commencer à ce nombre'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
  });

  testWidgets('les erreurs de code sont lisibles', (tester) async {
    await monter(
      tester,
      EcranRejoindrePartie(erreur: 'Code inconnu', onRejoindre: (_) {}),
    );
    expect(find.text('Code inconnu'), findsOneWidget);

    await monter(
      tester,
      EcranRejoindrePartie(erreur: 'La salle est pleine', onRejoindre: (_) {}),
    );
    expect(find.text('La salle est pleine'), findsOneWidget);

    await monter(
      tester,
      EcranAttentePartie(
        code: 'AB23CD',
        presents: const ['Anne'],
        attendus: 1,
        hote: false,
        annulee: true,
        onCopier: () {},
        onAnnuler: () {},
        onCommencer: () {},
      ),
    );
    expect(find.text('La partie a été annulée'), findsOneWidget);

    await monter(
      tester,
      EcranAttentePartie(
        code: 'AB23CD',
        presents: const ['Anne'],
        attendus: 1,
        hote: false,
        erreur: 'La partie n\'a pas pu s\'ouvrir. Réessayez.',
        onCopier: () {},
        onAnnuler: () {},
        onCommencer: () {},
      ),
    );
    expect(find.text('La partie a été annulée'), findsNothing);
    expect(find.text('Quitter'), findsOneWidget);
    expect(
      find.text('La partie n\'a pas pu s\'ouvrir. Réessayez.'),
      findsOneWidget,
    );
  });

  testWidgets('pas de débordement à 360×640', (tester) async {
    await monter(
      tester,
      EcranAttentePartie(
        code: 'AB23CD',
        presents: const ['Anne', 'Paul', 'Léa', 'Noé'],
        attendus: 0,
        hote: true,
        onCopier: () {},
        onAnnuler: () {},
        onCommencer: () {},
      ),
      taille: const Size(360, 640),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('AB23CD'), findsOneWidget);
  });
}
