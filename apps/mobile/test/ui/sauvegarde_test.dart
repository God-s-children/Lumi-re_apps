// LUM-100 : exporter et importer depuis les paramètres.
import 'dart:typed_data';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/sauvegarde/fichiers.dart';
import 'package:lumiere/sauvegarde/sauvegarde.dart';
import 'package:lumiere/ui/widgets/section_sauvegarde.dart';
import 'package:material_ui/material_ui.dart';

class _FauxFichiers extends Fichiers {
  Uint8List? donne;
  String? nom;
  Uint8List? aChoisir;
  bool enPanne = false;

  @override
  Future<void> donner(Uint8List octets, String nom) async {
    if (enPanne) throw StateError('panne');
    donne = octets;
    this.nom = nom;
  }

  @override
  Future<Uint8List?> choisir() async => aChoisir;
}

JournalEvent reponse(int n) => JournalEvent.answer(
  eventId: 'reponse-$n',
  profileId: 'profil',
  deviceId: 'appareil',
  occurredAt: DateTime.utc(2026, 12, 1, 8, n),
  corpusVersion: '0.1.1',
  generatorVersion: '3',
  seriesId: 'serie',
  seriesKind: SeriesKind.discovery,
  bookId: 'Mark',
  level: 1,
  fingerprint: 'fp-$n',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: ['Mark.1.$n'],
  status: AnswerStatus.correct,
);

void main() {
  late _FauxFichiers fichiers;
  late InMemoryEventStore journal;

  Future<void> monter(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fichiersProvider.overrideWithValue(fichiers),
          coucheDonneesProvider.overrideWith(
            (ref) async => DataLayer(
              corpus: InMemoryCorpus.markSample(),
              events: journal,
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
          // Dans une liste, comme dans les paramètres.
          home: Scaffold(body: ListView(children: const [SectionSauvegarde()])),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    await tester.tap(find.text(texte));
    await tester.pumpAndSettle();
  }

  setUp(() {
    fichiers = _FauxFichiers();
    journal = InMemoryEventStore([reponse(1), reponse(2)]);
  });

  testWidgets('exporter donne un fichier relisible, avec son nom', (
    tester,
  ) async {
    await monter(tester);
    await toucher(tester, 'Exporter ma progression');
    expect(lireSauvegarde(fichiers.donne!), [reponse(1), reponse(2)]);
    expect(
      fichiers.nom,
      matches(RegExp(r'^lumiere-sauvegarde-\d{4}-\d\d-\d\d\.json\.gz$')),
    );
  });

  testWidgets('importer ajoute les réponses et dit combien', (tester) async {
    fichiers.aChoisir = exporterSauvegarde([
      for (var n = 2; n <= 5; n++) reponse(n),
    ], date: DateTime.utc(2026, 12, 13));
    await monter(tester);
    await toucher(tester, 'Importer une sauvegarde');
    expect(find.text('3 réponses ajoutées.'), findsOneWidget);
    expect(await journal.all(), hasLength(5));
  });

  testWidgets('un mauvais fichier est refusé sans rien changer', (
    tester,
  ) async {
    fichiers.aChoisir = Uint8List.fromList([1, 2, 3]);
    await monter(tester);
    await toucher(tester, 'Importer une sauvegarde');
    expect(find.textContaining('Rien n\'a changé'), findsOneWidget);
    expect(await journal.all(), hasLength(2));
  });

  testWidgets('renoncer au choix du fichier ne dit rien', (tester) async {
    await monter(tester);
    await toucher(tester, 'Importer une sauvegarde');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('un export en panne le dit, et se relance', (tester) async {
    fichiers.enPanne = true;
    await monter(tester);
    await toucher(tester, 'Exporter ma progression');
    expect(find.textContaining('n\'a pas pu être créée'), findsOneWidget);
    fichiers.enPanne = false;
    await toucher(tester, 'Exporter ma progression');
    expect(fichiers.donne, isNotNull);
  });

  testWidgets('au lecteur d\'écran, le titre est un nœud à part', (
    tester,
  ) async {
    final semantique = tester.ensureSemantics();
    await monter(tester);
    final titre = tester.getSemantics(find.text('Sauvegarde'));
    expect(titre.label, 'Sauvegarde');
    expect(titre.childrenCount, 0);
    semantique.dispose();
  });
}
