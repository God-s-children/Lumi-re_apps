// LUM-095 : le catalogue liste les 66 livres dans l'ordre canonique, avec
// un pourcentage exact, le badge « Couvert » et le nombre de versets dus.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/livre/catalogue.dart';
import 'package:lumiere/ui/livre/vue_catalogue.dart';
import 'package:material_ui/material_ui.dart';

const _tailles = <(String, String, int)>[
  ('pentateuque', 'Pentateuque', 5),
  ('historiques', 'Livres historiques', 12),
  ('poetiques', 'Livres poétiques', 5),
  ('prophetes', 'Prophètes', 17),
  ('evangiles', 'Évangiles', 4),
  ('actes', 'Actes', 1),
  ('epitres', 'Épîtres', 21),
  ('apocalypse', 'Apocalypse', 1),
];

Book _livre(int rang, String categorie) => Book(
  id: 'L$rang',
  rank: rang,
  shortName: 'Livre ${rang.toString().padLeft(2, '0')}',
  longName: 'Livre $rang',
  nominalForm: 'le livre $rang',
  genitiveForm: 'du livre $rang',
  testament: rang <= 39 ? Testament.oldTestament : Testament.newTestament,
  categoryId: categorie,
  chapterCount: 1,
  levelCount: 1,
);

List<Category> _categories() => [
  for (var i = 0; i < _tailles.length; i++)
    Category(
      id: _tailles[i].$1,
      name: _tailles[i].$2,
      testament: i < 4 ? Testament.oldTestament : Testament.newTestament,
      rank: i + 1,
    ),
];

List<Book> _soixanteSix() {
  final livres = <Book>[];
  var rang = 1;
  for (final (id, _, n) in _tailles) {
    for (var i = 0; i < n; i++) {
      livres.add(_livre(rang, id));
      rang++;
    }
  }
  return livres;
}

SeenVerse _vu(String id) => SeenVerse(
  profileId: 'profil',
  bookId: 'Mark',
  verseId: id,
  firstSeenAt: DateTime.utc(2026),
  firstSeenLevel: 1,
);

RevisionItem _du(String id) => RevisionItem(
  verseId: id,
  bookId: 'Mark',
  box: 1,
  dueAt: DateTime.utc(2020),
  lastPatternId: PatternId.fillBlankChoice,
  lastFingerprint: 'empreinte',
);

Future<List<String>> afficher(
  WidgetTester tester,
  List<GroupeCatalogue> groupes,
) async {
  final ouverts = <String>[];
  tester.view.physicalSize = const Size(800, 48000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: VueCatalogue(
          groupes: groupes,
          onLivre: (livre) => ouverts.add(livre.id),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ouverts;
}

void main() {
  testWidgets('les 66 livres, dans l’ordre canonique, par catégorie', (
    tester,
  ) async {
    final groupes = grouperCatalogue(
      categories: _categories(),
      livres: _soixanteSix(),
      etat: const UserState(),
      eligiblesParLivre: const {},
      maintenant: DateTime.utc(2026, 12, 13),
    );
    await afficher(tester, groupes);

    expect(groupes.expand((g) => g.livres).length, 66);
    final noms = [
      for (final groupe in groupes) ...[
        groupe.categorie.name,
        for (final ligne in groupe.livres) ligne.livre.shortName,
      ],
    ];
    expect(find.text('Pentateuque'), findsOneWidget);
    expect(find.text('Apocalypse'), findsOneWidget);
    expect(find.text('Livre 01'), findsOneWidget);
    expect(find.text('Livre 66'), findsOneWidget);
    expect(noms.where((n) => n.startsWith('Livre ')).toList(), [
      for (var i = 1; i <= 66; i++) 'Livre ${i.toString().padLeft(2, '0')}',
    ]);
  });

  testWidgets('pourcentage exact, badge Couvert, révisions dues', (
    tester,
  ) async {
    final maintenant = DateTime.utc(2026, 12, 13);
    final marc = Book(
      id: 'Mark',
      rank: 41,
      shortName: 'Marc',
      longName: 'Évangile selon Marc',
      nominalForm: "l'Évangile selon Marc",
      genitiveForm: "de l'Évangile selon Marc",
      testament: Testament.newTestament,
      categoryId: 'evangiles',
      chapterCount: 16,
      levelCount: 10,
    );
    final groupes = grouperCatalogue(
      categories: [
        const Category(
          id: 'evangiles',
          name: 'Évangiles',
          testament: Testament.newTestament,
          rank: 5,
        ),
      ],
      livres: [marc],
      etat: UserState(
        books: {
          'Mark': BookState(
            bookId: 'Mark',
            seen: {'Mark.1.1': _vu('Mark.1.1'), 'Mark.1.2': _vu('Mark.1.2')},
            revision: {
              'Mark.1.1': _du('Mark.1.1'),
              'Mark.1.2': _du('Mark.1.2'),
            },
          ),
        },
      ),
      eligiblesParLivre: const {
        'Mark': ['Mark.1.1', 'Mark.1.2'],
      },
      maintenant: maintenant,
    );
    expect(groupes.single.livres.single.pourcentage, 100);
    expect(groupes.single.livres.single.couvert, isTrue);
    expect(groupes.single.livres.single.versetsDus, 2);

    final ouverts = await afficher(tester, groupes);
    expect(find.text('100 %'), findsOneWidget);
    expect(find.text('Couvert'), findsOneWidget);
    expect(find.text('Révision : 2 versets à revoir'), findsOneWidget);
    final barre = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(barre.value, 1);
    await tester.tap(find.text('Marc'));
    await tester.pump();
    expect(ouverts, ['Mark']);
  });

  testWidgets('un verset éligible vu sur deux : 50 %, pas de badge', (
    tester,
  ) async {
    final groupes = grouperCatalogue(
      categories: [
        const Category(
          id: 'evangiles',
          name: 'Évangiles',
          testament: Testament.newTestament,
          rank: 5,
        ),
      ],
      livres: [
        Book(
          id: 'Mark',
          rank: 41,
          shortName: 'Marc',
          longName: 'Évangile selon Marc',
          nominalForm: "l'Évangile selon Marc",
          genitiveForm: "de l'Évangile selon Marc",
          testament: Testament.newTestament,
          categoryId: 'evangiles',
          chapterCount: 16,
          levelCount: 10,
        ),
      ],
      etat: UserState(
        books: {
          'Mark': BookState(
            bookId: 'Mark',
            // Mark.9.9 a été vu, mais il n'est plus éligible : il ne compte pas.
            seen: {'Mark.1.1': _vu('Mark.1.1'), 'Mark.9.9': _vu('Mark.9.9')},
          ),
        },
      ),
      eligiblesParLivre: const {
        'Mark': ['Mark.1.1', 'Mark.1.2'],
      },
      maintenant: DateTime.utc(2026, 12, 13),
    );
    expect(groupes.single.livres.single.pourcentage, 50);
    expect(groupes.single.livres.single.couvert, isFalse);
    await afficher(tester, groupes);
    expect(find.text('50 %'), findsOneWidget);
    expect(find.text('Couvert'), findsNothing);
  });
}
