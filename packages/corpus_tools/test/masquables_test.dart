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
    expect(mots.map((m) => m.forme), ['vent', 'vent', 'mer']);
    expect(mots.last.score, lessThan(mots.first.score));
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
      for (final m in marc.pour('Pierre dit au Messie: voici trois barques.'))
        m.forme: m,
    };
    expect(mots['Pierre']!.categorie, CategorieMot.nomPropre);
    expect(mots['Messie']!.categorie, CategorieMot.titreDivin);
    expect(mots['barques']!.categorie, CategorieMot.autre);
    expect(mots['trois']!.categorie, CategorieMot.nombre);
    expect(mots['Pierre']!.score, greaterThanOrEqualTo(3));
    expect(mots['Messie']!.score, greaterThanOrEqualTo(2));
  });

  // D26 : on ne cache que ce qui demande de connaître le texte.
  List<String> formes(String t) => [for (final m in marc.pour(t)) m.forme];

  test('ni verbe, ni mot courant, ni titre qui se devine', () {
    expect(formes('L’Éternel parla, et Dieu le Seigneur répondit.'), isEmpty);
    expect(formes('Il marcha longtemps et vit deux hommes.'), isEmpty);
  });

  test('un mot ambigu ne compte qu’après un déterminant', () {
    expect(formes('Il ouvrit la porte.'), ['porte']);
    expect(formes('Il la porte, et on les porte.'), isEmpty);
    expect(formes('Porte cela.'), isEmpty);
  });

  test('ni participe, ni adjectif de même forme qu’un nom', () {
    expect(formes('Nous avons péché.'), isEmpty);
    expect(formes('Il a commis un péché.'), ['péché']);
    expect(formes('Vint une foule armée.'), ['foule']);
    expect(formes('Ils levèrent une armée.'), ['armée']);
    expect(formes('Ses fardeaux ne sont pas pénibles.'), ['fardeaux']);
    expect(formes('Elle était enceinte.'), isEmpty);
  });

  test('pas de nom commun en tête de phrase : la majuscule le trahirait', () {
    expect(formes('Pêcheurs et barques.'), ['barques']);
  });

  test('noms communs : aucun mot présent dans plus de 500 versets', () {
    final versets = <String, int>{};
    final mot = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);
    for (final (_, t) in parLivre.values.expand((v) => v)) {
      final vus = {
        for (final m in mot.allMatches(t)) m.group(0)!.toLowerCase(),
      };
      for (final f in vus) {
        versets[f] = (versets[f] ?? 0) + 1;
      }
    }
    for (final n in lexiques.nomsCommuns.followedBy(lexiques.nombres)) {
      expect(versets[n], isNotNull, reason: '$n : absent de la Bible');
    }
    for (final n in lexiques.nomsCommuns) {
      expect(versets[n], lessThanOrEqualTo(500), reason: n);
    }
  });

  test('positions : forme, normalisée et JSON', () {
    const t = 'Jésus pleura.';
    final m = marc.pour(t).first;
    expect(t.substring(m.debut, m.fin + 1), m.forme);
    final json = jsonDecode(masquablesEnJson([m])) as List<Object?>;
    expect((json.single! as Map<String, Object?>)['forme'], m.forme);
  });

  test('toute la Segond : presque chaque verset éligible a un mot masquable, '
      'et masquer puis remplir redonne le texte exact', () {
    var eligibles = 0;
    var sansMot = 0;
    parLivre.forEach((livre, versets) {
      final c = calcul(livre);
      final statuts = statutsEligibilite(data, versets, lexiques);
      for (final (id, t) in versets) {
        if (!statuts[id]!.eligible) continue;
        eligibles++;
        final mots = c.pour(t);
        if (mots.isEmpty) sansMot++;
        for (final m in mots) {
          expect(t.substring(m.debut, m.fin + 1), m.forme, reason: id);
          expect(remplir(masquer(t, m), m, m.forme), t, reason: id);
        }
      }
    });
    expect(eligibles, greaterThan(28000));
    // Ces versets servent aux autres questions (D26).
    expect(sansMot / eligibles, lessThan(0.04));
  });
}
