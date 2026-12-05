// LUM-014 : data/livres.yaml décrit les 66 livres, sans trou ni champ vide.
import 'dart:io';

import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/corpus/livres.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// `dart test` s'exécute depuis packages/corpus_tools.
final String dossierData = p.normalize(
  p.join(Directory.current.path, '..', '..', 'data'),
);

void main() {
  final fichier = File(p.join(dossierData, 'livres.yaml'));
  final livres = lireLivres(fichier);

  test('66 entrées, rangs de 1 à 66 sans trou, dans l\'ordre canonique', () {
    expect(livres, hasLength(66));
    expect([for (final l in livres) l.rang], [for (var r = 1; r <= 66; r++) r]);
    expect(
      [for (final l in livres) l.id],
      [for (final c in codesLivres) c.osis],
    );
  });

  test('aucun champ vide', () {
    for (final l in livres) {
      for (final champ in [
        l.id,
        l.nomCourt,
        l.nomLong,
        l.formeNominale,
        l.formeGenitive,
        l.testament,
        l.categorie,
      ]) {
        expect(champ.trim(), isNotEmpty, reason: l.id);
        expect(champ, champ.trim(), reason: '${l.id} : espaces en trop');
      }
    }
  });

  test('catégories dans la liste fermée, 39 livres AT et 27 NT', () {
    final noms = {for (final c in categoriesLivres) c.nom};
    for (final l in livres) {
      expect(noms, contains(l.categorie), reason: l.id);
    }
    expect(livres.where((l) => l.testament == 'AT'), hasLength(39));
    expect(livres.where((l) => l.testament == 'NT'), hasLength(27));
    final parCategorie = <String, int>{};
    for (final l in livres) {
      parCategorie[l.categorie] = (parCategorie[l.categorie] ?? 0) + 1;
    }
    // Section 3.4 a du document des tickets.
    expect(parCategorie, {
      'Pentateuque': 5,
      'Livres historiques': 12,
      'Livres poétiques': 5,
      'Prophètes': 17,
      'Évangiles': 4,
      'Actes': 1,
      'Épîtres': 21,
      'Apocalypse': 1,
    });
  });

  test('chaque id est présent dans le corpus source (balise \\id USFM)', () {
    final usfm = Directory(p.join(dossierData, 'source', 'fraLSG', 'usfm'));
    final presents = <String>{
      for (final f in usfm.listSync().whereType<File>())
        if (RegExp(
              r'^\\id ([0-9A-Z]{3})',
              multiLine: true,
            ).firstMatch(f.readAsStringSync())
            case final m?)
          m.group(1)!,
    };
    for (final l in livres) {
      final code = codesLivres.firstWhere((c) => c.osis == l.id);
      expect(presents, contains(code.usfm), reason: l.id);
    }
  });

  test(r'noms recopiés tels quels de la Segond (balises \toc2 et \toc1)', () {
    final usfm = Directory(p.join(dossierData, 'source', 'fraLSG', 'usfm'));
    String? balise(String texte, String nom) => RegExp(
      r'^\\'
      '$nom'
      r' (.*)$',
      multiLine: true,
    ).firstMatch(texte)?.group(1)?.trim();
    final titres = <String, (String?, String?)>{
      for (final f in usfm.listSync().whereType<File>())
        if (balise(f.readAsStringSync(), 'id') case final id?)
          id.split(' ').first: (
            balise(f.readAsStringSync(), 'toc2'),
            balise(f.readAsStringSync(), 'toc1'),
          ),
    };
    for (final l in livres) {
      final code = codesLivres.firstWhere((c) => c.osis == l.id).usfm;
      expect(l.nomCourt, titres[code]!.$1, reason: '${l.id} : nom_court');
      expect(l.nomLong, titres[code]!.$2, reason: '${l.id} : nom_long');
    }
  });

  test('formes nominale et génitive bien construites', () {
    final nominale = RegExp(r"^(le |la |les |l')");
    final genitive = RegExp(r"^(du |de la |des |de l')");
    for (final l in livres) {
      expect(l.formeNominale, matches(nominale), reason: l.id);
      expect(l.formeGenitive, matches(genitive), reason: l.id);
    }
  });

  test('exemples du ticket et des encouragements (LUM-081)', () {
    MetaLivre livre(String id) => livres.firstWhere((l) => l.id == id);
    expect(livre('Gen').formeNominale, 'le livre de la Genèse');
    expect(livre('Gen').formeGenitive, 'du livre de la Genèse');
    expect(livre('Mark').formeNominale, "l'Évangile selon Marc");
    expect(livre('Mark').formeGenitive, "de l'Évangile selon Marc");
    expect(livre('1Cor').formeNominale, 'la première épître aux Corinthiens');
    expect(
      livre('1Cor').formeGenitive,
      'de la première épître aux Corinthiens',
    );
    expect(livre('Ps').formeNominale, 'le livre des Psaumes');
    expect(livre('Ps').formeGenitive, 'du livre des Psaumes');
  });

  test('relecture : nom du relecteur et date', () {
    final racine = loadYaml(fichier.readAsStringSync()) as YamlMap;
    final relecture = racine['relecture'] as YamlMap;
    expect('${relecture['relecteur']}'.trim(), isNotEmpty);
    expect(
      DateTime.tryParse('${relecture['date']}'),
      isNotNull,
      reason: 'date au format AAAA-MM-JJ',
    );
  });
}
