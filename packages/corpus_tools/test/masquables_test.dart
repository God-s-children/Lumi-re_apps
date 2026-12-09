// LUM-024 : mots masquables par verset.
import 'dart:convert';
import 'dart:io';

import 'package:corpus_tools/annotation/masquables.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  final lexiques = LexiquesPalierA.lire(data);
  final parLivre = <String, List<(String, String)>>{};
  for (final (id, texte) in textesVersets(data)) {
    parLivre.putIfAbsent(id.split('.').first, () => []).add((id, texte));
  }
  CalculMasquables calcul(String livre) =>
      lexiques.masquables(parLivre[livre]!);
  final marc = calcul('Mark');
  String texte(String id) => parLivre[id.substring(0, id.indexOf('.'))]!
      .firstWhere((v) => v.$1 == id)
      .$2;

  test('Marc 4:39 : les mots attendus, dans le bon ordre de score', () {
    final mots = marc.pour(texte('Mark.4.39'));
    expect(mots.map((m) => m.forme), [
      'réveillé',
      'calme',
      'Tais-toi',
      'cessa',
      'menaça',
      'Silence',
      'grand',
      'vent',
      'vent',
      'mer',
      'dit',
    ]);
    expect(mots.first.score, 3.0, reason: 'rare (+2) et long (+1)');
    expect(mots.last.score, lessThan(1));
  });

  test('deux mots identiques sont distingués par leur position', () {
    final vents = marc.pour(texte('Mark.4.39')).where((m) => m.forme == 'vent');
    expect(vents.map((m) => m.occurrence), [1, 2]);
    expect(vents.first.debut, isNot(vents.last.debut));
  });

  test('ni mots vides, ni négations', () {
    final formes = marc
        .pour('Il ne vit point le Seigneur, et Pierre ne dit rien.')
        .map((m) => m.normalise);
    expect(formes, isNot(contains('ne')));
    expect(formes, isNot(contains('point')));
    expect(formes, isNot(contains('rien')));
    expect(formes, isNot(contains('le')));
  });

  test('catégories et bonus : nom propre +3, titre divin +2', () {
    final mots = {
      for (final m in marc.pour('Pierre dit au Seigneur une parole.'))
        m.forme: m,
    };
    expect(mots['Pierre']!.categorie, CategorieMot.nomPropre);
    expect(mots['Seigneur']!.categorie, CategorieMot.titreDivin);
    expect(mots['parole']!.categorie, CategorieMot.autre);
    expect(mots['Pierre']!.score, greaterThanOrEqualTo(3));
    expect(mots['Seigneur']!.score, greaterThanOrEqualTo(2));
  });

  test('positions : forme, normalisée et JSON', () {
    const t = 'Jésus pleura.';
    final m = marc.pour(t).first;
    expect(t.substring(m.debut, m.fin + 1), m.forme);
    final json = jsonDecode(masquablesEnJson([m])) as List<Object?>;
    expect((json.single! as Map<String, Object?>)['forme'], m.forme);
  });

  test('toute la Segond : chaque verset éligible a au moins un mot masquable, '
      'et masquer puis remplir redonne le texte exact', () {
    var eligibles = 0;
    parLivre.forEach((livre, versets) {
      final c = calcul(livre);
      final statuts = statutsEligibilite(data, versets, lexiques);
      for (final (id, t) in versets) {
        if (!statuts[id]!.eligible) continue;
        eligibles++;
        final mots = c.pour(t);
        expect(mots, isNotEmpty, reason: id);
        for (final m in mots) {
          expect(t.substring(m.debut, m.fin + 1), m.forme, reason: id);
          expect(remplir(masquer(t, m), m, m.forme), t, reason: id);
        }
      }
    });
    expect(eligibles, greaterThan(28000));
  });
}
