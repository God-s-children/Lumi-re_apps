// LUM-102 : l'introduction s'affiche au premier lancement seulement.
import 'dart:async';

import 'package:domain/config/parametres.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/routeur.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const accueil = 'Choisir un livre';
const page1 = 'La Bible, en questions';
const page2 = 'Ce qui échappe revient';
const page3 = 'Aucun compte à créer';

void main() {
  Future<SharedPreferences> preferences(Map<String, Object> valeurs) {
    SharedPreferences.setMockInitialValues(valeurs);
    return SharedPreferences.getInstance();
  }

  /// Lance l'application, avec son vrai routeur.
  Future<void> lancer(
    WidgetTester tester,
    SharedPreferences? prefs, {
    String? adresse,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          preferencesProvider.overrideWithValue(prefs),
          if (adresse != null)
            routeurProvider.overrideWith(
              (ref) => creerRouteur(
                adresseInitiale: adresse,
                introAVoir: () => !ref.read(introVueProvider),
              ),
            ),
          coucheDonneesProvider.overrideWith(
            (ref) async => DataLayer(
              corpus: InMemoryCorpus.markSample(),
              events: InMemoryEventStore(),
              series: InMemorySeriesStore(),
              storage: 'mémoire',
              close: () async {},
            ),
          ),
        ],
        child: const LumiereApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Comme sur le Web : les pages attendent [donnees].
  Future<void> lancerSurLeWeb(
    WidgetTester tester,
    SharedPreferences prefs,
    Future<DataLayer> donnees, {
    String adresse = '/',
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(prefs),
          attendreDonneesProvider.overrideWithValue(true),
          routeurProvider.overrideWith(
            (ref) => creerRouteur(
              adresseInitiale: adresse,
              introAVoir: () => !ref.read(introVueProvider),
            ),
          ),
          coucheDonneesProvider.overrideWith((ref) => donnees),
        ],
        child: const LumiereApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    await tester.tap(find.text(texte));
    await tester.pumpAndSettle();
  }

  group('Web, pendant le téléchargement du corpus (LUM-112)', () {
    const chargement = 'Préparation des versets…';

    testWidgets('l\'introduction se lit, puis l\'accueil attend les données', (
      tester,
    ) async {
      final donnees = Completer<DataLayer>();
      await lancerSurLeWeb(tester, await preferences({}), donnees.future);
      expect(find.text(page1), findsOneWidget);
      expect(find.text(chargement), findsNothing);

      await tester.tap(find.text('Passer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(chargement), findsOneWidget);
      expect(find.text(accueil), findsNothing);

      donnees.complete(
        DataLayer(
          corpus: InMemoryCorpus.markSample(),
          events: InMemoryEventStore(),
          series: InMemorySeriesStore(),
          storage: 'mémoire',
          close: () async {},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(accueil), findsOneWidget);
    });

    testWidgets('introduction déjà vue, ou lien direct : l\'attente', (
      tester,
    ) async {
      final jamais = Completer<DataLayer>().future;
      final vue = await preferences({IntroVue.cle: true});
      await lancerSurLeWeb(tester, vue, jamais);
      expect(find.text(chargement), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      final neuve = await preferences({});
      await lancerSurLeWeb(tester, neuve, jamais, adresse: '/livre/Mark');
      expect(find.text(chargement), findsOneWidget);
    });
  });

  testWidgets('au premier lancement, trois pages, puis l\'accueil', (
    tester,
  ) async {
    final prefs = await preferences({});
    await lancer(tester, prefs);
    expect(find.text(page1), findsOneWidget);
    expect(find.text(accueil), findsNothing);
    await toucher(tester, 'Suivant');
    expect(find.text(page2), findsOneWidget);
    for (final jours in leitnerIntervalsDays) {
      expect(find.text('$jours'), findsOneWidget);
    }
    await toucher(tester, 'Suivant');
    expect(find.text(page3), findsOneWidget);
    expect(find.textContaining('exportez'), findsOneWidget);
    expect(find.text('Passer').hitTestable(), findsNothing);
    await toucher(tester, 'Commencer');
    expect(find.text(accueil), findsOneWidget);

    // Au lancement suivant, l'accueil s'ouvre directement.
    await lancer(tester, prefs);
    expect(find.text(page1), findsNothing);
    expect(find.text(accueil), findsOneWidget);
  });

  testWidgets('« Passer » mène à l\'accueil et se retient', (tester) async {
    final prefs = await preferences({});
    await lancer(tester, prefs);
    await toucher(tester, 'Passer');
    expect(find.text(accueil), findsOneWidget);
    await lancer(tester, prefs);
    expect(find.text(accueil), findsOneWidget);
  });

  testWidgets('le retour d\'Android remonte d\'une page, puis passe', (
    tester,
  ) async {
    final prefs = await preferences({});
    await lancer(tester, prefs);
    await toucher(tester, 'Suivant');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(page1), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(accueil), findsOneWidget);
    expect(prefs.getBool(IntroVue.cle), isTrue);
  });

  testWidgets('une autre adresse s\'ouvre sans l\'introduction', (
    tester,
  ) async {
    await lancer(tester, await preferences({}), adresse: '/supprimer-compte');
    expect(find.text(page1), findsNothing);
    expect(find.textContaining('s\'utilise sans compte'), findsOneWidget);
  });

  testWidgets('sans préférences, pas d\'introduction : elle reviendrait '
      'à chaque fois', (tester) async {
    await lancer(tester, null);
    expect(find.text(accueil), findsOneWidget);
  });

  testWidgets('les pages tiennent sur un petit écran, texte au double', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await lancer(tester, await preferences({}));
    await toucher(tester, 'Suivant');
    await toucher(tester, 'Suivant');
    expect(find.text('Commencer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
