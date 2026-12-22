// L'accueil : la scène de la Bible ouverte sur tout l'écran, le nom, le
// verset, « Lire la Bible » et « Choisir un livre ». Rien ne déborde, même
// sur un petit téléphone avec un grand texte ; « Lire la Bible » plonge dans
// la page puis ouvre la lecture (`/bible`).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/livre.dart';
import 'package:lumiere/ui/accueil/scene_accueil.dart';
import 'package:lumiere/ui/screens/ecran_accueil.dart';
import 'package:material_ui/material_ui.dart';

/// Une fenêtre de [taille] px logiques.
void fenetre(WidgetTester tester, Size taille) {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// L'accueil dans un routeur où `/bible` et `/livres` sont de simples
/// pages : la lecture se construit ailleurs.
Future<GoRouter> ouvrir(
  WidgetTester tester, {
  double echelleTexte = 1,
  bool sansAnimations = false,
  ThemeMode theme = ThemeMode.light,
}) async {
  final routeur = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const EcranAccueil(),
        routes: [
          GoRoute(
            path: 'bible',
            builder: (context, state) => const Scaffold(body: Text('Lecture')),
          ),
          GoRoute(
            path: 'livres',
            builder: (context, state) => const Scaffold(body: Text('Livres')),
          ),
        ],
      ),
    ],
  );
  addTearDown(routeur.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        revisionsProposeesProvider.overrideWith((ref) async => const []),
      ],
      child: MaterialApp.router(
        routerConfig: routeur,
        theme: themeClair,
        darkTheme: themeSombre,
        themeMode: theme,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, page) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(echelleTexte),
            disableAnimations: sansAnimations,
          ),
          child: page!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return routeur;
}

String adresse(GoRouter routeur) =>
    routeur.routerDelegate.currentConfiguration.uri.toString();

/// L'opacité du contenu de l'accueil (1 : lisible, 0 : effacé).
double opaciteAccueil(WidgetTester tester) => tester
    .widget<Opacity>(
      find
          .ancestor(of: find.text('Lumière'), matching: find.byType(Opacity))
          .first,
    )
    .opacity;

