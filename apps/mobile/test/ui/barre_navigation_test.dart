// Le bouton du bas doit rester au-dessus de la barre de navigation Android
// (3 boutons, bord à bord). Un retour long ne doit pas le pousser dessous.
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/ui/bilan/vue_bilan.dart';
import 'package:lumiere/ui/question/vue_question.dart';
import 'package:lumiere/ui/screens/ecran_intro.dart';
import 'package:lumiere/ui/screens/ecran_parametres.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bilan_test.dart' show validee;
import 'question_support.dart';

const _barre = 48.0;

const _faux = ValidationResult(
  status: AnswerStatus.incorrect,
  expectedAnswer: 'foi',
  referenceVerseIds: ['Mark.4.40'],
);

const _explication =
    'Jean relie ces expressions à la foi et à la naissance '
    'venant de Dieu. Le retour cite le verset, la réponse '
    'attendue et l’explication, assez longs pour remplir '
    'l’écran, comme sur le téléphone.';

void _telephone(WidgetTester tester, Size logique) {
  tester.view.physicalSize = logique * 2;
  tester.view.devicePixelRatio = 2;
  tester.view.padding = FakeViewPadding(bottom: _barre * 2);
  tester.view.viewPadding = FakeViewPadding(bottom: _barre * 2);
  addTearDown(tester.view.reset);
}

double _basSur(WidgetTester tester) =>
    tester.view.physicalSize.height / tester.view.devicePixelRatio - _barre;

void _auDessusDeLaBarre(WidgetTester tester, Finder bouton) {
  final rect = tester.getRect(bouton);
  expect(
    rect.bottom,
    lessThanOrEqualTo(_basSur(tester)),
    reason:
        'le bouton descend à ${rect.bottom}, sous la zone sûre '
        '${_basSur(tester)}',
  );
  expect(bouton.hitTestable(), findsOneWidget);
}

Future<void> _question(
  WidgetTester tester, {
  required Size logique,
  ValidationResult? result,
}) async {
  _telephone(tester, logique);
  final base = questionDu(PatternId.fillBlankChoice);
  await tester.pumpWidget(
    MaterialApp(
      theme: themeClair,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        appBar: AppBar(title: const Text('1 Jean, niveau 1')),
        body: VueQuestion(
          question: base.copyWith(explanation: _explication),
          position: 3,
          total: 7,
          verses: versetsMarc,
          bookName: 'Marc',
          onValidate: (_) {},
          result: result,
          onNext: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'petit écran, barre de 48 px : « Question suivante » reste au-dessus, '
    'sans faire défiler',
    (tester) async {
      await _question(tester, logique: const Size(360, 640), result: _faux);
      _auDessusDeLaBarre(
        tester,
        find.widgetWithText(FilledButton, 'Question suivante'),
      );
      expect(find.text('Ce n\'est pas la bonne réponse.'), findsOneWidget);
    },
  );

  testWidgets('grand écran, barre de 48 px : le bouton reste au-dessus', (
    tester,
  ) async {
    await _question(tester, logique: const Size(800, 1200), result: _faux);
    _auDessusDeLaBarre(
      tester,
      find.widgetWithText(FilledButton, 'Question suivante'),
    );
  });

  testWidgets('avant la réponse, « Valider » reste au-dessus de la barre', (
    tester,
  ) async {
    await _question(tester, logique: const Size(360, 640));
    _auDessusDeLaBarre(tester, find.widgetWithText(FilledButton, 'Valider'));
  });

  testWidgets(
    'bilan : « Revenir au livre » peut défiler au-dessus de la barre',
    (tester) async {
      _telephone(tester, const Size(360, 640));
      await tester.pumpWidget(
        MaterialApp(
          theme: themeClair,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VueBilan(
              report: validee,
              bookName: 'Marc',
              messages: const [],
              onBack: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bouton = find.widgetWithText(FilledButton, 'Revenir au livre');
      await tester.ensureVisible(bouton);
      await tester.pumpAndSettle();
      _auDessusDeLaBarre(tester, bouton);
    },
  );

  testWidgets('introduction : « Suivant » reste au-dessus de la barre', (
    tester,
  ) async {
    _telephone(tester, const Size(360, 640));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: themeClair,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const EcranIntro(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _auDessusDeLaBarre(tester, find.widgetWithText(FilledButton, 'Suivant'));
  });

  testWidgets('paramètres : le dernier élément défile au-dessus de la barre', (
    tester,
  ) async {
    _telephone(tester, const Size(360, 640));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: themeClair,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const EcranParametres(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final dernier = find.text('À propos');
    await tester.scrollUntilVisible(dernier, 200);
    await tester.pumpAndSettle();
    final rect = tester.getRect(dernier);
    expect(rect.bottom, lessThanOrEqualTo(_basSur(tester)));
    expect(dernier.hitTestable(), findsOneWidget);
  });
}
