// Lecture de data/lexiques/noms_propres.yaml pour les tests du validateur,
// au format de la table proper_names de corpus.sqlite : une entrée par
// forme normalisée. Les entrées a_verifier (premier jet non relu) sont
// exclues, comme elles doivent l'être du corpus.
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

List<ProperName> loadProperNames() {
  final racine = loadYaml(
    File(p.join('..', '..', 'data', 'lexiques', 'noms_propres.yaml'))
        .readAsStringSync(),
  ) as YamlMap;
  return [
    for (final e in racine['noms'] as YamlList)
      if (e is YamlMap && e['a_verifier'] != true)
        for (final forme in {
          '${e['canonique']}',
          for (final v in (e['variantes'] as YamlList?) ?? YamlList()) '$v',
        })
          ProperName(
            normalizedForm: normaliser(forme),
            canonicalForm: '${e['canonique']}',
            type: '${e['type']}',
          ),
  ];
}
