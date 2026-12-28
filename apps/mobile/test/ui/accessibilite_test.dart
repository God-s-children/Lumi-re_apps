// LUM-101 : sur chaque écran, de jour comme de nuit, les cibles font au
// moins 48 dp et ont un libellé, le texte respecte le contraste AA, et rien
// n'est coupé quand le texte est agrandi à 200 %.
import 'dart:ui' show Tristate;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/livre/catalogue.dart';
import 'package:lumiere/livre/etat_livre.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/providers/calcul.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/livre.dart';
import 'package:lumiere/providers/routeur.dart';
import 'package:lumiere/ui/bilan/vue_bilan.dart';
import 'package:lumiere/ui/catalogue/vue_catalogue.dart';
import 'package:lumiere/ui/livre/vue_livre.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:lumiere/ui/widgets/titre_barre.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'question_support.dart';

/// Les vraies polices de l'application : celle des tests, deux fois plus
/// large, ferait déborder des textes qui tiennent.
Future<void> _chargerPolices() async {
  const polices = {
    'LumiereSans': [
      'assets/fonts/LumiereSans-Regular.ttf',
      'assets/fonts/LumiereSans-Bold.ttf',
    ],
    'Literata': [
      'assets/fonts/Literata-Regular.ttf',
      'assets/fonts/Literata-Italic.ttf',
      'assets/fonts/Literata-Medium.ttf',
      'assets/fonts/Literata-SemiBold.ttf',
    ],
  };
  for (final MapEntry(key: famille, value: fichiers) in polices.entries) {
    final chargeur = FontLoader(famille);
    for (final f in fichiers) {
      chargeur.addFont(rootBundle.load(f));
    }
    await chargeur.load();
  }
}

/// Un téléphone étroit, assez haut pour que tout l'écran soit vérifié sans
/// défiler.
void _telephone(WidgetTester tester, {double hauteur = 3600}) {
  tester.view.physicalSize = Size(360, hauteur);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Les textes coupés (« … » ou lignes perdues) à l'écran.
List<String> _textesCoupes(WidgetTester tester) => [
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  ))
    if (p.didExceedMaxLines) p.text.toPlainText(),
];

/// Les règles d'accessibilité de Flutter sur l'écran affiché.
Future<void> _regles(WidgetTester tester, {bool contraste = true}) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  if (contraste) {
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }
  expect(_boutonsMuets(tester), isEmpty);
}

/// Les boutons que Tab atteint sans que le lecteur d'écran le sache
/// (LUM-164) : un `Semantics(excludeSemantics: true)` posé autour d'un
/// bouton cache aussi qu'il a le focus.
List<String> _boutonsMuets(WidgetTester tester) {
  final muets = <String>[];
  bool visiter(SemanticsNode noeud) {
    final donnees = noeud.getSemanticsData();
    if (donnees.flagsCollection.isButton &&
        donnees.hasAction(SemanticsAction.tap) &&
        // Le fond d'une fenêtre, posé par Flutter, se ferme avec Échap.
        donnees.label != 'Ignorer' &&
        donnees.flagsCollection.isFocused == Tristate.none) {
      muets.add(donnees.label);
    }
    noeud.visitChildren(visiter);
    return true;
  }

  visiter(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return muets;
}

/// Un élément d'écran seul, dans le thème de l'application.
Future<void> _monter(
  WidgetTester tester,
  Widget vue, {
  required bool nuit,
  required double echelle,
}) async {
  _telephone(tester);
  await tester.pumpWidget(
    MaterialApp(
      theme: nuit ? themeSombre : themeClair,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(echelle)),
        child: page!,
      ),
      home: Scaffold(body: vue),
    ),
  );
  await tester.pumpAndSettle();
}

