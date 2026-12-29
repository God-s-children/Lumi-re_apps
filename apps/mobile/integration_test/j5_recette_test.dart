// LUM-149 : la recette du jalon J5, jouée dans la vraie application (vrai
// corpus, vrai générateur, vraies bases) contre la vraie API.
//
//   1. Jouer hors ligne sur le téléphone, puis se connecter.
//   2. Ouvrir un second appareil avec le même compte, y retrouver la
//      progression.
//   3. Jouer sur le second, puis voir le résultat sur le téléphone.
//   4. Se déconnecter, puis se reconnecter.
//   5. Supprimer le compte et vérifier qu'il est effacé.
//
// Les deux appareils sont deux applications séparées dans le même test :
// chacune a son dossier, ses préférences et son réseau. Seule la fenêtre de
// Google est remplacée par un compte de test, neuf à chaque lancement.
//
// Dans la CI et sur un poste, sans appareil : test/sync/recette_j5_test.dart.
// Sur l'émulateur Android, l'API d'essai étant démarrée sur le poste
// (apps/server/test/serveur_essai.dart) :
//   flutter test integration_test/j5_recette_test.dart -d <appareil> \
//     --dart-define=API_ESSAI=http://10.0.2.2:8099
//
// Le Web n'est pas joué ici : voir la liste de docs/runbooks/serveur.md.

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:material_ui/material_ui.dart';

import 'outils_recette.dart';

void main() => recetteJ5(const String.fromEnvironment('API_ESSAI'));

/// La recette contre l'API d'essai à l'adresse [api].
void recetteJ5(String api) {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  // Deux appareils, donc deux bases, dans un même test.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets(
    'J5 : hors ligne, connexion, second appareil, retour, '
    'déconnexion, suppression',
    (tester) async {
      final compte = 'recette-${DateTime.now().microsecondsSinceEpoch}';
      final telephone = await Appareil.neuf('telephone', api, compte);
      final ordinateur = await Appareil.neuf('ordinateur', api, compte);

      // 1. Hors ligne : une série, puis une connexion impossible.
      telephone.reseau.coupe = true;
      await prendre(tester, telephone);
      expect(await versetsVus(tester, telephone), startsWith('0 verset'));
      final premiere = await _jouerUneSerie(tester, telephone);
      final apresUneSerie = await versetsVus(tester, telephone);
      expect(apresUneSerie, isNot(startsWith('0 verset')));

      await ouvrirCompte(tester, telephone);
      await toucher(tester, find.text(boutonConnexion));
      await attendre(tester, find.textContaining('n\'a pas abouti'));
      expect(telephone.session.connecte, isFalse);
      expect(await telephone.reponses(), premiere);

      // Le réseau revient.
      telephone.reseau.coupe = false;
      await connecter(tester, telephone);
      await attendre(
        tester,
        find.text(
          '$premiere réponses de cet appareil ont été ajoutées '
          'à votre compte.',
        ),
      );

      // 2. Le même compte sur un second appareil, vide.
      await prendre(tester, ordinateur);
      expect(await versetsVus(tester, ordinateur), startsWith('0 verset'));
      await ouvrirCompte(tester, ordinateur);
      await connecter(tester, ordinateur);
      expect(await ordinateur.ids(), await telephone.ids());
      expect(await versetsVus(tester, ordinateur), apresUneSerie);

      // 3. Une série sur le second ; elle part seule, à la fin de la série.
      final seconde = await _jouerUneSerie(tester, ordinateur);
      final apresDeuxSeries = await versetsVus(tester, ordinateur);
      expect(apresDeuxSeries, isNot(apresUneSerie));
      final toutes = await ordinateur.ids();
      await jusqua(
        tester,
        'la série du second appareil part au serveur',
        () async => ordinateur.session.synchronises.containsAll(toutes),
      );

      // Rouvrir l'application sur le téléphone suffit à la recevoir.
      await prendre(tester, telephone);
      await jusqua(
        tester,
        'le téléphone reçoit la série du second appareil',
        () async => (await telephone.ids()).length == toutes.length,
      );
      expect(await telephone.ids(), toutes);
      expect(await telephone.reponses(), premiere + seconde);
      expect(await versetsVus(tester, telephone), apresDeuxSeries);

      // 4. Se déconnecter en gardant la progression, puis se reconnecter.
      await ouvrirCompte(tester, telephone);
      await toucher(tester, find.text('Se déconnecter'));
      await toucher(tester, find.text('Garder la progression'));
      await attendre(tester, find.text(boutonConnexion));
      expect(telephone.session.connecte, isFalse);
      expect(await telephone.ids(), toutes);
      await connecter(tester, telephone);
      expect(await telephone.ids(), toutes);
      expect(await versetsVus(tester, telephone), apresDeuxSeries);

      // 5. Supprimer le compte, avec les deux confirmations.
      await ouvrirCompte(tester, telephone);
      await toucher(tester, find.text('Supprimer mon compte'));
      await attendre(tester, find.textContaining('sur le serveur ?'));
      await toucher(tester, find.text('Continuer'));
      await attendre(tester, find.textContaining('seconde fois'));
      await toucher(tester, find.text('Continuer'));
      await attendre(tester, find.text(boutonConnexion));
      // La progression de l'appareil reste, comme l'écran l'a promis.
      expect(await telephone.ids(), toutes);

      // Le second appareil est prévenu, et ne perd rien non plus.
      await prendre(tester, ordinateur);
      await jusqua(
        tester,
        'la session du second appareil se ferme',
        () async => !ordinateur.session.connecte,
      );
      expect(await ordinateur.ids(), toutes);

      // Le serveur n'a plus rien : un appareil neuf, avec la même identité
      // Google, ne reçoit aucune réponse.
      final neuf = await Appareil.neuf('neuf', api, compte);
      await prendre(tester, neuf);
      await ouvrirCompte(tester, neuf);
      await connecter(tester, neuf);
      expect(await neuf.ids(), isEmpty);
      expect(await versetsVus(tester, neuf), startsWith('0 verset'));

      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: api.isEmpty,
    timeout: const Timeout(Duration(minutes: 8)),
  );
}

