// LUM-095 : le catalogue des livres. Les catégories dans leur ordre, les
// livres dans l'ordre canonique, les pourcentages d'après un journal
// factice, le badge « Couvert » et les versets à revoir ; puis les 66 livres
// du corpus embarqué.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/livre/catalogue.dart';
import 'package:lumiere/ui/catalogue/vue_catalogue.dart';
import 'package:material_ui/material_ui.dart';

import '../calcul/support.dart';

const pentateuque = Category(
  id: 'pentateuque',
  name: 'Pentateuque',
  testament: Testament.oldTestament,
  rank: 1,
);
const evangiles = Category(
  id: 'evangiles',
  name: 'Évangiles',
  testament: Testament.newTestament,
  rank: 5,
);

Book livre(String id, int rang, String nom, String categorie) => Book(
  id: id,
  rank: rang,
  shortName: nom,
  longName: nom,
  nominalForm: nom,
  genitiveForm: nom,
  testament: categorie == 'evangiles'
      ? Testament.newTestament
      : Testament.oldTestament,
  categoryId: categorie,
  chapterCount: 1,
  levelCount: 1,
);

// Volontairement dans le désordre : le catalogue trie.
final livres = [
  livre('Mark', 41, 'Marc', 'evangiles'),
  livre('Exod', 2, 'Exode', 'pentateuque'),
  livre('Matt', 40, 'Matthieu', 'evangiles'),
  livre('Gen', 1, 'Genèse', 'pentateuque'),
];

/// Marc : 4 versets éligibles, tous au niveau 1.
const faitsMarc = BookFacts(
  bookId: 'Mark',
  levelCount: 1,
  gridRowByLevel: {1: 1},
  eligibleVerseIdsByLevel: {
    1: ['Mark.1.1', 'Mark.1.2', 'Mark.1.3', 'Mark.1.4'],
  },
);

final t0 = DateTime.utc(2026, 12, 14, 10);

JournalEvent reponse(int n, String verset, {bool juste = true}) =>
    JournalEvent.answer(
      eventId: 'reponse-$n',
      profileId: 'profil',
      deviceId: 'appareil',
      occurredAt: t0.add(Duration(minutes: n)),
      corpusVersion: 'test',
      generatorVersion: 'test',
      seriesId: 's1',
      seriesKind: SeriesKind.discovery,
      bookId: 'Mark',
      level: 1,
      fingerprint: 'f$n',
      patternId: PatternId.fillBlankChoice,
      supportVerseIds: [verset],
      status: juste ? AnswerStatus.correct : AnswerStatus.incorrect,
    );

List<SectionCatalogue> catalogue(
  List<JournalEvent> journal, {
  DateTime? maintenant,
}) {
  final etat = projectJournal(journal);
  return construireCatalogue(
    categories: const [evangiles, pentateuque],
    livres: livres,
    etat: etat,
    faits: {if (etat.books.containsKey('Mark')) 'Mark': faitsMarc},
    maintenant: maintenant ?? t0.add(const Duration(hours: 1)),
  );
}

LivreCatalogue marc(List<SectionCatalogue> c) =>
    c.expand((s) => s.livres).firstWhere((l) => l.id == 'Mark');

