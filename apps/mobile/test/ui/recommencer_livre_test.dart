// LUM-102 (PROG-12) : recommencer un livre, après deux confirmations.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/ui/widgets/recommencer_livre.dart';
import 'package:material_ui/material_ui.dart';

JournalEvent reponse(DateTime date) => JournalEvent.answer(
  eventId: 'reponse-${date.microsecondsSinceEpoch}',
  profileId: 'profil',
  deviceId: 'appareil',
  occurredAt: date,
  corpusVersion: '0.1.1',
  generatorVersion: '3',
  seriesId: 'serie',
  seriesKind: SeriesKind.discovery,
  bookId: 'Mark',
  level: 1,
  fingerprint: 'fp',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: const ['Mark.1.1'],
  status: AnswerStatus.incorrect,
);

void main() {
  late InMemoryEventStore journal;

  DataLayer donnees() => DataLayer(
    corpus: InMemoryCorpus.markSample(),
    events: journal,
    series: InMemorySeriesStore(),
    storage: 'mémoire',
    close: () async {},
  );

  Future<void> monter(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coucheDonneesProvider.overrideWith((ref) async => donnees()),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: RecommencerLivre()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    await tester.tap(find.text(texte));
    await tester.pumpAndSettle();
  }

  Future<BookState> marc() => donnees().events.etatDuLivre('Mark');

  setUp(() {
    journal = InMemoryEventStore([reponse(DateTime.utc(2026, 12, 1))]);
  });

  testWidgets('deux confirmations, puis le livre repart de zéro', (
    tester,
  ) async {
    await monter(tester);
    await toucher(tester, 'Recommencer un livre');
    await toucher(tester, 'Marc');
    expect(find.text('Recommencer Marc\u00a0?'), findsOneWidget);
    await toucher(tester, 'Continuer');
    expect(find.text('Effacer Marc pour de bon\u00a0?'), findsOneWidget);
    expect(await journal.all(), hasLength(1));
    await toucher(tester, 'Effacer');
    expect(find.text('Marc repart de zéro.'), findsOneWidget);
    expect((await journal.all()).last, isA<BookResetEvent>());
    expect((await marc()).seen, isEmpty);
    expect((await marc()).revision, isEmpty);
  });

  testWidgets('annuler, à chaque étape, ne change rien', (tester) async {
    await monter(tester);
    await toucher(tester, 'Recommencer un livre');
    await toucher(tester, 'Marc');
    await toucher(tester, 'Annuler');
    await toucher(tester, 'Recommencer un livre');
    await toucher(tester, 'Marc');
    await toucher(tester, 'Continuer');
    await toucher(tester, 'Annuler');
    expect(await journal.all(), hasLength(1));
  });

  testWidgets('sans livre commencé, le dit', (tester) async {
    journal = InMemoryEventStore();
    await monter(tester);
    await toucher(tester, 'Recommencer un livre');
    expect(find.textContaining('encore commencé aucun livre'), findsOneWidget);
  });

  test('une horloge qui a reculé n\'empêche pas la remise à zéro', () async {
    journal = InMemoryEventStore([reponse(DateTime.utc(2027, 3))]);
    await recommencerLivre(
      donnees(),
      'Mark',
      maintenant: DateTime.utc(2026, 12, 22),
    );
    expect((await marc()).seen, isEmpty);
  });

  test('une ancienne sauvegarde importée ensuite ne rend rien', () async {
    await recommencerLivre(
      donnees(),
      'Mark',
      maintenant: DateTime.utc(2026, 12, 22),
    );
    await journal.append(reponse(DateTime.utc(2026, 12, 2)));
    expect((await marc()).seen, isEmpty);
  });
}
