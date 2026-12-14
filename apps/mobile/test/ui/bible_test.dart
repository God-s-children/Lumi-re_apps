// La Bible en entier : la table des livres (/bible), la lecture d'un
// chapitre (/bible/:livre/:chapitre), le feuilletage et la tranche dorée.
// Le texte est celui du corpus embarqué (Segond 1910), jamais inventé.
import 'package:domain/testing/testing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/bible/feuilletage.dart';
import 'package:lumiere/bible/plan_bible.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/providers/bible.dart';
import 'package:lumiere/ui/bible/cadre_bible.dart';
import 'package:lumiere/ui/bible/feuillet_vierge.dart';
import 'package:lumiere/ui/bible/pile_de_feuillets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bible_support.dart';

/// Psaumes 23:4, tel quel dans le corpus.
const ps23v4 =
    'Quand je marche dans la vallée de l’ombre de la mort, Je ne crains '
    'aucun mal';

/// Psaumes 24:2.
const ps24v2 = 'Car il l’a fondée sur les mers';

/// Psaumes 22:2.
const ps22v2 = 'Mon Dieu! Mon Dieu! Pourquoi m’as-tu abandonné';

Future<SharedPreferences> preferences([
  Map<String, Object> valeurs = const {},
]) async {
  SharedPreferences.setMockInitialValues(valeurs);
  return SharedPreferences.getInstance();
}

/// Le bouton « Chapitre suivant » (ou précédent) en bas de la page.
Future<void> toucherBouton(WidgetTester tester, String tooltip) async {
  final bouton = find.byTooltip(tooltip);
  await tester.scrollUntilVisible(bouton, 400);
  await tester.pumpAndSettle();
  await tester.tap(bouton);
}