void main() {
  testWidgets("l'accueil montre la scène, le nom, le verset et les deux "
      'boutons', (tester) async {
    fenetre(tester, const Size(390, 844));
    await ouvrir(tester);

    expect(find.byType(SceneAccueil), findsOneWidget);
    expect(find.text('Lumière'), findsOneWidget);
    expect(
      find.text(
        'Ta parole est une lampe à mes pieds, '
        'Et une lumière sur mon sentier.',
      ),
      findsOneWidget,
    );
    expect(find.text('Psaumes 119:105'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Lire la Bible'), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Choisir un livre'),
      findsOneWidget,
    );
    expect(find.byTooltip('Paramètres'), findsOneWidget);
  });

  testWidgets('le nom est un titre pour les lecteurs d\'écran', (tester) async {
    final semantique = tester.ensureSemantics();
    await ouvrir(tester);
    expect(
      tester.getSemantics(find.text('Lumière')),
      matchesSemantics(label: 'Lumière', isHeader: true),
    );
    semantique.dispose();
  });

  for (final (taille, echelle) in [
    (const Size(360, 640), 1.0),
    (const Size(360, 640), 1.6),
    // Le plafond de « Très grande » (LUM-102).
    (const Size(320, 568), 2.0),
    (const Size(360, 640), 2.0),
    (const Size(390, 844), 1.6),
    (const Size(1440, 900), 1.6),
    // Un téléphone couché.
    (const Size(844, 390), 1.0),
    (const Size(844, 390), 1.6),
    (const Size(844, 390), 2.0),
  ]) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'à ${taille.width.round()} x ${taille.height.round()}, texte x$echelle, '
        '${theme.name} : rien ne déborde, tout reste atteignable',
        (tester) async {
          fenetre(tester, taille);
          await ouvrir(tester, echelleTexte: echelle, theme: theme);
          // Un débordement serait signalé comme une exception.
          expect(tester.takeException(), isNull);

          // La page défile jusqu'au dernier bouton s'il le faut.
          final choisir = find.text('Choisir un livre');
          await tester.scrollUntilVisible(
            choisir,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          final rect = tester.getRect(choisir);
          expect(rect.bottom, lessThanOrEqualTo(taille.height));
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(taille.width));
        },
      );
    }
  }

  testWidgets('sur un ordinateur, le contenu tient dans 720 px et se centre', (
    tester,
  ) async {
    fenetre(tester, const Size(1440, 900));
    await ouvrir(tester);
    final lire = tester.getRect(find.text('Lire la Bible'));
    final choisir = tester.getRect(find.text('Choisir un livre'));
    // Les deux boutons côte à côte, de part et d'autre du milieu.
    expect(lire.center.dy, closeTo(choisir.center.dy, 1));
    expect(lire.right, lessThan(720));
    expect(choisir.left, greaterThan(720));
    final colonne = tester.getRect(
      find.widgetWithText(FilledButton, 'Lire la Bible'),
    );
    expect(colonne.left, greaterThanOrEqualTo((1440 - 720) / 2));
  });

  testWidgets('« Lire la Bible » ouvre la lecture tout de suite quand les '
      'animations sont réduites', (tester) async {
    final routeur = await ouvrir(tester, sansAnimations: true);
    await tester.tap(find.text('Lire la Bible'));
    await tester.pump();
    expect(adresse(routeur), '/bible');
    await tester.pumpAndSettle();
    expect(find.text('Lecture'), findsOneWidget);
  });

  testWidgets('« Lire la Bible » plonge dans la page, puis ouvre la lecture', (
    tester,
  ) async {
    final routeur = await ouvrir(tester);
    await tester.tap(find.text('Lire la Bible'));
    await tester.pump();
    // Pendant le voyage, on reste sur l'accueil.
    await tester.pump(EcranAccueil.dureeVoyage ~/ 2);
    expect(adresse(routeur), '/');
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/bible');
    expect(find.text('Lecture'), findsOneWidget);

    // Au retour, on ressort de la page : l'accueil est de nouveau lisible.
    routeur.pop();
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/');
    expect(opaciteAccueil(tester), 1);
  });

  testWidgets('pendant le plongeon, les autres boutons ne répondent plus', (
    tester,
  ) async {
    final routeur = await ouvrir(tester);
    await tester.tap(find.text('Lire la Bible'));
    await tester.pump();
    await tester.pump(EcranAccueil.dureeVoyage ~/ 4);
    await tester.tap(find.text('Choisir un livre'), warnIfMissed: false);
    await tester.tap(find.byTooltip('Paramètres'), warnIfMissed: false);
    await tester.pump();
    expect(adresse(routeur), '/');
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/bible');
  });

  testWidgets('une adresse ouverte pendant le plongeon n\'est pas remplacée '
      'par la lecture, et l\'accueil se retrouve au retour', (tester) async {
    final routeur = await ouvrir(tester);
    await tester.tap(find.text('Lire la Bible'));
    await tester.pump();
    await tester.pump(EcranAccueil.dureeVoyage ~/ 2);
    routeur.go('/livres');
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/livres');

    routeur.pop();
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/');
    expect(opaciteAccueil(tester), 1);
    // Et les boutons répondent de nouveau.
    await tester.tap(find.text('Choisir un livre'));
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/livres');
  });

  testWidgets('« Lire la Bible » pendant le retour replonge dans la page', (
    tester,
  ) async {
    final routeur = await ouvrir(tester);
    await tester.tap(find.text('Lire la Bible'));
    await tester.pumpAndSettle();
    routeur.pop();
    await tester.pump();
    await tester.pump(EcranAccueil.dureeVoyage ~/ 2);
    // On ressort : le texte revient peu à peu, les boutons répondent.
    await tester.tap(find.text('Lire la Bible'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/bible');
  });

  testWidgets('« Choisir un livre » mène aux livres', (tester) async {
    final routeur = await ouvrir(tester);
    await tester.tap(find.text('Choisir un livre'));
    await tester.pumpAndSettle();
    expect(adresse(routeur), '/livres');
  });
}