/// L'application entière à [adresse].
Future<void> _ouvrir(
  WidgetTester tester,
  String adresse, {
  required bool nuit,
  required double echelle,
}) async {
  _telephone(tester);
  tester.platformDispatcher.textScaleFactorTestValue = echelle;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues({
    ChoixTheme.cle: nuit ? 'dark' : 'light',
    IntroVue.cle: true,
  });
  final prefs = await SharedPreferences.getInstance();
  final routeur = creerRouteur(adresseInitiale: adresse);
  addTearDown(routeur.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        routeurProvider.overrideWithValue(routeur),
        executeurProvider.overrideWithValue(const ExecuteurDirect()),
        coucheDonneesProvider.overrideWith(
          (ref) async => DataLayer(
            corpus: InMemoryCorpus.markSample(),
            events: InMemoryEventStore(),
            series: InMemorySeriesStore(),
            storage: 'mémoire',
            close: () async {},
          ),
        ),
        etatDuLivreProvider.overrideWith((ref, id) async => _marc),
      ],
      child: const LumiereApp(),
    ),
  );
  await tester.pumpAndSettle();
}

const _marc = EtatLivre(
  idLivre: 'Mark',
  versetsVus: 37,
  versetsEligibles: 138,
  pourcentage: 26,
  versetsDus: 7,
  revisionProposee: true,
  niveaux: [
    EtatNiveau(
      niveau: 1,
      etat: LevelState.completed,
      seriesValidees: 2,
      peutCommencer: true,
    ),
    EtatNiveau(
      niveau: 2,
      etat: LevelState.open,
      seriesValidees: 0,
      peutCommencer: true,
    ),
    EtatNiveau(niveau: 3, etat: LevelState.locked, seriesValidees: 0),
  ],
);

const _catalogue = [
  SectionCatalogue(
    categorie: 'Évangiles et Actes',
    livres: [
      LivreCatalogue(id: 'Mark', nom: 'Marc', pourcentage: 100, versetsDus: 12),
      LivreCatalogue(
        id: '1Thess',
        nom: '1 Thessaloniciens',
        pourcentage: 26,
        versetsDus: 7,
      ),
    ],
  ),
];

const _bilan = SeriesReport(
  seriesId: 's',
  bookId: 'Mark',
  kind: SeriesKind.discovery,
  score: 6,
  total: 7,
  level: 1,
  seriesIndex: 0,
  state: SeriesState.passed,
  thresholdPercent: 70,
  percentBefore: 20,
  percentAfter: 26,
  backToFirstBoxVerses: 1,
  newMilestones: [25],
  unlockedLevels: [2],
  completedLevels: [1],
);

ValidationResult _resultat(Question q, {required bool juste}) =>
    ValidationResult(
      status: juste ? AnswerStatus.correct : AnswerStatus.incorrect,
      expectedAnswer: 'le vent et la mer',
      referenceVerseIds: q.supportVerseIds,
      missingWords: juste ? const [] : const ['vent'],
      extraWords: juste ? const [] : const ['orage'],
    );

VueQuestion _question(Question q, {bool? juste}) => VueQuestion(
  question: q,
  position: 3,
  total: 7,
  verses: versetsMarc,
  bookName: 'Marc',
  onValidate: (_) {},
  result: juste == null ? null : _resultat(q, juste: juste),
  encouragement: juste == null ? null : 'Continuez.',
  onNext: () {},
);

