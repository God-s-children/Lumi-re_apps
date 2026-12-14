// Outils des tests de la lecture de la Bible : un corpus en mémoire tiré du
// corpus embarqué (le vrai texte de la Segond 1910), et l'application montée
// sur ce corpus à une adresse donnée.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/providers/calcul.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/routeur.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../calcul/support.dart';

/// Les chapitres dont les tests lisent le texte.
const chapitresLus = [
  ('Gen', 1),
  ('Gen', 2),
  ('Ps', 1),
  ('Ps', 22),
  ('Ps', 23),
  ('Ps', 24),
  ('Mal', 4),
  ('Matt', 1),
  ('Rev', 1),
  ('Rev', 22),
];

/// Les 66 livres et tous leurs chapitres, avec le texte des
/// [chapitresLus] : lus une fois dans le corpus embarqué, au début du
/// fichier de test (`setUpAll`).
Future<InMemoryCorpus> corpusDeLecture() async {
  final donnees = await ouvrirDonnees();
  final c = donnees.corpus;
  final livres = await c.books();
  return InMemoryCorpus(
    manifest: await c.manifest(),
    categories: await c.categories(),
    books: livres,
    chapters: [for (final l in livres) ...await c.chapters(l.id)],
    verses: [
      for (final (livre, chapitre) in chapitresLus)
        ...await c.chapterVerses(livre, chapitre),
    ],
  );
}

String adresseCourante(GoRouter routeur) =>
    routeur.routerDelegate.currentConfiguration.uri.toString();

/// Monte l'application sur [corpus] à [adresse].
Future<GoRouter> ouvrirBible(
  WidgetTester tester,
  CorpusRepository corpus,
  String adresse, {
  SharedPreferences? preferences,
  bool settle = true,
}) async {
  final routeur = creerRouteur(adresseInitiale: adresse);
  addTearDown(routeur.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routeurProvider.overrideWithValue(routeur),
        executeurProvider.overrideWithValue(const ExecuteurDirect()),
        preferencesProvider.overrideWithValue(preferences),
        coucheDonneesProvider.overrideWith(
          (ref) async => DataLayer(
            corpus: corpus,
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
  if (settle) await tester.pumpAndSettle();
  return routeur;
}

/// Une fenêtre de [largeur] × [hauteur] pixels logiques.
void fenetre(WidgetTester tester, double largeur, double hauteur) {
  tester.view.physicalSize = Size(largeur, hauteur);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// « Réduire les animations », comme le réglage d'accessibilité du
/// système.
void sansAnimations(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
