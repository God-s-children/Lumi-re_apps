// LUM-101 : cibles d'au moins 48 dp, contraste AA, libellés des cibles.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/livre/catalogue.dart';
import 'package:lumiere/ui/livre/vue_catalogue.dart';
import 'package:material_ui/material_ui.dart';

Book _marc() => const Book(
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

Future<void> afficher(WidgetTester tester, {double echelle = 1}) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: themeClair,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(echelle)),
        child: child!,
      ),
      home: Scaffold(
        body: VueCatalogue(
          groupes: [
            GroupeCatalogue(
              categorie: const Category(
                id: 'evangiles',
                name: 'Évangiles',
                testament: Testament.newTestament,
                rank: 5,
              ),
              livres: [
                LigneCatalogue(
                  livre: _marc(),
                  pourcentage: 26,
                  couvert: false,
                  versetsDus: 0,
                ),
              ],
            ),
          ],
          onLivre: (_) {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('cibles, contraste et libellés', (tester) async {
    await afficher(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });

  testWidgets('le texte à 200 % n\'est pas coupé', (tester) async {
    await afficher(tester, echelle: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Marc'), findsOneWidget);
    expect(find.text('26 %'), findsOneWidget);
  });
}
