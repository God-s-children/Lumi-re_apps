// LUM-091 : copie du corpus des assets dans le dossier de l'application,
// seulement quand sa version change.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/corpus_installer.dart';
import 'package:path/path.dart' as p;

/// Des assets factices : un manifeste de [version] et des octets.
({
  Future<String> Function(String) loadString,
  Future<ByteData> Function(String) loadBytes,
  int Function() copies,
})
assets(String version, List<int> octets) {
  var lectures = 0;
  return (
    loadString: (String a) async {
      expect(a, corpusManifestAsset);
      return jsonEncode({'corpus_version': version});
    },
    loadBytes: (String a) async {
      expect(a, corpusAsset);
      lectures++;
      return ByteData.sublistView(Uint8List.fromList(octets));
    },
    copies: () => lectures,
  );
}

void main() {
  late Directory dossier;
  setUp(() => dossier = Directory.systemTemp.createTempSync('lumiere'));
  tearDown(() => dossier.deleteSync(recursive: true));

  Future<File> installer(
    ({
      Future<String> Function(String) loadString,
      Future<ByteData> Function(String) loadBytes,
      int Function() copies,
    })
    a,
  ) => installCorpus(dossier, loadString: a.loadString, loadBytes: a.loadBytes);

  List<String> fichiers() => [
    for (final f in Directory(p.join(dossier.path, 'corpus')).listSync())
      p.basename(f.path),
  ]..sort();

  test('premier démarrage : le corpus est copié', () async {
    final a = assets('1.0.0', [1, 2, 3]);
    final f = await installer(a);
    expect(p.basename(f.path), 'corpus-1.0.0.sqlite');
    expect(f.readAsBytesSync(), [1, 2, 3]);
    expect(a.copies(), 1);
  });

  test('même version : rien n\'est recopié', () async {
    final a = assets('1.0.0', [1, 2, 3]);
    await installer(a);
    await installer(a);
    expect(a.copies(), 1);
    expect(fichiers(), ['corpus-1.0.0.sqlite']);
  });

  test('nouvelle version : nouveau fichier, l\'ancien est supprimé', () async {
    await installer(assets('1.0.0', [1, 2, 3]));
    final v2 = assets('1.1.0', [4, 5]);
    final f = await installer(v2);
    expect(f.readAsBytesSync(), [4, 5]);
    expect(fichiers(), ['corpus-1.1.0.sqlite']);
  });

  test('la base de l\'utilisateur n\'est jamais touchée', () async {
    final user = File(p.join(dossier.path, 'user.sqlite'))
      ..writeAsBytesSync([9, 9, 9]);
    await installer(assets('1.0.0', [1]));
    await installer(assets('2.0.0', [2]));
    expect(user.readAsBytesSync(), [9, 9, 9]);
  });

  test('aucun fichier temporaire ne reste', () async {
    await installer(assets('1.0.0', [1]));
    expect(fichiers().where((f) => f.endsWith('.tmp')), isEmpty);
  });

  test('une version avec des caractères spéciaux donne un nom sûr', () async {
    final f = await installer(assets('mini/provisoire 1', [1]));
    expect(p.basename(f.path), 'corpus-mini_provisoire_1.sqlite');
  });

  test('l\'asset embarqué correspond à son manifeste et au mini-corpus', () {
    final asset = File(p.join('assets', 'corpus', 'corpus.sqlite'));
    final manifeste = jsonDecode(
      File(p.join('assets', 'corpus', 'manifest.json')).readAsStringSync(),
    ) as Map<String, dynamic>;
    final octets = asset.readAsBytesSync();
    expect(sha256.convert(octets).toString(), manifeste['sha256']);
    expect(octets.length, manifeste['size']);
    // Même fichier que packages/domain/test/fixtures (LUM-008).
    expect(
      octets,
      File(
        p.join(
          '..',
          '..',
          'packages',
          'domain',
          'test',
          'fixtures',
          'mini_corpus_provisoire.sqlite',
        ),
      ).readAsBytesSync(),
    );
  });
}
