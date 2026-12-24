// La Bible sur ordinateur (Windows, comme le Web sur un ordinateur) : une
// barre de défilement longe la page, et les listes ne prennent pas d'elles-
// mêmes le défilement de l'écran.
//
// Un fichier à part : le thème de l'application est construit une fois,
// avec la plateforme du moment ; ici, c'est déjà Windows quand il naît.
import 'package:domain/testing/testing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'bible_support.dart';

void main() {
  late InMemoryCorpus corpus;

  setUpAll(() async => corpus = await corpusDeLecture());

  // Remis à null à la fin de chaque test (avant la vérification des
  // variables de débogage).
  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.windows);

  testWidgets('sur ordinateur, seule la tranche tourne la page : la barre de '
      'défilement, au bord de la page, reste à elle', (tester) async {
    fenetre(tester, 400, 800);
    final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/22');
    expect(find.byType(Scrollbar), findsWidgets);
    // Juste à l'intérieur de la page, là où passe la barre.
    await tester.tapAt(const Offset(400 - 10 - 4, 500));
    await tester.pumpAndSettle();
    expect(adresseCourante(routeur), '/bible/Ps/22');
    // La tranche elle-même.
    await tester.tapAt(const Offset(400 - 4, 500));
    await tester.pumpAndSettle();
    expect(adresseCourante(routeur), '/bible/Ps/23');
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('sur deux colonnes, les livres se lisent colonne par colonne, '
      'au clavier comme au lecteur d\'écran', (tester) async {
    final semantique = tester.ensureSemantics();
    fenetre(tester, 1280, 4000);
    await ouvrirBible(tester, corpus, '/bible');
    const debut = ['Genèse', 'Exode', 'Lévitique'];
    List<String> livres(Iterable<String> libelles) => [
      for (final l in libelles)
        if (l.contains(' chapitre')) l.split(',').first,
    ];

    expect(
      livres([
        for (final n in tester.semantics.simulatedAccessibilityTraversal())
          n.label,
      ]).take(3),
      debut,
    );

    final parTab = <String>[];
    for (var i = 0; i < 12 && livres(parTab).length < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      parTab.add(
        tester
            .getSemantics(
              find.byElementPredicate(
                (e) => e == FocusManager.instance.primaryFocus!.context,
              ),
            )
            .label,
      );
    }
    expect(livres(parTab), debut);
    semantique.dispose();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets(
    'sur ordinateur, le clavier fait défiler la page lue et la table',
    (tester) async {
      fenetre(tester, 800, 600);
      await ouvrirBible(tester, corpus, '/bible/Gen/1');
      ScrollPosition defilement() =>
          tester.state<ScrollableState>(find.byType(Scrollable).last).position;
      expect(defilement().pixels, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(defilement().pixels, greaterThan(100));

      // Après une page tournée, c'est la nouvelle page qui défile.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(defilement().pixels, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(defilement().pixels, greaterThan(100));

      // La table des livres aussi.
      await tester.tap(find.byTooltip('Table des livres'));
      await tester.pumpAndSettle();
      expect(find.text('TABLE DES LIVRES'), findsOneWidget);
      expect(defilement().pixels, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(defilement().pixels, greaterThan(100));
      debugDefaultTargetPlatformOverride = null;
    },
  );
}