void main() {
  final vues = <String, Widget Function()>{
    'catalogue': () => VueCatalogue(sections: _catalogue, onLivre: (_) {}),
    'livre': () => VueLivre(etat: _marc, onSerie: (_) {}, onRevision: () {}),
    'bilan': () => VueBilan(report: _bilan, bookName: 'Marc', onBack: () {}),
    for (final p in PatternId.values.where((p) => !p.isPreparedBank)) ...{
      'question ${p.name}': () => _question(questionDu(p)),
      'question ${p.name}, juste': () => _question(questionDu(p), juste: true),
      'question ${p.name}, fausse': () =>
          _question(questionDu(p), juste: false),
    },
  };
  const adresses = [
    '/livres',
    '/livre/Mark',
    '/bible',
    '/bible/Mark/4',
    '/parametres',
    '/parametres/compte',
    '/a-propos',
    '/intro',
    '/supprimer-compte',
    '/inconnue',
  ];

  for (final nuit in [false, true]) {
    group(nuit ? 'nuit' : 'jour', () {
      for (final MapEntry(key: nom, value: vue) in vues.entries) {
        testWidgets('$nom : cibles, libellés, contraste', (tester) async {
          final semantique = tester.ensureSemantics();
          await _monter(tester, vue(), nuit: nuit, echelle: 1);
          await _regles(tester);
          semantique.dispose();
        });
      }
      for (final adresse in adresses) {
        testWidgets('$adresse : cibles, libellés, contraste', (tester) async {
          final semantique = tester.ensureSemantics();
          await _ouvrir(tester, adresse, nuit: nuit, echelle: 1);
          await _regles(tester);
          semantique.dispose();
        });
      }
    });
  }

  testWidgets('la grille des chapitres : cibles, libellés, contraste', (
    tester,
  ) async {
    final semantique = tester.ensureSemantics();
    await _ouvrir(tester, '/bible/Mark/4', nuit: false, echelle: 1);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Chapitre 4'), findsOneWidget);
    await _regles(tester);
    semantique.dispose();
  });

  group('texte à 200 %', () {
    // En dernier : les contrastes se mesurent avec la police des tests, aux
    // lettres pleines. Le lissage des vraies lettres les fausserait.
    setUpAll(_chargerPolices);

    for (final MapEntry(key: nom, value: vue) in vues.entries) {
      testWidgets('$nom : rien n\'est coupé', (tester) async {
        final semantique = tester.ensureSemantics();
        await _monter(tester, vue(), nuit: false, echelle: 2);
        expect(tester.takeException(), isNull);
        expect(_textesCoupes(tester), isEmpty);
        await _regles(tester, contraste: false);
        semantique.dispose();
      });
    }
    for (final adresse in [...adresses, '/']) {
      testWidgets('$adresse : rien n\'est coupé', (tester) async {
        final semantique = tester.ensureSemantics();
        await _ouvrir(tester, adresse, nuit: false, echelle: 2);
        expect(tester.takeException(), isNull);
        expect(_textesCoupes(tester), isEmpty);
        await _regles(tester, contraste: false);
        semantique.dispose();
      });
    }

    /// Le titre de la barre du haut, sur [largeur] points, agrandi [echelle]
    /// fois.
    Future<RenderParagraph> titre(
      WidgetTester tester,
      String texte, {
      double echelle = 2,
      double largeur = 360,
    }) async {
      tester.view.physicalSize = Size(largeur, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: themeClair,
          builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(echelle)),
            child: page!,
          ),
          home: Builder(
            builder: (context) => Scaffold(appBar: barreTitre(context, texte)),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final p = tester.renderObject<RenderParagraph>(find.text(texte));
      expect(p.didExceedMaxLines, isFalse);
      // Le titre tient dans la barre.
      expect(
        tester.getSize(find.byType(AppBar)).height,
        greaterThanOrEqualTo(p.size.height),
      );
      return p;
    }

    for (final texte in [
      'Marc',
      'Paramètres',
      'Marc, niveau 1',
      'Un problème est survenu',
    ]) {
      testWidgets('le titre « $texte » s\'agrandit vraiment à 200 %', (
        tester,
      ) async {
        final p = await titre(tester, texte);
        expect(p.textScaler.scale(1), 2);
      });
    }

    testWidgets('un titre trop long se resserre, sans mot coupé ni texte '
        'perdu', (tester) async {
      final p = await titre(tester, '1 Thessaloniciens, niveau 1');
      expect(p.textScaler.scale(1), inExclusiveRange(1.3, 2));
      expect(
        p.getMinIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(p.size.width),
      );
    });

    testWidgets('à la taille normale, la barre garde sa hauteur', (
      tester,
    ) async {
      await titre(tester, 'Paramètres', echelle: 1);
      expect(tester.getSize(find.byType(AppBar)).height, kToolbarHeight);
    });
  });
}
