// LUM-104 (audit design, point 3) : l'application sur un téléphone
// (360 px), une tablette (768 px) et un ordinateur (1 440 px). Le contenu
// ne dépasse pas 720 px et se centre ; le catalogue passe en colonnes ; la
// page défile même sous la souris posée dans la marge.
import 'package:domain/domain.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/livre/catalogue.dart';
import 'package:lumiere/ui/catalogue/vue_catalogue.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:lumiere/ui/widgets/largeur_lisible.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

const largeurs = [360.0, 768.0, 1440.0];

/// Une fenêtre de [largeur] × 900 px logiques.
void fenetre(WidgetTester tester, double largeur) {
  tester.view.physicalSize = Size(largeur, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget appli(Widget corps) => MaterialApp(
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: corps),
);

/// Huit sections de neuf livres : bien plus haut que l'écran.
final sections = [
  for (var c = 0; c < 8; c++)
    SectionCatalogue(
      categorie: 'Catégorie $c',
      livres: [
        for (var l = 0; l < 9; l++)
          LivreCatalogue(
            id: 'L$c$l',
            nom: 'Livre $c-$l',
            pourcentage: 0,
            versetsDus: 0,
          ),
      ],
    ),
];

void main() {
  group('question', () {
    for (final largeur in largeurs) {
      testWidgets('à $largeur px, le contenu tient dans 720 px et se centre', (
        tester,
      ) async {
        fenetre(tester, largeur);
        await tester.pumpWidget(
          appli(
            VueQuestion(
              question: questionDu(PatternId.fillBlankChoice),
              position: 1,
              total: 10,
              verses: versetsMarc,
              bookName: 'Marc',
              onValidate: (_) {},
              onNext: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bouton = tester.getRect(
          find.widgetWithText(FilledButton, 'Valider'),
        );
        // Le contenu fait la largeur de l'écran moins 2 × 16 px de marge,
        // sans dépasser 720 px moins ces marges.
        final attendue =
            (largeur < largeurContenuMax ? largeur : largeurContenuMax) - 32;
        expect(bouton.width, moreOrLessEquals(attendue));
        expect(bouton.center.dx, moreOrLessEquals(largeur / 2));
      });
    }
  });

  group('catalogue', () {
    test('colonnes : 1 sous 840 px, 2 jusqu\'à 1 200 px, 3 au-delà', () {
      expect(colonnesCatalogue(360), 1);
      expect(colonnesCatalogue(768), 1);
      expect(colonnesCatalogue(839), 1);
      expect(colonnesCatalogue(840), 2);
      expect(colonnesCatalogue(1199), 2);
      expect(colonnesCatalogue(1440), 3);
    });

    for (final (largeur, colonnes) in [(360.0, 1), (768.0, 1), (1440.0, 3)]) {
      testWidgets('à $largeur px, $colonnes livre(s) par rangée', (
        tester,
      ) async {
        fenetre(tester, largeur);
        await tester.pumpWidget(
          appli(VueCatalogue(sections: sections, onLivre: (_) {})),
        );
        final hauteurs = {
          for (var l = 0; l < 3; l++)
            tester.getTopLeft(find.text('Livre 0-$l')).dy,
        };
        expect(hauteurs, hasLength(colonnes == 1 ? 3 : 1));
        // Ni plus large que 1 200 px, ni collé aux bords sur un ordinateur.
        final premier = tester.getRect(find.byType(ListTile).first);
        final derniere = tester.getRect(find.byType(ListTile).at(colonnes - 1));
        expect(derniere.right - premier.left, lessThanOrEqualTo(1200));
        if (largeur > 1200) {
          expect(premier.left, moreOrLessEquals((largeur - 1200) / 2));
        }
      });
    }

    testWidgets('à 1 440 px, la molette fait défiler même dans la marge', (
      tester,
    ) async {
      fenetre(tester, 1440);
      await tester.pumpWidget(
        appli(VueCatalogue(sections: sections, onLivre: (_) {})),
      );
      double decalage() => tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      expect(decalage(), 0);
      // La souris à 40 px du bord gauche, hors des colonnes de livres.
      final souris = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(souris.hover(const Offset(40, 400)));
      await tester.sendEventToBinding(souris.scroll(const Offset(0, 300)));
      await tester.pumpAndSettle();
      expect(decalage(), greaterThan(0));
    });
  });
}
