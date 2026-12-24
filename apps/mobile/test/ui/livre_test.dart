// LUM-096 : l'écran livre. Un test par état de niveau (verrouillé, ouvert,
// en cours, terminé), le message qui explique comment ouvrir un niveau
// verrouillé, le score de la dernière série, « Continuer » ou « Nouvelle
// série », et le bouton de révision.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/l10n/gen/app_localizations_fr.dart';
import 'package:lumiere/livre/etat_livre.dart';
import 'package:lumiere/ui/livre/vue_livre.dart';
import 'package:material_ui/material_ui.dart';

EtatLivre livre(
  List<EtatNiveau> niveaux, {
  int dus = 0,
  bool revision = false,
}) => EtatLivre(
  idLivre: 'Mark',
  versetsVus: 37,
  versetsEligibles: 138,
  pourcentage: 26,
  niveaux: niveaux,
  versetsDus: dus,
  revisionProposee: revision,
);

class Appels {
  final List<int> series = [];
  int revisions = 0;
}

Future<Appels> afficher(WidgetTester tester, EtatLivre etat) async {
  final appels = Appels();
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
        body: VueLivre(
          etat: etat,
          onSerie: appels.series.add,
          onRevision: () => appels.revisions++,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return appels;
}

void main() {
  test('0, 1 ou plusieurs versets vus : en français, zéro est au singulier '
      'mais reste zéro', () {
    String progression(int vus) =>
        AppLocalizationsFr().livreProgression(vus, 650, 0);
    expect(progression(0), '0 verset vu sur 650 (0 %)');
    expect(progression(1), '1 verset vu sur 650 (0 %)');
    expect(progression(2), '2 versets vus sur 650 (0 %)');
  });

  testWidgets('progression du livre', (tester) async {
    await afficher(tester, livre(const []));
    expect(find.text('37 versets vus sur 138 (26 %)'), findsOneWidget);
    final barre = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(barre.value, closeTo(0.26, 1e-9));
  });

  group('un niveau par état', () {
    testWidgets('verrouillé : cadenas, et comment l\'ouvrir', (tester) async {
      final appels = await afficher(
        tester,
        livre(const [
          EtatNiveau(niveau: 2, etat: LevelState.locked, seriesValidees: 0),
        ]),
      );
      expect(find.text('Niveau 2'), findsOneWidget);
      expect(find.text('Verrouillé'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(
        find.text('Validez 2 séries du niveau précédent pour l\'ouvrir.'),
        findsOneWidget,
      );
      // Aucun bouton pour y jouer.
      expect(find.byType(FilledButton), findsNothing);
      expect(appels.series, isEmpty);
    });

    testWidgets('plusieurs verrouillés : comment ouvrir n\'est dit qu\'une '
        'fois', (tester) async {
      await afficher(
        tester,
        livre(const [
          EtatNiveau(niveau: 2, etat: LevelState.locked, seriesValidees: 0),
          EtatNiveau(niveau: 3, etat: LevelState.locked, seriesValidees: 0),
        ]),
      );
      expect(find.text('Verrouillé'), findsNWidgets(2));
      expect(find.textContaining('Validez 2 séries'), findsOneWidget);
    });

    testWidgets('ouvert : « Nouvelle série »', (tester) async {
      final appels = await afficher(
        tester,
        livre(const [
          EtatNiveau(
            niveau: 1,
            etat: LevelState.open,
            seriesValidees: 0,
            peutCommencer: true,
          ),
        ]),
      );
      expect(find.text('Ouvert'), findsOneWidget);
      expect(find.byIcon(Icons.lock_open), findsOneWidget);
      expect(find.text('Continuer'), findsNothing);
      await tester.tap(find.text('Nouvelle série'));
      expect(appels.series, [1]);
    });

    testWidgets('en cours, série commencée : « Continuer »', (tester) async {
      final appels = await afficher(
        tester,
        livre(const [
          EtatNiveau(
            niveau: 3,
            etat: LevelState.inProgress,
            seriesValidees: 1,
            enCours: SerieEnCours(repondues: 3, total: 10),
          ),
        ]),
      );
      expect(find.text('En cours'), findsOneWidget);
      expect(find.byIcon(Icons.timelapse), findsOneWidget);
      expect(find.text('Série en cours : question 4 sur 10.'), findsOneWidget);
      expect(find.text('Nouvelle série'), findsNothing);
      await tester.tap(find.text('Continuer'));
      expect(appels.series, [3]);
    });

    testWidgets('en cours, dernière série finie : son score, puis une '
        'nouvelle série', (tester) async {
      await afficher(
        tester,
        livre(const [
          EtatNiveau(
            niveau: 1,
            etat: LevelState.inProgress,
            seriesValidees: 1,
            peutCommencer: true,
            derniere: DerniereSerie(
              score: 8,
              total: 10,
              etat: SeriesState.passed,
            ),
          ),
        ]),
      );
      expect(find.text('Dernière série : 8/10, validée.'), findsOneWidget);
      expect(find.text('Nouvelle série'), findsOneWidget);
    });

    testWidgets('terminé : coche, plus de bouton', (tester) async {
      await afficher(
        tester,
        livre(const [
          EtatNiveau(
            niveau: 1,
            etat: LevelState.completed,
            seriesValidees: 2,
            derniere: DerniereSerie(
              score: 5,
              total: 10,
              etat: SeriesState.failed,
            ),
          ),
        ]),
      );
      expect(find.text('Terminé'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(
        find.text('Tous les versets de ce niveau sont vus.'),
        findsOneWidget,
      );
      expect(find.text('Dernière série : 5/10, non validée.'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
  });

  testWidgets('série abandonnée', (tester) async {
    await afficher(
      tester,
      livre(const [
        EtatNiveau(
          niveau: 1,
          etat: LevelState.inProgress,
          seriesValidees: 0,
          peutCommencer: true,
          derniere: DerniereSerie(
            score: 2,
            total: 10,
            etat: SeriesState.abandoned,
          ),
        ),
      ]),
    );
    expect(find.text('Dernière série : abandonnée.'), findsOneWidget);
  });

  testWidgets('où en sont les séries validées, tant que le niveau suivant est '
      'verrouillé', (tester) async {
    await afficher(
      tester,
      livre(const [
        EtatNiveau(
          niveau: 1,
          etat: LevelState.inProgress,
          seriesValidees: 1,
          peutCommencer: true,
        ),
        EtatNiveau(niveau: 2, etat: LevelState.locked, seriesValidees: 0),
      ]),
    );
    expect(
      find.text('Séries validées : 1 sur 2 pour ouvrir le niveau suivant.'),
      findsOneWidget,
    );
  });

  testWidgets('niveau suivant ouvert : la ligne des séries validées '
      'disparaît', (tester) async {
    await afficher(
      tester,
      livre(const [
        EtatNiveau(
          niveau: 1,
          etat: LevelState.inProgress,
          seriesValidees: 2,
          peutCommencer: true,
        ),
        EtatNiveau(
          niveau: 2,
          etat: LevelState.open,
          seriesValidees: 0,
          peutCommencer: true,
        ),
      ]),
    );
    expect(find.textContaining('Séries validées'), findsNothing);
    expect(find.text('Nouvelle série'), findsNWidgets(2));
  });

  testWidgets('le lecteur d\'écran annonce le niveau du bouton', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await afficher(
      tester,
      livre(const [
        EtatNiveau(
          niveau: 2,
          etat: LevelState.open,
          seriesValidees: 0,
          peutCommencer: true,
        ),
      ]),
    );
    expect(find.bySemanticsLabel('Niveau 2 : Nouvelle série'), findsOneWidget);
    semantics.dispose();
  });

  group('révision', () {
    testWidgets('proposée : le bouton, avec le nombre de versets dus', (
      tester,
    ) async {
      final appels = await afficher(
        tester,
        livre(const [], dus: 7, revision: true),
      );
      await tester.tap(find.text('Révision : 7 versets à revoir'));
      expect(appels.revisions, 1);
    });

    testWidgets('moins de 5 versets dus : pas de bouton', (tester) async {
      await afficher(tester, livre(const [], dus: 4));
      expect(find.textContaining('Révision'), findsNothing);
    });
  });
}