void main() {
  group('construireCatalogue, journal factice', () {
    test('catégories dans leur ordre, livres dans l\'ordre canonique', () {
      final c = catalogue(const []);
      expect(c.map((s) => s.categorie), ['Pentateuque', 'Évangiles']);
      expect(c.expand((s) => s.livres).map((l) => l.nom), [
        'Genèse',
        'Exode',
        'Matthieu',
        'Marc',
      ]);
    });

    test('journal vide : tout à 0 %, rien à revoir', () {
      for (final l in catalogue(const []).expand((s) => s.livres)) {
        expect(l.pourcentage, 0);
        expect(l.versetsDus, 0);
        expect(l.couvert, isFalse);
      }
    });

    test('2 versets vus sur 4 : 50 %', () {
      final m = marc(
        catalogue([reponse(1, 'Mark.1.1'), reponse(2, 'Mark.1.2')]),
      );
      expect(m.pourcentage, 50);
      expect(m.couvert, isFalse);
    });

    test('3 sur 4 : 75 % ; arrondi à l\'inférieur, jamais 100 % trop tôt', () {
      final m = marc(
        catalogue([
          reponse(1, 'Mark.1.1'),
          reponse(2, 'Mark.1.2'),
          reponse(3, 'Mark.1.3'),
        ]),
      );
      expect(m.pourcentage, 75);
    });

    test('4 sur 4 : 100 %, « Couvert »', () {
      final m = marc(
        catalogue([for (var i = 1; i <= 4; i++) reponse(i, 'Mark.1.$i')]),
      );
      expect(m.pourcentage, 100);
      expect(m.couvert, isTrue);
    });

    test('une réponse fausse : le verset est à revoir le lendemain', () {
      final journal = [
        reponse(1, 'Mark.1.1'),
        reponse(2, 'Mark.1.2', juste: false),
      ];
      expect(marc(catalogue(journal)).versetsDus, 0);
      expect(
        marc(
          catalogue(
            journal,
            maintenant: t0.add(const Duration(days: 1, hours: 1)),
          ),
        ).versetsDus,
        1,
      );
    });

    test('les autres livres ne bougent pas', () {
      final c = catalogue([reponse(1, 'Mark.1.1')]);
      for (final l in c.expand((s) => s.livres)) {
        if (l.id != 'Mark') expect(l.pourcentage, 0);
      }
    });
  });

  group('VueCatalogue', () {
    Future<List<String>> afficher(
      WidgetTester tester,
      List<SectionCatalogue> sections,
    ) async {
      final ouverts = <String>[];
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
            body: VueCatalogue(sections: sections, onLivre: ouverts.add),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return ouverts;
    }

    testWidgets('catégories, noms ; la barre du seul livre commencé', (
      tester,
    ) async {
      await afficher(
        tester,
        catalogue([reponse(1, 'Mark.1.1'), reponse(2, 'Mark.1.2')]),
      );
      expect(find.text('Pentateuque'), findsOneWidget);
      expect(find.text('Évangiles'), findsOneWidget);
      expect(find.text('Marc'), findsOneWidget);
      expect(find.text('Genèse'), findsOneWidget);
      expect(find.text('50 %'), findsOneWidget);
      expect(find.text('0 %'), findsNothing);
      final barres = tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .map((b) => b.value);
      expect(barres, [0.5]);
      expect(find.text('Couvert'), findsNothing);
    });

    testWidgets('« Couvert » à 100 %, et les versets à revoir', (tester) async {
      await afficher(
        tester,
        catalogue([
          reponse(1, 'Mark.1.1', juste: false),
          reponse(2, 'Mark.1.2', juste: false),
          reponse(3, 'Mark.1.3', juste: false),
          reponse(4, 'Mark.1.4'),
        ], maintenant: t0.add(const Duration(days: 2))),
      );
      expect(find.text('Couvert'), findsOneWidget);
      expect(find.text('3 à revoir'), findsOneWidget);
    });

    testWidgets('toucher un livre l\'ouvre', (tester) async {
      final ouverts = await afficher(tester, catalogue(const []));
      await tester.tap(find.text('Marc'));
      expect(ouverts, ['Mark']);
    });

    testWidgets('un lecteur d\'écran lit le nom et le pourcentage', (
      tester,
    ) async {
      final semantique = tester.ensureSemantics();
      await afficher(tester, catalogue([reponse(1, 'Mark.1.1')]));
      expect(
        find.bySemanticsLabel('Marc : 25 % des versets vus'),
        findsOneWidget,
      );
      semantique.dispose();
    });
  });

  test(
    'corpus embarqué : 66 livres dans l\'ordre canonique, 8 catégories',
    () async {
      final donnees = await ouvrirDonnees();
      final c = construireCatalogue(
        categories: await donnees.corpus.categories(),
        livres: await donnees.corpus.books(),
        etat: projectJournal(const []),
        faits: const {},
        maintenant: t0,
      );
      expect(c, hasLength(8));
      final tous = c.expand((s) => s.livres).toList();
      expect(tous, hasLength(66));
      final rangs = {
        for (final b in await donnees.corpus.books()) b.id: b.rank,
      };
      expect(
        [for (final l in tous) rangs[l.id]],
        [for (var r = 1; r <= 66; r++) r],
      );
      expect(tous.first.nom, 'Genèse');
      expect(tous.last.nom, 'Apocalypse');
    },
  );
}
