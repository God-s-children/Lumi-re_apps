// LUM-098 : l'écran de bilan d'une série (section 4.6 a). Score, validée
// ou non avec le seuil, pourcentage du livre avant et après, palier et
// niveaux, 2 encouragements au plus. Le résultat se lit sans les couleurs.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/ui/bilan/vue_bilan.dart';
import 'package:material_ui/material_ui.dart';

const SeriesReport validee = SeriesReport(
  seriesId: 's1',
  bookId: 'Mark',
  kind: SeriesKind.discovery,
  level: 1,
  seriesIndex: 1,
  score: 7,
  total: 10,
  thresholdPercent: 60,
  state: SeriesState.passed,
  percentBefore: 20,
  percentAfter: 27,
  newMilestones: [25],
  unlockedLevels: [2],
  completedLevels: [1],
);

const Encouragement palier = Encouragement(
  messageId: 'coverage_milestone_01',
  trigger: EncouragementTrigger.coverageMilestone,
  text: 'Vous avez étudié 27 % de l’Évangile selon Marc.',
);

const Encouragement niveau = Encouragement(
  messageId: 'level_unlocked_01',
  trigger: EncouragementTrigger.levelUnlocked,
  text: 'Le niveau 2 est ouvert.',
);

Future<bool> afficherBilan(
  WidgetTester tester,
  SeriesReport report, {
  List<Encouragement> messages = const [],
}) async {
  var retour = false;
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
        body: VueBilan(
          report: report,
          bookName: 'Marc',
          messages: messages,
          onBack: () => retour = true,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Revenir au livre'));
  return retour;
}

void main() {
  testWidgets('série validée : score, seuil, pourcentage avant et après', (
    tester,
  ) async {
    final retour = await afficherBilan(tester, validee);
    expect(find.text('Bilan de la série'), findsOneWidget);
    expect(find.text('7/10 bonnes réponses'), findsOneWidget);
    expect(find.text('Série validée'), findsOneWidget);
    expect(find.byIcon(Icons.verified), findsOneWidget);
    expect(
      find.text('Pour valider : 6 bonnes réponses sur 10 (seuil de 60 %).'),
      findsOneWidget,
    );
    expect(
      find.text('Marc : 20 % avant cette série, 27 % maintenant.'),
      findsOneWidget,
    );
    final barre = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(barre.value, closeTo(0.27, 1e-9));
    expect(retour, isTrue);
  });

  testWidgets('grand livre, pourcentage inchangé : le bilan compte les versets '
      '(LUM-173)', (tester) async {
    Future<void> bilan(int nouveaux) => afficherBilan(
      tester,
      SeriesReport(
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
        percentAfter: 0,
        newVerses: nouveaux,
        seenVerses: 12,
        eligibleVerses: 2000,
      ),
    );
    await bilan(10);
    expect(
      find.text(
        'Marc : 10 nouveaux versets vus dans cette série. '
        'Vous en avez vu 12 sur 2000.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('0 % avant'), findsNothing);
    await bilan(1);
    expect(find.textContaining('1 nouveau verset vu dans'), findsOneWidget);
    // Rien de nouveau : la phrase habituelle.
    await bilan(0);
    expect(find.textContaining('0 % avant'), findsOneWidget);
  });

  testWidgets('série non validée : une autre icône et un autre mot', (
    tester,
  ) async {
    await afficherBilan(
      tester,
      const SeriesReport(
        seriesId: 's1',
        bookId: 'Mark',
        kind: SeriesKind.discovery,
        level: 4,
        seriesIndex: 0,
        score: 6,
        total: 10,
        thresholdPercent: 70,
        state: SeriesState.failed,
        percentBefore: 0,
        percentAfter: 8,
      ),
    );
    expect(find.text('Série non validée'), findsOneWidget);
    expect(find.byIcon(Icons.replay), findsOneWidget);
    expect(find.byIcon(Icons.verified), findsNothing);
    expect(
      find.text('Pour valider : 7 bonnes réponses sur 10 (seuil de 70 %).'),
      findsOneWidget,
    );
    // Ni palier ni niveau : aucune ligne pour eux.
    expect(find.textContaining('Palier'), findsNothing);
    expect(find.textContaining('Niveau'), findsNothing);
  });

  testWidgets('le seuil s\'arrondit au-dessus (7 questions à 70 %)', (
    tester,
  ) async {
    await afficherBilan(
      tester,
      const SeriesReport(
        seriesId: 's1',
        bookId: 'Mark',
        kind: SeriesKind.discovery,
        level: 5,
        seriesIndex: 0,
        score: 5,
        total: 7,
        thresholdPercent: 70,
        state: SeriesState.passed,
        percentBefore: 0,
        percentAfter: 5,
      ),
    );
    // 70 % de 7 = 4,9 : il faut 5 bonnes réponses.
    expect(
      find.text('Pour valider : 5 bonnes réponses sur 7 (seuil de 70 %).'),
      findsOneWidget,
    );
  });

  testWidgets('palier, niveau ouvert et niveau terminé', (tester) async {
    await afficherBilan(tester, validee);
    expect(find.text('Palier atteint : 25 % du livre.'), findsOneWidget);
    expect(find.text('Niveau 2 ouvert.'), findsOneWidget);
    expect(
      find.text('Niveau 1 terminé : tous ses versets sont vus.'),
      findsOneWidget,
    );
  });

  testWidgets('les encouragements choisis, dans leur ordre', (tester) async {
    await afficherBilan(tester, validee, messages: [palier, niveau]);
    expect(find.text(palier.text), findsOneWidget);
    expect(find.text(niveau.text), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(palier.text)).dy,
      lessThan(tester.getTopLeft(find.text(niveau.text)).dy),
    );
  });

  testWidgets('sans message relu, le bilan s\'affiche sans encouragement', (
    tester,
  ) async {
    await afficherBilan(tester, validee);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('révision : pas de seuil, « Révision terminée »', (tester) async {
    await afficherBilan(tester, validee.copyWithKind(SeriesKind.review));
    expect(find.text('Révision terminée'), findsOneWidget);
    expect(find.textContaining('Pour valider'), findsNothing);
  });
}

extension on SeriesReport {
  SeriesReport copyWithKind(SeriesKind kind) => SeriesReport(
    seriesId: seriesId,
    bookId: bookId,
    kind: kind,
    level: level,
    seriesIndex: seriesIndex,
    score: score,
    total: total,
    thresholdPercent: thresholdPercent,
    state: state,
    percentBefore: percentBefore,
    percentAfter: percentAfter,
  );
}
