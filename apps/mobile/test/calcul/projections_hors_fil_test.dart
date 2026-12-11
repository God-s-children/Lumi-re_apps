// LUM-093 : les projections complètes (état du livre, ouverture d'une
// série, bilan) donnent le même résultat dans un autre isolat que sur
// place. Ce test prouve aussi que tout ce qui part dans l'isolat et en
// revient n'est fait que de données.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/livre/etat_livre.dart';
import 'package:lumiere/series/session_serie.dart';

import '../series/reponses.dart';

/// Joue une série de découverte entière avec [executeur] : réponses justes,
/// sauf la deuxième. Rend la couche de données et le bilan.
Future<(DataLayer, SeriesReport)> jouer(Executeur executeur) async {
  final corpus = InMemoryCorpus.markSample();
  final donnees = DataLayer(
    corpus: corpus,
    events: InMemoryEventStore(),
    series: InMemorySeriesStore(),
    storage: 'mémoire',
    close: () async {},
  );
  var n = 0;
  final s = (await SessionSerie.ouvrir(
    donnees: donnees,
    generateur: const FakeSeriesGenerator(),
    validateur: LexicalAnswerValidator(
      ProperNameLexicon(await corpus.properNames()),
    ),
    idLivre: 'Mark',
    niveau: 1,
    nouvelId: () => 'id-${(n++).toString().padLeft(4, '0')}',
    maintenant: () => DateTime.utc(2026, 12, 10, 9).add(Duration(minutes: n)),
    executeur: executeur,
  ))!;
  while (!s.toutesRepondues) {
    final bonne = bonneReponse(s.question);
    await s.valider(switch (s.question.answerKey) {
      ChoiceAnswerKey(:final correctIndex) when s.index == 1 =>
        UserAnswer.choice(choiceIndex: (correctIndex + 1) % 4),
      _ => bonne,
    });
    await s.suivante();
  }
  return (donnees, s.bilan!);
}

void main() {
  test(
    'bilan d\'une série : le même dans un autre isolat que sur place',
    () async {
      final (_, direct) = await jouer(const ExecuteurDirect());
      final (_, isole) = await jouer(executeurDeLaPlateforme());
      expect(isole.score, direct.score);
      expect(isole.total, direct.total);
      expect(isole.state, direct.state);
      expect(isole.percentBefore, direct.percentBefore);
      expect(isole.percentAfter, direct.percentAfter);
      expect(isole.newMilestones, direct.newMilestones);
      expect(isole.unlockedLevels, direct.unlockedLevels);
      expect(isole.completedLevels, direct.completedLevels);
      expect(isole.total, greaterThan(0));
    },
  );

  test('état du livre : le même dans un autre isolat que sur place', () async {
    final (donnees, _) = await jouer(const ExecuteurDirect());
    final quand = DateTime.utc(2026, 12, 12);
    final direct = await chargerEtatLivre(donnees, 'Mark', maintenant: quand);
    final isole = await chargerEtatLivre(
      donnees,
      'Mark',
      maintenant: quand,
      executeur: executeurDeLaPlateforme(),
    );
    expect(isole.versetsVus, direct.versetsVus);
    expect(isole.versetsVus, greaterThan(0));
    expect(isole.versetsDus, direct.versetsDus);
    expect(isole.revisionProposee, direct.revisionProposee);
    expect(isole.niveaux.length, direct.niveaux.length);
    expect(
      [for (final n in isole.niveaux) n.etat],
      [for (final n in direct.niveaux) n.etat],
    );
  });

  test(
    'reprise d\'une série en cours : même position dans un autre isolat',
    () async {
      final corpus = InMemoryCorpus.markSample();
      final donnees = DataLayer(
        corpus: corpus,
        events: InMemoryEventStore(),
        series: InMemorySeriesStore(),
        storage: 'mémoire',
        close: () async {},
      );
      final validateur = LexicalAnswerValidator(
        ProperNameLexicon(await corpus.properNames()),
      );
      Future<SessionSerie> ouvrir(Executeur e) async =>
          (await SessionSerie.ouvrir(
            donnees: donnees,
            generateur: const FakeSeriesGenerator(),
            validateur: validateur,
            idLivre: 'Mark',
            niveau: 1,
            executeur: e,
          ))!;
      final premiere = await ouvrir(const ExecuteurDirect());
      await premiere.valider(bonneReponse(premiere.question));
      await premiere.suivante();
      await premiere.valider(bonneReponse(premiere.question));

      final reprise = await ouvrir(executeurDeLaPlateforme());
      expect(reprise.serie.id, premiere.serie.id);
      expect(reprise.index, 2);
      expect(reprise.justes, 2);
    },
  );
}
