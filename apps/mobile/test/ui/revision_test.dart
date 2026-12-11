// LUM-099 : l'interface de la révision. Critères : elle n'apparaît que
// lorsqu'au moins 5 versets sont dus ; son bilan lui est propre (les
// boîtes, pas de validation).
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/providers/calcul.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/jeu.dart';
import 'package:lumiere/providers/routeur.dart';
import 'package:lumiere/ui/bilan/vue_bilan.dart';
import 'package:material_ui/material_ui.dart';

import '../series/revision_support.dart';

/// Ouvre l'application à [adresse], avec [manques] versets manqués il y a
/// deux jours (ils sont donc dus).
Future<GoRouter> ouvrir(
  WidgetTester tester,
  String adresse, {
  required int manques,
  SeriesGenerator? generateur,
}) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final journal = InMemoryEventStore();
  final avantHier = DateTime.now().toUtc().subtract(const Duration(days: 2));
  await journal.appendAll([
    for (final v in cinqVersets.take(manques)) reponseFausse(v, avantHier),
  ]);
  final routeur = creerRouteur(adresseInitiale: adresse);
  addTearDown(routeur.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routeurProvider.overrideWithValue(routeur),
        // Les tests de widgets tournent sur une horloge simulée : pas de
        // vrai isolat (LUM-093).
        executeurProvider.overrideWithValue(const ExecuteurDirect()),
        coucheDonneesProvider.overrideWith(
          (ref) async => DataLayer(
            corpus: InMemoryCorpus.markSample(),
            events: journal,
            series: InMemorySeriesStore(),
            storage: 'mémoire',
            close: () async {},
          ),
        ),
        generateurProvider.overrideWithValue(
          generateur ?? GenerateurRevision(),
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

Future<void> afficherBilan(WidgetTester tester, SeriesReport report) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: VueBilan(report: report, bookName: 'Marc', onBack: () {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

SeriesReport bilanRevision({
  int avancent = 0,
  int acquis = 0,
  int retour = 0,
}) => SeriesReport(
  seriesId: 'r1',
  bookId: 'Mark',
  kind: SeriesKind.review,
  level: 1,
  seriesIndex: 0,
  score: avancent + acquis,
  total: avancent + acquis + retour,
  thresholdPercent: 60,
  state: SeriesState.passed,
  percentBefore: 40,
  percentAfter: 40,
  advancedVerses: avancent,
  masteredVerses: acquis,
  backToFirstBoxVerses: retour,
);

void main() {
  group('la révision n\'apparaît qu\'à partir de 5 versets dus', () {
    testWidgets('accueil, 4 versets dus : rien', (tester) async {
      await ouvrir(tester, '/', manques: 4);
      expect(find.textContaining('à revoir'), findsNothing);
    });

    testWidgets('accueil, 5 versets dus : « Marc : 5 versets à revoir »', (
      tester,
    ) async {
      final routeur = await ouvrir(tester, '/', manques: 5);
      await tester.tap(find.text('Marc : 5 versets à revoir'));
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/livre/Mark/revision');
      expect(find.text('Révision : Marc'), findsOneWidget);
    });

    testWidgets('écran livre, 5 versets dus : le bouton de révision', (
      tester,
    ) async {
      final routeur = await ouvrir(tester, '/livre/Mark', manques: 5);
      await tester.tap(find.text('Révision : 5 versets à revoir'));
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/livre/Mark/revision');
    });

    testWidgets('écran livre, 4 versets dus : pas de bouton', (tester) async {
      await ouvrir(tester, '/livre/Mark', manques: 4);
      expect(find.textContaining('Révision'), findsNothing);
    });

    testWidgets('adresse de révision ouverte sans assez de versets : un '
        'message, pas de question', (tester) async {
      await ouvrir(tester, '/livre/Mark/revision', manques: 4);
      expect(
        find.text(
          'Pas de révision à proposer pour l\'instant : il faut au moins '
          '5 versets à revoir.',
        ),
        findsOneWidget,
      );
      expect(find.text('Valider'), findsNothing);
    });
  });

  testWidgets('versets dus, mais plus de question nouvelle : le message le '
      'dit', (tester) async {
    // Le faux générateur du domaine refuse de reposer une question déjà
    // posée : on lui fait croire que toutes l'ont été.
    await ouvrir(
      tester,
      '/livre/Mark/revision',
      manques: 5,
      generateur: _SansQuestion(),
    );
    expect(
      find.text(
        'Pas de nouvelle question à poser sur ces versets pour l\'instant. '
        'Ils restent à revoir.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('il faut au moins'), findsNothing);
  });

  testWidgets('la révision réutilise l\'écran question', (tester) async {
    await ouvrir(tester, '/livre/Mark/revision', manques: 5);
    expect(find.text('Révision : Marc'), findsOneWidget);
    // Première des 5 questions, avec le bouton pour abandonner.
    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('Valider'), findsOneWidget);
    expect(find.text('Abandonner'), findsOneWidget);
  });

  group('bilan propre à la révision', () {
    testWidgets('les boîtes, sans validation ni seuil ni pourcentage', (
      tester,
    ) async {
      await afficherBilan(
        tester,
        bilanRevision(avancent: 4, acquis: 1, retour: 2),
      );
      expect(find.text('Révision terminée'), findsOneWidget);
      expect(find.text('5/7 bonnes réponses'), findsOneWidget);
      expect(
        find.text(
          '4 versets avancent d\'une boîte : vous les reverrez plus tard.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('1 verset est acquis : il sort des révisions.'),
        findsOneWidget,
      );
      expect(
        find.text('2 versets repartent en boîte 1 : vous les reverrez demain.'),
        findsOneWidget,
      );
      expect(find.textContaining('validée'), findsNothing);
      expect(find.textContaining('Pour valider'), findsNothing);
      expect(find.textContaining('avant cette série'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('un seul verset : au singulier', (tester) async {
      await afficherBilan(tester, bilanRevision(avancent: 1, retour: 1));
      expect(
        find.text('1 verset avance d\'une boîte : vous le reverrez plus tard.'),
        findsOneWidget,
      );
      expect(
        find.text('1 verset repart en boîte 1 : vous le reverrez demain.'),
        findsOneWidget,
      );
      expect(find.textContaining('acquis'), findsNothing);
    });

    testWidgets('aucun verset n\'avance : le bilan le dit', (tester) async {
      await afficherBilan(tester, bilanRevision(retour: 5));
      expect(
        find.text('Aucun verset n\'avance de boîte cette fois.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('bilan de découverte : les versets manqués iront en révision', (
    tester,
  ) async {
    await afficherBilan(
      tester,
      const SeriesReport(
        seriesId: 's1',
        bookId: 'Mark',
        kind: SeriesKind.discovery,
        level: 1,
        seriesIndex: 0,
        score: 7,
        total: 10,
        thresholdPercent: 60,
        state: SeriesState.passed,
        percentBefore: 0,
        percentAfter: 7,
        backToFirstBoxVerses: 3,
      ),
    );
    expect(
      find.text(
        '3 versets manqués : vous les reverrez en révision dès demain.',
      ),
      findsOneWidget,
    );
    expect(find.text('Série validée'), findsOneWidget);
  });
}

/// Un générateur qui n'a plus aucune question à proposer.
class _SansQuestion implements SeriesGenerator {
  @override
  String get version => 'test';

  @override
  Future<Series?> buildSeries(SeriesRequest request) async => null;
}
