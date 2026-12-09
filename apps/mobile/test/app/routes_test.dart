// LUM-090 : chaque route s'affiche, et le retour remonte d'un niveau.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/providers/routeur.dart';

Future<GoRouter> ouvrir(WidgetTester tester, String adresse) async {
  final routeur = creerRouteur(adresseInitiale: adresse);
  addTearDown(routeur.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [routeurProvider.overrideWithValue(routeur)],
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
    '/': 'Bienvenue dans Lumière',
    '/livres': 'Livres',
    '/livre/Mark': 'Marc',
    '/livre/Mark/niveau/1/serie': 'Série : Marc, niveau 1',
    '/livre/Mark/revision': 'Révision : Marc',
    '/parametres': 'Paramètres',
    '/a-propos': 'À propos',
    '/intro': 'Introduction',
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
    await tester.tap(find.text('Niveau 1'));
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
}
