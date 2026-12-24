import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/screens/ecran_salon.dart';
import 'package:lumiere/ui/screens/parties_ouvertes.dart';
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
    bool? libre;
    await monter(
      tester,
      EcranCreerPartie(
        onCreer: (l, n, p, ouverte) {
          livre = l;
          niveau = n;
          places = p;
          libre = ouverte;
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
    expect(libre, isFalse, reason: 'une partie est privée par défaut');

    await tester.tap(find.text('Ouverte à tous'));
    await tester.pump();
    expect(find.textContaining('verra votre prénom'), findsOneWidget);
    await tester.tap(find.text('Créer la partie'));
    expect(libre, isTrue);
  });

  testWidgets('la liste des parties ouvertes se rejoint et se recharge', (
    tester,
  ) async {
    var chargements = 0;
    String? rejointe;
    await monter(
      tester,
      EcranJouerEnsemble(
        connecte: true,
        onCompte: () {},
        onCreer: () {},
        onRejoindre: () {},
        ouvertes: PartiesOuvertes(
          charger: () async => switch (++chargements) {
            1 => throw Exception('réseau coupé'),
            2 => [
              (code: 'AB23CD', livre: 'Mark', niveau: 2, places: 3, joueurs: 1),
            ],
            _ => const [],
          },
          rejoindre: (code) async {
            rejointe = code;
            return 'La salle est pleine';
          },
        ),
      ),
      taille: const Size(360, 640),
    );
    await tester.pump();
    expect(find.textContaining('n\'a pas pu être chargée'), findsOneWidget);

    await tester.tap(find.byTooltip('Actualiser'));
    await tester.pumpAndSettle();
    expect(find.text('Marc, niveau 2'), findsOneWidget);
    expect(find.text('1 joueur sur 3'), findsOneWidget);

    await tester.ensureVisible(find.text('Rejoindre'));
    await tester.tap(find.text('Rejoindre'));
    await tester.pumpAndSettle();
    expect(rejointe, 'AB23CD');
    expect(find.text('La salle est pleine'), findsOneWidget);
    expect(find.textContaining('Aucune partie ouverte'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un second toucher ne crée pas une autre salle', (tester) async {
    var appels = 0;
    await monter(
      tester,
      EcranCreerPartie(occupe: true, onCreer: (_, _, _, _) => appels++),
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
