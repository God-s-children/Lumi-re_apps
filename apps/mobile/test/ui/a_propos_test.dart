// LUM-102 : les mentions de « À propos », et les versions affichées.
import 'dart:io';

import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/ui/screens/ecran_a_propos.dart';
import 'package:material_ui/material_ui.dart';

/// Le texte cité (« > … ») dans une fiche de licence de `data/source`.
String mentionDemandee(String fiche) =>
    File('../../data/source/$fiche')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('> '))
        .substring(2)
        .trim();

void main() {
  Future<String> monter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    final corpus = InMemoryCorpus.markSample();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const EcranAPropos(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (await corpus.manifest()).corpusVersion;
  }

  testWidgets('les mentions sont celles des fiches de licence', (tester) async {
    await monter(tester);
    expect(find.text(mentionDemandee('fraLSG/LICENCE.md')), findsOneWidget);
    expect(find.text(mentionDemandee('openbible/LICENCE.md')), findsOneWidget);
    expect(find.textContaining('Segond 1910, domaine public'), findsOneWidget);
    expect(find.textContaining('licence CC-BY'), findsOneWidget);
  });

  testWidgets('les versions et la politique de confidentialité', (
    tester,
  ) async {
    final corpus = await monter(tester);
    expect(find.textContaining(versionApplication), findsOneWidget);
    expect(find.textContaining(': $corpus'), findsOneWidget);
    expect(find.text('Politique de confidentialité'), findsOneWidget);
    expect(find.textContaining('s\'utilise sans compte'), findsOneWidget);
  });

  test('la version affichée est celle de pubspec.yaml', () {
    final ligne = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(
      ligne.split(':').last.trim(),
      '$versionApplication+$buildApplication',
    );
  });

  testWidgets('les licences des bibliothèques s\'ouvrent', (tester) async {
    await monter(tester);
    await tester.tap(find.textContaining('Licences des bibliothèques'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
