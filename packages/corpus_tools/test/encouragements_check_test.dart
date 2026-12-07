// LUM-081 : `corpus_tools encouragements check` refuse une variable
// inconnue, un message actif non relu, une clé ou un déclencheur inconnus.
import 'dart:io';

import 'package:corpus_tools/encouragements/bank_file.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  const relu = '''
- id: coverage_milestone_25_01
  trigger: coverage_milestone
  conditions: { milestone: 25 }
  text: "Vous avez étudié {pourcentage} % {livre.formeGenitive}."
  reviewed_by: Djo145
  reviewed_on: 2026-12-07
  active: true
- id: coverage_milestone_01
  trigger: coverage_milestone
  text: "Belle progression dans {livre.formeNominale}."
  reviewed_by: Djo145
  reviewed_on: 2026-12-07
  active: true
''';

  test('une banque correcte est lue sans problème', () {
    final banque = parseEncouragementBank(relu);
    expect(banque.problems, isEmpty);
    expect(banque.messages, hasLength(2));
    final m = banque.messages.first;
    expect(m.trigger, EncouragementTrigger.coverageMilestone);
    expect(m.conditions.milestone, 25);
    expect(m.reviewedOn, '2026-12-07');
    expect(m.active, isTrue);
  });

  test('variable inconnue rejetée', () {
    final banque = parseEncouragementBank(
      relu.replaceFirst('{pourcentage}', '{prenom}'),
    );
    expect(banque.problems, [contains('variable inconnue : {prenom}')]);
  });

  test('message actif non relu rejeté', () {
    final banque = parseEncouragementBank(
      relu.replaceFirst('  reviewed_by: Djo145\n', ''),
    );
    expect(banque.problems, [contains('message actif non relu')]);
  });

  test('clé, condition et déclencheur inconnus rejetés', () {
    expect(parseEncouragementBank('$relu  actif: true\n').problems, [
      contains('clé inconnue « actif »'),
    ]);
    expect(
      parseEncouragementBank(relu.replaceFirst('milestone: 25', 'palier: 25'))
          .problems,
      [contains('condition inconnue « palier »')],
    );
    expect(
      parseEncouragementBank(
        relu.replaceFirst('trigger: coverage_milestone', 'trigger: palier'),
      ).problems,
      [contains('trigger inconnu « palier »')],
    );
  });

  test('YAML qui n\'est pas une liste', () {
    expect(parseEncouragementBank('id: x').problems, [
      contains('une liste est attendue'),
    ]);
  });

  test('data/encouragements/banque.yaml passe le contrôle', () {
    final banque = readEncouragementBank(
      File(p.join('..', '..', 'data', 'encouragements', 'banque.yaml')),
    );
    expect(banque.problems, isEmpty);
    expect(banque.messages, isNotEmpty);
    // Chaque déclencheur a au moins un message (repli, ENC-05).
    expect(
      banque.messages.map((m) => m.trigger).toSet(),
      EncouragementTrigger.values.toSet(),
    );
  });
}
