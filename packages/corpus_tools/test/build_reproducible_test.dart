// LUM-016 : deux builds du corpus donnent le même fichier (même SHA-256).
import 'dart:io';

import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/corpus/construction.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/livres_provisoires.dart';

void main() {
  final data = p.join(trouverRacine(Directory.current).path, 'data');
  final palier = PalierA.calculer(data);
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('corpus'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Manifeste construire(String nom, {bool marcSeul = false}) => construireCorpus(
    palier: palier,
    livres: [
      for (final l in livresProvisoires)
        if (!marcSeul || l.id == 'Mark') l,
    ],
    versionCorpus: lireVersionCorpus(data),
    empreinte: empreinteSources(data),
    sortie: File(p.join(tmp.path, nom)),
    dossierAnnotations: Directory(p.join(data, 'annotations')),
  );

  test('deux builds successifs donnent le même SHA-256', () {
    final a = construire('a.sqlite');
    final b = construire('b.sqlite');
    expect(a.sha256, b.sha256);
    expect(
      File(p.join(tmp.path, 'a.sqlite')).readAsBytesSync(),
      File(p.join(tmp.path, 'b.sqlite')).readAsBytesSync(),
    );
    expect(a.enJson(), b.enJson());
  });

  test(
    'reconstruire par-dessus un fichier existant donne le même résultat',
    () {
      final a = construire('c.sqlite');
      final b = construire('c.sqlite');
      expect(a.sha256, b.sha256);
    },
  );

  test('un corpus de Marc seul (J1) est lui aussi reproductible', () {
    final a = construire('m1.sqlite', marcSeul: true);
    final b = construire('m2.sqlite', marcSeul: true);
    expect(a.sha256, b.sha256);
    expect(a.livres, 1);
  });
}
