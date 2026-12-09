// LUM-081 : rendu correct, variable inconnue rejetée, message non relu
// rejeté.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  late Book marc;
  setUpAll(() async {
    marc = (await InMemoryCorpus.markSample().book('Mark'))!;
  });

  EncouragementContext contexte({
    EncouragementTrigger trigger = EncouragementTrigger.coverageMilestone,
    int? percentage,
    int? score,
    int? total,
  }) => EncouragementContext(
    trigger: trigger,
    eventId: 'e1',
    book: marc,
    categoryName: 'Évangiles',
    percentage: percentage,
    score: score,
    total: total,
    level: 3,
    seriesIndex: 0,
    revisionsDue: 4,
  );

  group('rendu', () {
    test('critère du ticket : 25 % de l’Évangile selon Marc', () {
      expect(
        renderEncouragement(
          'Vous avez étudié {pourcentage} % {livre.formeGenitive}.',
          contexte(percentage: 25),
        ),
        'Vous avez étudié 25$nbsp% de l’Évangile selon Marc.',
      );
    });

    test('toutes les variables de la liste fermée', () {
      expect(
        renderEncouragement(
          '{livre.nomCourt} | {livre.formeNominale} | {livre.formeGenitive} | '
          '{score}/{total} | niveau {niveau} | série {serie} | '
          '{pourcentage} | {categorie} | {revisionsDues}',
          contexte(percentage: 50, score: 8, total: 10),
        ),
        'Marc | l’Évangile selon Marc | de l’Évangile selon Marc | 8/10 | '
        'niveau 3 | série 1 | 50 | Évangiles | 4',
      );
    });

    test('typographie française : apostrophe et espaces insécables', () {
      expect(
        renderEncouragement(
          "Bravo ! C'est juste : « {score} sur {total} » ?",
          contexte(score: 9, total: 10),
        ),
        'Bravo$nbsp! C’est juste$nbsp: «${nbsp}9 sur 10$nbsp»$nbsp?',
      );
    });

    test('variable inconnue rejetée', () {
      expect(
        () => renderEncouragement('Bravo {prenom} !', contexte()),
        throwsArgumentError,
      );
      expect(templateProblems('Bravo {prenom} !'), [
        'variable inconnue : {prenom}',
      ]);
      expect(templateProblems('Bravo { !'), ['accolade sans variable']);
    });

    test('variable sans valeur : jamais d’accolade à l’écran', () {
      expect(
        () => renderEncouragement('{score}/{total}', contexte()),
        throwsStateError,
      );
    });
  });

  group('banque', () {
    const relu = EncouragementMessage(
      id: 'coverage_milestone_25_01',
      trigger: EncouragementTrigger.coverageMilestone,
      conditions: EncouragementConditions(milestone: 25),
      text: 'Vous avez étudié {pourcentage} % {livre.formeGenitive}.',
      reviewedBy: 'Djo145',
      reviewedOn: '2026-12-07',
      active: true,
    );

    // Le message générique (sans condition) de repli du même déclencheur.
    final generique = relu.copyWith(
      id: 'coverage_milestone_01',
      conditions: const EncouragementConditions(),
    );

    test('un message relu et actif est accepté', () {
      expect(relu.isReviewed, isTrue);
      expect(bankProblems([relu, generique]), isEmpty);
    });

    test('message non relu rejeté', () {
      final nonRelu = relu.copyWith(reviewedBy: '', reviewedOn: '');
      expect(bankProblems([nonRelu, generique]), [
        contains('message actif non relu'),
      ]);
      expect(
        bankProblems([relu.copyWith(reviewedOn: '7 décembre'), generique]),
        [contains('non relu')],
      );
      // Un brouillon inactif n'a pas besoin d'être relu.
      expect(bankProblems([nonRelu.copyWith(active: false)]), isEmpty);
    });

    test('repli : un message générique actif par déclencheur (ENC-05)', () {
      expect(bankProblems([relu]), [
        contains('aucun message actif sans condition'),
      ]);
    });

    test('variable inconnue rejetée, même dans un brouillon', () {
      final faux = relu.copyWith(text: 'Bravo {prenom} !', active: false);
      expect(bankProblems([faux]), [contains('variable inconnue')]);
    });

    test('longueur : 60 sous une question, 140 ailleurs (section 4.6 a)', () {
      // « Vous avez étudié 100 % de la première épître aux
      // Thessaloniciens. » : 65 caractères au plus long.
      expect(longestRenderedLength(relu.text), 65);
      expect(longestRenderedLength('{score}/{total}'), 7);

      const question = EncouragementMessage(
        id: 'question_correct_01',
        trigger: EncouragementTrigger.questionCorrect,
        text: 'Juste ! Vous connaissez bien ce passage.',
        reviewedBy: 'Djo145',
        reviewedOn: '2026-12-09',
        active: true,
      );
      expect(bankProblems([question]), isEmpty);
      // 60 caractères tout juste : accepté ; 61 : refusé.
      expect(bankProblems([question.copyWith(text: 'a' * 60)]), isEmpty);
      expect(bankProblems([question.copyWith(text: 'a' * 61)]), [
        contains('61 caractères au plus long, pour 60 permis'),
      ]);
      // Les variables comptent avec leur valeur la plus longue.
      expect(
        bankProblems([
          question.copyWith(
            text: 'Bravo, vous avancez dans {livre.formeNominale} !',
          ),
        ]),
        [contains('pour 60 permis')],
      );
      // Un message de bilan a droit à 140 caractères.
      expect(
        bankProblems([relu.copyWith(text: 'a' * 140), generique]),
        isEmpty,
      );
      expect(bankProblems([relu.copyWith(text: 'a' * 141), generique]), [
        contains('pour 140 permis'),
      ]);
      // Un brouillon peut encore être trop long : il sera raccourci.
      expect(
        bankProblems([question.copyWith(text: 'a' * 61, active: false)]),
        isEmpty,
      );
    });

    test('id en double et conditions incohérentes', () {
      final problemes = bankProblems([
        relu,
        relu.copyWith(
          conditions: const EncouragementConditions(
            scoreMin: 0.9,
            scoreMax: 0.5,
            milestone: 30,
          ),
        ),
      ]);
      expect(problemes, contains(contains('id en double')));
      expect(problemes, contains(contains('score_min plus grand')));
      expect(problemes, contains(contains('milestone doit valoir')));
    });

    test('JSON aux clés anglaises, sans conditions vides', () {
      final json = relu.toJson();
      expect(json['trigger'], 'coverage_milestone');
      expect(json['reviewed_by'], 'Djo145');
      expect(json['conditions'], {'milestone': 25});
      expect(EncouragementMessage.fromJson(json), relu);
    });
  });
}
