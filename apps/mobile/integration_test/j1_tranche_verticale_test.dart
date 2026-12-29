// LUM-094 : la tranche verticale du jalon J1, jouée dans la vraie
// application (vraie couche de données, vrai générateur, vrai validateur).
//
//   1. Ouvrir l'application, choisir Marc, niveau 1.
//   2. Jouer une série complète, avec au moins 5 réponses fausses.
//   3. Voir le retour de chaque question.
//   4. Voir le pourcentage de Marc augmenter.
//   5. Avancer l'horloge d'un jour, voir la révision proposée et la faire.
//   7. Fermer l'application au milieu de la série, la rouvrir, et reprendre
//      sur la même question.
//
// Le point 6 (les 9 patrons) est vérifié par
// test/calcul/outils_test_test.dart : tant que le corpus n'a pas les
// événements de Marc, « ordre » ne peut pas apparaître.
//
// À lancer sur une installation neuve (journal vide) :
//   flutter test integration_test/j1_tranche_verticale_test.dart -d <appareil>
//
// La fermeture « brutale » est ici la destruction de l'application et de
// sa couche de données, sans abandon ni fin de série ; tuer le processus
// lui-même ne se fait pas depuis un test.
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:material_ui/material_ui.dart';

/// Nombre de réponses fausses données dans la série de découverte.
const int fausses = 6;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  /// Attend que [cible] soit à l'écran : les lectures de la base et la
  /// construction d'une série (dans un autre isolat) prennent un vrai temps.
  Future<void> attendre(
    WidgetTester tester,
    Finder cible, {
    Duration delai = const Duration(seconds: 30),
  }) async {
    final fin = DateTime.now().add(delai);
    while (cible.evaluate().isEmpty) {
      if (DateTime.now().isAfter(fin)) {
        final textes = [
          for (final t in tester.widgetList<Text>(find.byType(Text)))
            t.data ?? t.textSpan?.toPlainText() ?? '',
        ].join(' | ');
        final saisies = [
          for (final e in tester.widgetList<EditableText>(
            find.byType(EditableText),
          ))
            e.controller.text,
        ];
        final boutons = [
          for (final b in tester.widgetList<FilledButton>(
            find.byType(FilledButton),
          ))
            b.onPressed == null ? 'inactif' : 'actif',
        ];
        fail(
          'Pas trouvé : $cible. Saisies : $saisies. Boutons : $boutons. '
          'À l\'écran : $textes',
        );
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Laisse finir l'animation d'entrée de l'écran.
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await attendre(tester, cible);
    await tester.ensureVisible(cible.first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(cible.first);
    await tester.pump(const Duration(milliseconds: 300));
  }

  ProviderContainer conteneurDe(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(LumiereApp)));

  /// La série en cours du livre, lue dans le journal et le magasin.
  Future<Series> serieEnCours(WidgetTester tester, SeriesKind genre) async {
    final donnees = await conteneurDe(tester)
        .read(coucheDonneesProvider.future);
    final etat = projectJournal(await donnees.events.byBook('Mark'))
        .book('Mark');
    final enCours = etat.series.values.singleWhere(
      (s) => s.kind == genre && s.isInProgress,
    );
    return (await donnees.series.load(enCours.seriesId))!;
  }

  /// Répond à la question [q] affichée, juste ou faux, et vérifie le retour.
  /// Rend vrai si la réponse a été jugée juste.
  Future<bool> repondre(
    WidgetTester tester,
    Question q, {
    required bool juste,
  }) async {
    switch (q.answerKey) {
      case ChoiceAnswerKey(:final correctIndex, :final choices):
        final i = juste ? correctIndex : (correctIndex + 1) % choices.length;
        await toucher(tester, find.text('${'ABCD'[i]}.'));
        await toucher(tester, find.text('Valider'));
      case TypingAnswerKey(:final blanks):
        await attendre(tester, find.byType(TextField));
        for (final (i, b) in blanks.indexed) {
          await tester.enterText(
            find.byType(TextField).at(i),
            juste ? b.acceptedForms.first : 'zzz',
          );
        }
        await tester.pump(const Duration(milliseconds: 100));
        await toucher(tester, find.text('Valider'));
      case OrderingAnswerKey():
        // L'ordre proposé est mélangé : le valider tel quel.
        await toucher(tester, find.text('Valider'));
      case TrueFalseAnswerKey(:final isTrue):
        await toucher(tester, find.text(juste == isTrue ? 'Vrai' : 'Faux'));
      case MatchingAnswerKey(:final right, :final correctRightIndices):
        for (final (i, attendu) in correctRightIndices.indexed) {
          final voulu = juste ? attendu : (attendu + 1) % right.length;
          await toucher(
            tester,
            find.byType(DropdownButtonFormField<int>).at(i),
          );
          await toucher(tester, find.text(right[voulu]).last);
        }
        await toucher(tester, find.text('Valider'));
    }
    // Le retour : une phrase, et la réponse attendue, sauf après une
    // réponse juste que l'écran montre déjà (une case verte, l'ordre remis).
    await attendre(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data == 'Juste !' ||
                w.data == 'Ce n\'est pas la bonne réponse.'),
      ),
    );
    final jugeeJuste = find.text('Juste !').evaluate().isNotEmpty;
    final attendueVisible = !jugeeJuste || q.answerKey is TypingAnswerKey;
    expect(
      find.textContaining('Réponse attendue'),
      attendueVisible ? findsWidgets : findsNothing,
    );
    if (q.answerKey is! OrderingAnswerKey) {
      expect(
        jugeeJuste,
        juste,
        reason: 'question ${q.fingerprint} (${q.patternId})',
      );
    }
    return jugeeJuste;
  }

  /// Remonte avec le bouton retour de la barre du haut, jusqu'à l'accueil.
  Future<void> revenirAccueil(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      if (find.text('Faire un quiz').evaluate().isNotEmpty) return;
      await toucher(tester, find.byTooltip('Retour'));
    }
    await attendre(tester, find.text('Faire un quiz'));
  }

  Future<void> ouvrirMarc(WidgetTester tester) async {
    await toucher(tester, find.text('Faire un quiz'));
    // Le catalogue (LUM-095) liste les 66 livres : Marc est plus bas, dans
    // les Évangiles, et la liste ne construit que ce qui est à l'écran.
    await attendre(tester, find.text('Pentateuque'));
    await tester.scrollUntilVisible(
      find.text('Marc'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await toucher(tester, find.text('Marc'));
    await attendre(tester, find.textContaining(RegExp(r'versets? vus? sur')));
  }

  testWidgets('J1 : Marc, une série avec 6 réponses fausses, reprise après '
      'fermeture, pourcentage, puis révision le lendemain', (tester) async {
    await tester.pumpWidget(
      ProviderScope(key: UniqueKey(), child: const LumiereApp()),
    );

    // 1. Choisir Marc, niveau 1.
    await ouvrirMarc(tester);
    expect(
      find.textContaining(RegExp(r'^0 verset vu sur')),
      findsOneWidget,
      reason: 'ce test demande une installation neuve (journal vide)',
    );
    await toucher(tester, find.text('Nouvelle série'));
    await attendre(tester, find.textContaining('1/'));

    final serie = await serieEnCours(tester, SeriesKind.discovery);
    final total = serie.questions.length;
    expect(total, greaterThan(fausses));
    expect(find.text('1/$total'), findsOneWidget);

    // 2 et 3. Les trois premières questions, fausses.
    for (var i = 0; i < 3; i++) {
      expect(await repondre(tester, serie.questions[i], juste: false), isFalse);
      await toucher(tester, find.text('Question suivante'));
      await attendre(tester, find.text('${i + 2}/$total'));
    }

    // 7. Fermeture au milieu de la série (question 4, sans réponse), puis
    // réouverture : une application neuve, une couche de données rouverte.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(
      ProviderScope(key: UniqueKey(), child: const LumiereApp()),
    );
    await ouvrirMarc(tester);
    await toucher(tester, find.text('Continuer'));
    await attendre(tester, find.text('4/$total'));
    final reprise = await serieEnCours(tester, SeriesKind.discovery);
    expect(reprise.id, serie.id);
    expect(reprise, serie);

    // Le reste : fausses jusqu'à 6, puis justes.
    var justes = 0;
    for (var i = 3; i < total; i++) {
      final juste = i >= fausses;
      if (await repondre(tester, serie.questions[i], juste: juste)) justes++;
      if (i < total - 1) {
        await toucher(tester, find.text('Question suivante'));
        await attendre(tester, find.text('${i + 2}/$total'));
      }
    }
    expect(total - justes, greaterThanOrEqualTo(5));

    // 4. Le bilan : le score, et le pourcentage de Marc qui a augmenté.
    await toucher(tester, find.text('Voir le bilan'));
    await attendre(tester, find.text('$justes/$total bonnes réponses'));
    expect(find.textContaining('0 % avant cette série'), findsOneWidget);
    await toucher(tester, find.text('Revenir au livre'));
    await attendre(
      tester,
      find.textContaining('Dernière série : $justes/$total'),
    );
    expect(find.textContaining(RegExp(r'^0 verset vu sur')), findsNothing);
    // Les versets manqués ne sont dus que demain : pas encore de révision.
    expect(find.textContaining('à revoir'), findsNothing);

    // 5. Un jour plus tard sur l'horloge de test (outils des paramètres).
    await revenirAccueil(tester);
    await toucher(tester, find.byTooltip('Paramètres'));
    // Les outils de test sont en bas des paramètres.
    await attendre(tester, find.text('Apparence'));
    await tester.scrollUntilVisible(
      find.text("Avancer d'un jour"),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await toucher(tester, find.text('Avancer d\'un jour'));
    await attendre(tester, find.text('Horloge : avancée d\'1 jour.'));
    await revenirAccueil(tester);

    // La révision est proposée dès l'accueil ; on la fait, toute juste.
    await toucher(tester, find.textContaining('versets à revoir'));
    await attendre(tester, find.textContaining('1/'));
    final revision = await serieEnCours(tester, SeriesKind.review);
    final n = revision.questions.length;
    expect(n, greaterThanOrEqualTo(5));
    // Aucune question de la découverte n'est reposée telle quelle (GEN-09).
    expect(
      {for (final q in revision.questions) q.fingerprint}
          .intersection({for (final q in serie.questions) q.fingerprint}),
      isEmpty,
    );
    for (var i = 0; i < n; i++) {
      await repondre(tester, revision.questions[i], juste: true);
      if (i < n - 1) {
        await toucher(tester, find.text('Question suivante'));
        await attendre(tester, find.text('${i + 2}/$n'));
      }
    }
    await toucher(tester, find.text('Voir le bilan'));
    await attendre(tester, find.text('Révision terminée'));
  });
}