void main() {
  late InMemoryCorpus corpus;
  late PlanBible plan;

  setUpAll(() async {
    corpus = await corpusDeLecture();
    plan = PlanBible.depuis(await corpus.books(), {
      for (final l in await corpus.books()) l.id: await corpus.chapters(l.id),
    });
  });

  group('le plan de la Bible', () {
    test('66 livres, 1 189 chapitres, 31 170 versets', () {
      expect(plan.livres, hasLength(66));
      expect(plan.livres.fold(0, (n, l) => n + l.nombreChapitres), 1189);
      expect(plan.totalVersets, 31170);
      expect(plan.livres.first.nom, 'Genèse');
      expect(plan.livres.last.nom, 'Apocalypse');
    });

    test('la position dans le volume : la Genèse au début, l\'Apocalypse à '
        'la fin', () {
      expect(plan.position(const Lieu('Gen', 1)), 0);
      expect(plan.position(const Lieu('Gen', 50)), lessThan(.05));
      expect(plan.position(const Lieu('Rev', 1)), greaterThan(.98));
      expect(plan.position(const Lieu('Rev', 22)), greaterThan(.99));
      // Les Psaumes, vers le milieu ; Matthieu, aux trois quarts.
      expect(plan.position(const Lieu('Ps', 1)), inInclusiveRange(.3, .5));
      expect(plan.position(const Lieu('Matt', 1)), inInclusiveRange(.7, .8));
      // Croissante, chapitre après chapitre.
      var avant = -1.0;
      for (Lieu? l = const Lieu('Gen', 1); l != null; l = plan.suivant(l)) {
        final p = plan.position(l);
        expect(p, greaterThan(avant));
        avant = p;
      }
    });

    test('l\'épaisseur de la tranche suit la position', () {
      double gauche(Lieu l) =>
          PeintreTranche.epaisseur(plan.position(l), gauche: true);
      double droite(Lieu l) =>
          PeintreTranche.epaisseur(plan.position(l), gauche: false);
      // La Genèse : presque toutes les pages à droite.
      expect(gauche(const Lieu('Gen', 1)), lessThan(.15));
      expect(droite(const Lieu('Gen', 1)), 1);
      // L'Apocalypse : presque toutes à gauche.
      expect(gauche(const Lieu('Rev', 22)), greaterThan(.99));
      expect(droite(const Lieu('Rev', 22)), lessThan(.15));
      // Jamais tout à fait nulle.
      expect(PeintreTranche.epaisseur(1, gauche: false), greaterThan(0));
    });

    test('le chapitre suivant et le précédent passent d\'un livre à '
        'l\'autre', () {
      expect(plan.suivant(const Lieu('Ps', 23)), const Lieu('Ps', 24));
      expect(plan.precedent(const Lieu('Ps', 23)), const Lieu('Ps', 22));
      expect(plan.suivant(const Lieu('Mal', 4)), const Lieu('Matt', 1));
      expect(plan.precedent(const Lieu('Matt', 1)), const Lieu('Mal', 4));
      expect(plan.precedent(const Lieu('Gen', 1)), isNull);
      expect(plan.suivant(const Lieu('Rev', 22)), isNull);
    });

    test('le numéro d\'un livre ne se sépare pas de son nom', () {
      expect(plan.livre('1Thess')!.nom, '1\u00A0Thessaloniciens');
      expect(plan.livre('Ps')!.nom, 'Psaumes');
    });

    test('un chapitre hors du livre n\'existe pas', () {
      expect(plan.contient(const Lieu('Ps', 150)), isTrue);
      expect(plan.contient(const Lieu('Ps', 151)), isFalse);
      expect(plan.contient(const Lieu('Ps', 0)), isFalse);
      expect(plan.contient(const Lieu('Xyz', 1)), isFalse);
    });

    test('un corpus partiel : les chapitres manquants comptent pour la '
        'moyenne', () async {
      final extrait = InMemoryCorpus.markSample();
      final partiel = PlanBible.depuis(await extrait.books(), {
        'Mark': await extrait.chapters('Mark'),
      });
      expect(partiel.livre('Mark')!.nombreChapitres, 16);
      expect(partiel.livre('Mark')!.versetsParChapitre[1], 43);
      expect(partiel.contient(const Lieu('Mark', 16)), isTrue);
    });
  });

  group('le feuilletage', () {
    test('de 4 pages pour un livre voisin à 16 pour toute la Bible', () {
      expect(pagesFeuilletees(0, 0), 4);
      expect(pagesFeuilletees(0, 1), 16);
      expect(pagesFeuilletees(1, 0), 16);
      expect(pagesFeuilletees(.3, .5), inInclusiveRange(5, 7));
    });

    test('1,2 à 1,8 seconde ; vite au milieu, lentement à l\'arrivée', () {
      for (final n in [4, 8, 16]) {
        final f = Feuilletage.pages(n, Sens.avant);
        expect(f.nombre, n);
        expect(f.duree, inInclusiveRange(1.2, 1.8));
        final ecarts = [
          for (var k = 1; k < n; k++) f.debuts[k] - f.debuts[k - 1],
        ];
        expect(ecarts.every((e) => e > 0), isTrue);
        // La dernière page tombe après le plus long écart, et met plus de
        // temps à se poser que celles du milieu.
        expect(ecarts.last, ecarts.reduce((a, b) => a > b ? a : b));
        expect(f.durees.last, greaterThan(f.durees[n ~/ 2]));
        if (n >= 8) {
          expect(ecarts[ecarts.length ~/ 2], lessThan(ecarts.first));
        }
      }
    });

    test('l\'avancée va de 0 à 1', () {
      final f = Feuilletage.pages(8, Sens.arriere);
      expect(f.avanceeGlobale(0), 0);
      expect(f.avanceeGlobale(f.duree), closeTo(1, 1e-9));
      expect(f.avanceeGlobale(f.duree / 2), inExclusiveRange(0, 1));
      final une = Feuilletage.unePage(Sens.avant);
      expect(une.nombre, 1);
      expect(une.avancee(0, une.duree), closeTo(1, 1e-9));
    });
  });

  group('les adresses', () {
    testWidgets('/bible/Ps/23 affiche le Psaume 23 de la Segond', (
      tester,
    ) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      expect(adresseCourante(routeur), '/bible/Ps/23');
      expect(find.text('PSAUMES 23'), findsOneWidget);
      expect(find.textContaining(ps23v4), findsOneWidget);
      expect(find.text('Page introuvable'), findsNothing);
    });

    for (final adresse in [
      '/bible/Xyz/1',
      '/bible/Ps/151',
      '/bible/Ps/0',
      '/bible/Ps/abc',
      '/bible/Ps',
    ]) {
      testWidgets('$adresse affiche « Page introuvable »', (tester) async {
        await ouvrirBible(tester, corpus, adresse);
        expect(find.text('Page introuvable'), findsOneWidget);
      });
    }

    testWidgets('le retour remonte de la lecture à la table, puis à '
        'l\'accueil', (tester) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      await tester.tap(find.byTooltip('Table des livres'));
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible');
      expect(find.text('TABLE DES LIVRES'), findsOneWidget);
      // Bouton « retour » du système Android.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/');
    });
  });

  group('la table des livres', () {
    testWidgets('les 66 livres, Ancien et Nouveau Testament, chacun un '
        'bouton', (tester) async {
      fenetre(tester, 800, 6000);
      final semantique = tester.ensureSemantics();
      await ouvrirBible(tester, corpus, '/bible');
      expect(find.text('ANCIEN TESTAMENT'), findsOneWidget);
      expect(find.text('NOUVEAU TESTAMENT'), findsOneWidget);
      for (final livre in plan.livres) {
        expect(find.text(livre.nom), findsOneWidget, reason: livre.nom);
      }
      expect(
        tester.getSemantics(find.bySemanticsLabel('Genèse, 50 chapitres')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('Abdias, 1 chapitre'), findsOneWidget);
      semantique.dispose();
    });

    testWidgets('toucher un livre (animations réduites) ouvre son premier '
        'chapitre', (tester) async {
      sansAnimations(tester);
      final routeur = await ouvrirBible(tester, corpus, '/bible');
      await tester.tap(find.text('Genèse'));
      await tester.pump();
      // Sans animation, la page est là dès l'image suivante.
      expect(find.byType(FeuilletVierge), findsNothing);
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Gen/1');
      expect(find.text('GENÈSE 1'), findsOneWidget);
      // La page de titre du livre, puis son texte.
      expect(find.text('GENÈSE'), findsOneWidget);
      expect(
        find.textContaining('La terre était informe et vide'),
        findsOneWidget,
      );
    });

    testWidgets('toucher un livre feuillette jusqu\'à lui en moins de deux '
        'secondes', (tester) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible');
      await tester.scrollUntilVisible(find.text('Psaumes'), 300);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Psaumes'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // Des pages blanches passent, tournées autour de la reliure.
      expect(find.byType(FeuilletVierge), findsWidgets);
      final tournees = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(PileDeFeuillets),
              matching: find.byType(Transform),
            ),
          )
          .where((t) => t.transform != Matrix4.identity());
      expect(tournees, isNotEmpty);
      // La tranche dorée glisse de droite à gauche pendant le feuilletage.
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.byType(FeuilletVierge), findsNothing);
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/1');
      expect(find.text('PSAUMES 1'), findsOneWidget);
    });

    testWidgets('« Reprendre » rouvre le dernier chapitre lu', (tester) async {
      sansAnimations(tester);
      final prefs = await preferences();
      final routeur = await ouvrirBible(
        tester,
        corpus,
        '/bible/Ps/23',
        preferences: prefs,
      );
      expect(prefs.getString(DerniereLecture.cle), 'Ps/23');
      await tester.tap(find.byTooltip('Table des livres'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reprendre : Psaumes 23'));
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/23');
    });

    testWidgets('le dernier chapitre lu est gardé d\'une ouverture à '
        'l\'autre', (tester) async {
      final prefs = await preferences({DerniereLecture.cle: 'Rev/22'});
      await ouvrirBible(tester, corpus, '/bible', preferences: prefs);
      expect(find.text('Reprendre : Apocalypse 22'), findsOneWidget);
    });

    testWidgets('pas de « Reprendre » sans lecture', (tester) async {
      await ouvrirBible(
        tester,
        corpus,
        '/bible',
        preferences: await preferences(),
      );
      expect(find.textContaining('Reprendre'), findsNothing);
    });
  });

  group('d\'un chapitre à l\'autre', () {
    testWidgets('les boutons tournent une seule page', (tester) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      await toucherBouton(tester, 'Chapitre suivant : Psaumes 24');
      await tester.pump(const Duration(milliseconds: 200));
      // Une page qui tourne, pas un feuilletage.
      expect(find.byType(FeuilletVierge), findsNothing);
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/24');
      expect(find.textContaining(ps24v2), findsOneWidget);
      expect(find.textContaining(ps23v4), findsNothing);

      await toucherBouton(tester, 'Chapitre précédent : Psaumes 23');
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/23');
      expect(find.textContaining(ps23v4), findsOneWidget);
    });

    testWidgets('les flèches du clavier', (tester) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/24');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/22');
      expect(find.textContaining(ps22v2), findsOneWidget);
    });

    testWidgets('une flèche gardée enfoncée tourne les pages une à une', (
      tester,
    ) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/22');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 100));
      expect(adresseCourante(routeur), '/bible/Ps/23');
      // La répétition de la touche attend que la page soit posée.
      for (var i = 0; i < 5; i++) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(adresseCourante(routeur), '/bible/Ps/23');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(adresseCourante(routeur), '/bible/Ps/24');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.textContaining(ps24v2), findsOneWidget);
    });

    testWidgets('glisser le doigt vers la gauche, puis vers la droite', (
      tester,
    ) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      await tester.fling(
        find.textContaining(ps23v4),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/24');
      await tester.fling(
        find.textContaining(ps24v2),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/23');
    });

    testWidgets('toucher la tranche', (tester) async {
      fenetre(tester, 400, 800);
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      await tester.tapAt(const Offset(396, 500));
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/24');
      await tester.tapAt(const Offset(4, 500));
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/23');
    });

    testWidgets('de Malachie à Matthieu, d\'un Testament à l\'autre', (
      tester,
    ) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Mal/4');
      await toucherBouton(tester, 'Chapitre suivant : Matthieu 1');
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Matt/1');
      expect(find.text('ÉVANGILE SELON MATTHIEU'), findsOneWidget);
    });

    testWidgets('le choix du chapitre feuillette jusqu\'à lui', (tester) async {
      final semantique = tester.ensureSemantics();
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      await tester.tap(find.byTooltip('Choisir un chapitre'));
      await tester.pumpAndSettle();
      expect(find.text('Psaumes : les chapitres'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Chapitre 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // Assez loin pour feuilleter.
      expect(find.byType(FeuilletVierge), findsWidgets);
      await tester.pumpAndSettle();
      expect(adresseCourante(routeur), '/bible/Ps/1');
      expect(find.text('PSAUMES'), findsOneWidget);
      semantique.dispose();
    });

    testWidgets('sur le Web, l\'historique garde la lecture en une seule '
        'étape : « précédent » ramène à la table', (tester) async {
      sansAnimations(tester);
      final historique = <(String, bool)>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        (appel) async {
          if (appel.method == 'routeInformationUpdated') {
            final args = appel.arguments as Map<Object?, Object?>;
            historique.add((args['uri']! as String, args['replace']! as bool));
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.navigation,
          null,
        ),
      );
      await ouvrirBible(tester, corpus, '/bible');
      await tester.tap(find.text('Genèse'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(historique, contains(('/bible/Gen/1', false)));
      expect(historique.last, ('/bible/Gen/2', true));
    });

    testWidgets('revenir à un chapitre par son adresse tourne la page en '
        'arrière', (tester) async {
      final routeur = await ouvrirBible(tester, corpus, '/bible/Ps/23');
      routeur.go('/bible/Ps/24');
      await tester.pumpAndSettle();
      routeur.go('/bible/Ps/23');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // La page d'arrivée revient par la gauche, par-dessus celle de
      // départ : les deux sont à l'écran.
      expect(find.textContaining(ps23v4), findsOneWidget);
      expect(find.textContaining(ps24v2), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.textContaining(ps24v2), findsNothing);
    });
  });

  group('l\'affichage', () {
    for (final (adresse, echelle) in [
      for (final adresse in ['/bible', '/bible/Gen/1', '/bible/Ps/23'])
        for (final echelle in [1.6, 2.0]) (adresse, echelle),
    ]) {
      testWidgets('$adresse à 360 × 640, texte agrandi à ${echelle * 100} % : '
          'rien ne déborde', (tester) async {
        fenetre(tester, 360, 640);
        tester.platformDispatcher.textScaleFactorTestValue = echelle;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await ouvrirBible(
          tester,
          corpus,
          adresse,
          preferences: await preferences({DerniereLecture.cle: '1Thess/5'}),
        );
        expect(tester.takeException(), isNull);
        // Jusqu'au bas de la page.
        await tester.drag(
          find.byType(Scrollable).last,
          const Offset(0, -20000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('le feuilletage à 360 × 640 et 160 % ne déborde pas', (
      tester,
    ) async {
      fenetre(tester, 360, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await ouvrirBible(tester, corpus, '/bible');
      await tester.scrollUntilVisible(find.text('Genèse'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Genèse'));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('GENÈSE 1'), findsOneWidget);
    });

    testWidgets('sur un grand écran, la colonne de texte reste lisible', (
      tester,
    ) async {
      fenetre(tester, 1440, 900);
      await ouvrirBible(tester, corpus, '/bible/Ps/23');
      final verset = tester.getRect(find.textContaining(ps23v4));
      expect(verset.width, lessThanOrEqualTo(largeurColonneMax));
      // La page est centrée.
      expect((verset.center.dx - 720).abs(), lessThan(40));
    });

    testWidgets('la nuit : la page brun chaud, la tranche d\'un or éteint', (
      tester,
    ) async {
      await ouvrirBible(
        tester,
        corpus,
        '/bible/Ps/23',
        preferences: await preferences({ChoixTheme.cle: 'dark'}),
      );
      expect(find.textContaining(ps23v4), findsOneWidget);
      final contexte = tester.element(find.textContaining(ps23v4));
      expect(Palette.of(contexte), Palette.nuit);
      expect(CouleursTranche.of(contexte), CouleursTranche.nuit);
      final fond = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.color == Palette.nuit.fond);
      expect(fond, isNotEmpty);
    });

    testWidgets('un lecteur d\'écran lit le chapitre et chaque verset', (
      tester,
    ) async {
      final semantique = tester.ensureSemantics();
      await ouvrirBible(tester, corpus, '/bible/Ps/23');
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Chapitre 23\. Verset 1, Cantique de David\.'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('^Verset 4, $ps23v4')),
        findsOneWidget,
      );
      semantique.dispose();
    });
  });

  testWidgets('le texte affiché est celui du corpus, verset par verset, '
      'sans retouche', (tester) async {
    final semantique = tester.ensureSemantics();
    fenetre(tester, 800, 8000);
    await ouvrirBible(tester, corpus, '/bible/Gen/1');
    final versets = await corpus.chapterVerses('Gen', 1);
    expect(versets, hasLength(31));
    expect(
      versets.first.text,
      'Au commencement, Dieu créa les cieux et la terre.',
    );
    // Le premier verset contourne la lettrine : il est lu en entier.
    expect(
      find.bySemanticsLabel('Chapitre 1. Verset 1, ${versets.first.text}'),
      findsOneWidget,
    );
    for (final v in versets.skip(1)) {
      expect(
        find.bySemanticsLabel('Verset ${v.number}, ${v.text}'),
        findsOneWidget,
        reason: 'Genèse 1:${v.number}',
      );
      expect(find.textContaining(v.text), findsOneWidget);
    }
    semantique.dispose();
  });
}
