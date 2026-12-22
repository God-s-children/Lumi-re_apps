// LUM-064 : corpus de cas du validateur (VAL-08).
@TestOn('vm')
library;

import 'dart:io';

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../support/lexicon_loader.dart';

void main() {
  late LexicalAnswerValidator validateur;
  late List<YamlMap> cas;

  setUpAll(() {
    validateur = LexicalAnswerValidator(ProperNameLexicon(loadProperNames()));
    final fichier = File('test/fixtures/validateur_cas.yaml');
    cas = [
      for (final e in loadYaml(fichier.readAsStringSync()) as YamlList)
        e as YamlMap,
    ];
  });

  Question question(String attendu, Severity severite) {
    return Question(
      fingerprint: 'cas',
      patternId: PatternId.fillBlankTyped,
      gridRow: 6,
      prompt: 'Complétez le verset.',
      passage: const [
        PassageSegment.text('… '),
        PassageSegment.blank(0),
        PassageSegment.text('.'),
      ],
      passageVerseId: 'Mark.1.1',
      supportVerseIds: const ['Mark.1.1'],
      answerKey: AnswerKey.typing(
        blanks: [
          Blank(acceptedForms: [attendu]),
        ],
        severity: severite,
      ),
      seed: 1,
      generatorVersion: 'test',
      corpusVersion: 'test',
    );
  }

  Severity severite(String nom) => switch (nom) {
    'lenient' => Severity.lenient,
    'normal' => Severity.normal,
    'strict' => Severity.strict,
    _ => throw FormatException('sévérité inconnue : $nom'),
  };

  test('au moins $validatorTestCorpusMin cas, toutes les catégories', () {
    expect(cas.length, greaterThanOrEqualTo(validatorTestCorpusMin));
    final categories = {for (final c in cas) '${c['categorie']}'};
    expect(
      categories,
      containsAll([
        'faute de frappe',
        'accent',
        'homonyme',
        'négation',
        'ordre',
        'paraphrase',
        'réponse vide',
        'réponse trop longue',
      ]),
    );
  });

  test('rapport par catégorie : homonymes, négations, refus à tort', () {
    final parCategorie = <String, List<bool>>{};
    var justesAttendus = 0;
    var refusATort = 0;
    final desaccords = <String>[];
    final acceptationsHomonyme = <String>[];
    final acceptationsNegation = <String>[];

    for (final c in cas) {
      final attendu = '${c['attendu']}';
      final saisie = '${c['saisie']}';
      final categorie = '${c['categorie']}';
      final statutAttendu = '${c['statut']}';
      final resultat = validateur.validate(
        question(attendu, severite('${c['severite']}')),
        UserAnswer.typing(blanks: [saisie]),
      );
      final juste = resultat.status == AnswerStatus.correct;
      final attenduJuste = statutAttendu == 'juste';
      final accord = juste == attenduJuste;
      parCategorie.putIfAbsent(categorie, () => []).add(accord);
      if (!accord) {
        desaccords.add(
          '$categorie: $attendu ← $saisie (${c['severite']}) '
          'attendu $statutAttendu',
        );
      }

      if (attenduJuste) {
        justesAttendus++;
        if (!juste) refusATort++;
      } else if (juste && categorie == 'homonyme') {
        acceptationsHomonyme.add('$attendu ← $saisie (${c['severite']})');
      } else if (juste && categorie == 'négation') {
        acceptationsNegation.add('$attendu ← $saisie (${c['severite']})');
      }
    }

    final rapport = StringBuffer('LUM-064 rapport par catégorie\n');
    for (final e in parCategorie.entries) {
      final ok = e.value.where((x) => x).length;
      rapport.writeln('  ${e.key}: $ok/${e.value.length}');
    }
    final taux = justesAttendus == 0 ? 0.0 : refusATort / justesAttendus;
    rapport.writeln(
      '  refus à tort: $refusATort/$justesAttendus '
      '(${(taux * 100).toStringAsFixed(1)} %)',
    );
    // ignore: avoid_print
    print(rapport);

    expect(desaccords, isEmpty, reason: desaccords.join('\n'));
    expect(
      acceptationsHomonyme,
      isEmpty,
      reason: acceptationsHomonyme.join(', '),
    );
    expect(
      acceptationsNegation,
      isEmpty,
      reason: acceptationsNegation.join(', '),
    );
    expect(taux, lessThanOrEqualTo(validatorMaxFalseRejectionRate));
  });
}
