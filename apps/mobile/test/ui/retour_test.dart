// LUM-098 : le retour après chaque question. Critère : le statut est
// lisible sans les couleurs (icône de forme différente et mot, annoncés aux
// lecteurs d'écran). Puis réponse attendue, mots manquants ou en trop,
// verset entier avec sa référence, encouragement court.
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'question_support.dart';

const ValidationResult juste = ValidationResult(
  status: AnswerStatus.correct,
  expectedAnswer: 'foi',
  correctBlanks: [true],
  referenceVerseIds: ['Mark.4.40'],
);

const ValidationResult faux = ValidationResult(
  status: AnswerStatus.incorrect,
  expectedAnswer: 'foi',
  correctBlanks: [false],
  missingWords: ['foi'],
  extraWords: ['pas'],
  referenceVerseIds: ['Mark.4.40'],
);

void main() {
  final question = questionDu(PatternId.fillBlankChoice);

  group('statut lisible sans les couleurs', () {
    testWidgets('juste : une coche et le mot « Juste »', (tester) async {
      await afficher(tester, question, result: juste);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.cancel), findsNothing);
      expect(find.text('Juste !'), findsOneWidget);
    });

    testWidgets('faux : une croix et une phrase, pas la coche', (tester) async {
      await afficher(tester, question, result: faux);
      expect(find.byIcon(Icons.cancel), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.text('Ce n\'est pas la bonne réponse.'), findsOneWidget);
    });

    testWidgets('un titre pour le lecteur d\'écran, lu une seule fois', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await afficher(tester, question, result: faux);
      final noeud = tester.getSemantics(
        find.bySemanticsLabel('Ce n\'est pas la bonne réponse.'),
      );
      // Le curseur y est placé (lecteur_ecran_test.dart) : l'annoncer en
      // plus le ferait lire deux fois. Seul le Web l'annonce.
      expect(noeud.flagsCollection.isLiveRegion, isFalse);
      expect(noeud.flagsCollection.isHeader, isTrue);
      semantics.dispose();
    });

    testWidgets('sans couleur, l\'icône suffit : coche et croix diffèrent', (
      tester,
    ) async {
      // Vu en niveaux de gris, seuls la forme de l'icône et le texte
      // distinguent les statuts.
      await afficher(tester, question, result: juste);
      final iconeJuste = tester.widget<Icon>(find.byIcon(Icons.check_circle));
      await afficher(tester, question, result: faux);
      final iconeFaux = tester.widget<Icon>(find.byIcon(Icons.cancel));
      expect(iconeJuste.icon, isNot(iconeFaux.icon));
    });
  });

  group('correction', () {
    testWidgets('réponse attendue, mots manquants et mots en trop', (
      tester,
    ) async {
      await afficher(tester, question, result: faux);
      expect(find.text('Réponse attendue : foi'), findsOneWidget);
      expect(find.text('Il manquait : foi'), findsOneWidget);
      expect(find.text('En trop : pas'), findsOneWidget);
    });

    testWidgets(
      'après une saisie juste, la réponse attendue s\'affiche aussi',
      (tester) async {
        // Utile après une faute de frappe tolérée : on voit la forme exacte.
        await afficher(
          tester,
          questionDu(PatternId.fillBlankTyped),
          result: juste,
        );
        expect(find.text('Réponse attendue : foi'), findsOneWidget);
        expect(find.textContaining('Il manquait'), findsNothing);
      },
    );

    testWidgets(
      'après un choix juste, pas de « Réponse attendue » : la case verte '
      'la montre déjà (audit design, point 4)',
      (tester) async {
        await afficher(tester, question, result: juste);
        expect(find.textContaining('Réponse attendue'), findsNothing);
        expect(find.text('Juste !'), findsOneWidget);
      },
    );

    testWidgets('après un vrai/faux juste, pas de « Réponse attendue »', (
      tester,
    ) async {
      final vf = questionDu(PatternId.trueFalse);
      await afficher(
        tester,
        vf,
        result: ValidationResult(
          status: AnswerStatus.correct,
          expectedAnswer: 'Vrai',
          correctBlanks: const [true],
          referenceVerseIds: [?vf.passageVerseId],
        ),
      );
      expect(find.textContaining('Réponse attendue'), findsNothing);
    });

    testWidgets('le verset entier, avec sa référence', (tester) async {
      await afficher(tester, question, result: faux);
      final v = versetsMarc['Mark.4.40']!;
      expect(
        find.textContaining('Marc 4:40', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining(v.text, findRichText: true), findsOneWidget);
    });
  });

  group('encouragement', () {
    testWidgets('affiché sous la correction', (tester) async {
      await afficher(
        tester,
        question,
        result: juste,
        encouragement: 'Juste ! Vous connaissez bien ce passage.',
      );
      expect(
        find.text('Juste ! Vous connaissez bien ce passage.'),
        findsOneWidget,
      );
    });

    testWidgets('aucun message quand la banque n\'en a pas', (tester) async {
      await afficher(tester, question, result: juste);
      final carte = find.byType(Card);
      final textes = tester
          .widgetList<Text>(
            find.descendant(of: carte, matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .whereType<String>()
          .toList();
      expect(textes, ['Juste !']);
    });
  });
}
