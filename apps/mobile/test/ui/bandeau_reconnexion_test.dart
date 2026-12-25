// LUM-166 : quand le serveur a fermé la session, l'accueil le dit.
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/routeur.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:material_ui/material_ui.dart';

const _connectee = SessionCompte(
  compteId: 'id-alice',
  proprietaire: 'id-alice',
  accessToken: 'acces',
  refreshToken: 'renouvellement',
  indicateur: 'Synchronisé',
);

void main() {
  late ProviderContainer app;

  Future<void> ouvrir(WidgetTester tester, [SessionCompte? session]) async {
    final routeur = creerRouteur(adresseInitiale: '/');
    addTearDown(routeur.dispose);
    app = ProviderContainer(
      overrides: [
        routeurProvider.overrideWithValue(routeur),
        coucheDonneesProvider.overrideWith(
          (ref) async => DataLayer(
            corpus: InMemoryCorpus.markSample(),
            events: InMemoryEventStore(),
            series: InMemorySeriesStore(),
            storage: 'mémoire',
            close: () async {},
          ),
        ),
        adresseApiProvider.overrideWithValue('https://api.exemple'),
        // Le serveur ne connaît plus ni le jeton, ni son renouvellement.
        clientHttpProvider.overrideWithValue(
          MockClient((_) async => http.Response('{}', 401)),
        ),
      ],
    );
    addTearDown(app.dispose);
    if (session != null) {
      await app.read(sessionCompteProvider.notifier).remplacer(session);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(container: app, child: const LumiereApp()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> perdreLaSession(WidgetTester tester) async {
    await tester.runAsync(app.read(synchroniseurProvider).passer);
    await tester.pumpAndSettle();
  }

  final bandeau = find.textContaining('Votre compte est déconnecté');

  testWidgets('session refusée par le serveur : le bandeau mène au compte', (
    tester,
  ) async {
    await ouvrir(tester, _connectee);
    await perdreLaSession(tester);
    expect(app.read(sessionCompteProvider).aReconnecter, isTrue);
    expect(bandeau, findsOneWidget);

    await tester.ensureVisible(find.text('Se reconnecter'));
    await tester.tap(find.text('Se reconnecter'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Votre session a pris fin.'), findsOneWidget);
    expect(find.text('Se connecter avec Google'), findsOneWidget);
  });

  testWidgets('« Plus tard » ferme le bandeau ; il revient à la prochaine '
      'coupure', (tester) async {
    await ouvrir(tester, _connectee);
    await perdreLaSession(tester);
    await tester.ensureVisible(find.text('Plus tard'));
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();
    expect(bandeau, findsNothing);

    final session = app.read(sessionCompteProvider.notifier);
    await session.remplacer(_connectee);
    await tester.pumpAndSettle();
    expect(bandeau, findsNothing);
    await perdreLaSession(tester);
    expect(bandeau, findsOneWidget);
  });

  testWidgets('jamais connecté, ou déconnecté par choix : pas de bandeau', (
    tester,
  ) async {
    await ouvrir(tester);
    expect(bandeau, findsNothing);
    final session = app.read(sessionCompteProvider.notifier);
    await session.remplacer(_connectee);
    await session.deconnecter();
    await tester.pumpAndSettle();
    expect(bandeau, findsNothing);
  });

  for (final nuit in [false, true]) {
    testWidgets('petit téléphone, texte à 200 %, ${nuit ? 'nuit' : 'jour'} : '
        'rien ne déborde', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = nuit
            ? Brightness.dark
            : Brightness.light;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await ouvrir(tester, _connectee);
      await perdreLaSession(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.ensureVisible(find.text('Se reconnecter'));
      await tester.tap(find.text('Se reconnecter'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Votre session a pris fin.'), findsOneWidget);
    });
  }
}
