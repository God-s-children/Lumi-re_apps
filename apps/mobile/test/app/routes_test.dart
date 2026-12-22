// LUM-090 : chaque route s'affiche, et le retour remonte d'un niveau.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/livre/etat_livre.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/providers/calcul.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/livre.dart';
import 'package:lumiere/l10n/gen/app_localizations_fr.dart';
import 'package:lumiere/providers/routeur.dart';

Future<GoRouter> ouvrir(WidgetTester tester, String adresse) async {
  final routeur = creerRouteur(adresseInitiale: adresse);
  addTearDown(routeur.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routeurProvider.overrideWithValue(routeur),
        // Les tests de widgets tournent sur une horloge simulée : pas de
        // vrai isolat (LUM-093).
        executeurProvider.overrideWithValue(const ExecuteurDirect()),
        // Les données en mémoire (extrait de Marc) : l'écran livre et la
        // série se chargent comme dans l'application.
        coucheDonneesProvider.overrideWith(
          (ref) async => DataLayer(
            corpus: InMemoryCorpus.markSample(),
            events: InMemoryEventStore(),
            series: InMemorySeriesStore(),
            storage: 'mémoire',
            close: () async {},
          ),
        ),
        // L'extrait n'a pas assez de versets pour une série au sens de
        // PROG-07 : l'état du livre est fixé, niveau 1 ouvert.
        etatDuLivreProvider.overrideWith(
          (ref, idLivre) async => EtatLivre(
            idLivre: idLivre,
            versetsVus: 0,
            versetsEligibles: 138,
            pourcentage: 0,
            versetsDus: 0,
            revisionProposee: false,
            niveaux: const [
              EtatNiveau(
                niveau: 1,
                etat: LevelState.open,
                seriesValidees: 0,
                peutCommencer: true,
              ),
              EtatNiveau(niveau: 2, etat: LevelState.locked, seriesValidees: 0),
            ],
          ),
        ),
      ],
      child: const LumiereApp(),
    ),
  );
  await tester.pumpAndSettle();
  return routeur;
}

String adresseCourante(GoRouter routeur) =>
    routeur.routerDelegate.currentConfiguration.uri.toString();

void main() {
  const routes = {
    '/': 'Choisir un livre',
    '/livres': 'Livres',
    '/livre/Mark': 'Marc',
    '/livre/Mark/niveau/1/serie': 'Marc, niveau 1',
    '/livre/Mark/revision': 'Révision : Marc',
    '/parametres': 'Paramètres',
    '/a-propos': 'À propos',
    '/intro': 'Introduction',
    '/bible': 'TABLE DES LIVRES',
    '/bible/Mark/1': 'MARC 1',
  };

  for (final MapEntry(key: adresse, value: titre) in routes.entries) {
    testWidgets('$adresse affiche « $titre »', (tester) async {
      final routeur = await ouvrir(tester, adresse);
      expect(find.text(titre), findsOneWidget);
      expect(find.text('Page introuvable'), findsNothing);
      expect(adresseCourante(routeur), adresse);
    });
  }

  for (final adresse in [
    '/inconnue',
    '/livre/Mark/niveau/x/serie',
    '/livre/Mark/niveau/0/serie',
    '/livre/Xyz',
    '/livre/Xyz/niveau/1/serie',
    '/livre/Xyz/revision',
    '/bible/Xyz/1',
    '/bible/Mark/17',
    '/bible/Mark/x',
  ]) {
    testWidgets('$adresse affiche « Page introuvable »', (tester) async {
      await ouvrir(tester, adresse);
      expect(find.text('Page introuvable'), findsOneWidget);
    });
  }

  testWidgets('les boutons mènent de l\'accueil à une série', (tester) async {
    final routeur = await ouvrir(tester, '/');
    await tester.tap(find.text('Choisir un livre'));
    await tester.pumpAndSettle();
    expect(adresseCourante(routeur), '/livres');
    await tester.tap(find.text('Marc'));
    await tester.pumpAndSettle();
    expect(adresseCourante(routeur), '/livre/Mark');
    // Écran livre (LUM-096) : le niveau 1 est ouvert.
    await tester.tap(find.text('Nouvelle série'));
    await tester.pumpAndSettle();
    expect(adresseCourante(routeur), '/livre/Mark/niveau/1/serie');
  });

  testWidgets("le bouton retour remonte d'un niveau", (tester) async {
    final routeur = await ouvrir(tester, '/livre/Mark/niveau/1/serie');
    // Flèche de la barre d'application (BackButton de material_ui :
    // tester.pageBack() ne cherche que celui de l'ancien framework).
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(adresseCourante(routeur), '/livre/Mark');
    expect(find.text('Marc'), findsOneWidget);
    // Bouton « retour » du système Android.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(adresseCourante(routeur), '/');
  });

  group('audit design, point 1 : aucune page en construction ouverte depuis '
      'l\'accueil', () {
    testWidgets('l\'accueil ne mène ni à l\'introduction ni à « À propos »', (
      tester,
    ) async {
      await ouvrir(tester, '/');
      expect(find.text('Choisir un livre'), findsOneWidget);
      expect(find.text('Introduction'), findsNothing);
      expect(find.text('À propos'), findsNothing);
      // Les paramètres ont maintenant un vrai réglage (le thème jour ou
      // nuit) : ils sont ouverts à tous, depuis l'icône en haut à droite.
      await tester.tap(find.byTooltip('Paramètres'));
      await tester.pumpAndSettle();
      expect(find.text('Nuit'), findsOneWidget);
      expect(find.text('Cette page arrive bientôt.'), findsNothing);
    });

    testWidgets('une page pas encore faite parle à l\'utilisateur, pas au '
        'développeur', (tester) async {
      await ouvrir(tester, '/a-propos');
      expect(find.text('Cette page arrive bientôt.'), findsOneWidget);
      expect(find.textContaining('ticket'), findsNothing);
    });

    testWidgets('le bandeau du stockage conseille un export, et les '
        'paramètres le proposent', (tester) async {
      expect(
        AppLocalizationsFr().bandeauStockage,
        contains('exporter une sauvegarde depuis les paramètres'),
      );
      await ouvrir(tester, '/parametres');
      expect(find.text('Exporter ma progression'), findsOneWidget);
    });
  });
}