/// Joue une série de découverte de Marc, toute juste, jusqu'au bilan. Rend
/// le nombre de questions.
Future<int> _jouerUneSerie(WidgetTester tester, Appareil appareil) async {
  aller(appareil, '/livre/Mark');
  await toucher(tester, find.text('Nouvelle série'));
  await attendre(tester, find.textContaining('1/'));

  final donnees = await appareil.app.read(coucheDonneesProvider.future);
  final etat = projectJournal(await donnees.events.byBook('Mark')).book('Mark');
  final enCours = etat.series.values.singleWhere((s) => s.isInProgress);
  final questions = (await donnees.series.load(enCours.seriesId))!.questions;

  for (final (i, question) in questions.indexed) {
    await attendre(tester, find.text('${i + 1}/${questions.length}'));
    switch (question.answerKey) {
      case ChoiceAnswerKey(:final correctIndex):
        await toucher(tester, find.text('${'ABCD'[correctIndex]}.'));
        await toucher(tester, find.text('Valider'));
      case TypingAnswerKey(:final blanks):
        await attendre(tester, find.byType(TextField));
        for (final (j, trou) in blanks.indexed) {
          await tester.enterText(
            find.byType(TextField).at(j),
            trou.acceptedForms.first,
          );
        }
        await toucher(tester, find.text('Valider'));
      case OrderingAnswerKey():
        // L'ordre proposé est validé tel quel : juste ou non, peu importe.
        await toucher(tester, find.text('Valider'));
      case TrueFalseAnswerKey(:final isTrue):
        await toucher(tester, find.text(isTrue ? 'Vrai' : 'Faux'));
      case MatchingAnswerKey() && final cle:
        await associerPaires(tester, cle, juste: true);
        await toucher(tester, find.text('Valider'));
    }
    await toucher(
      tester,
      find.text(
        i < questions.length - 1 ? 'Question suivante' : 'Voir le bilan',
      ),
    );
  }
  await attendre(tester, find.textContaining('bonnes réponses'));
  return questions.length;
}
