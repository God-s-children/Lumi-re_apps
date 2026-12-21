// LUM-091 : copie du corpus des assets dans le dossier de l'application,
// seulement quand sa version change.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/corpus_database.dart';
import 'package:lumiere/data/corpus_installer.dart';
import 'package:path/path.dart' as p;

/// Un faux fichier SQLite : un en-tête de 100 octets, puis [contenu].
Uint8List base(List<int> contenu) =>
    Uint8List.fromList([...List.filled(sqliteHeaderLength, 0), ...contenu]);

/// Ce que l'installation écrit pour [contenu] : le même fichier, avec le
/// numéro de schéma de Drift dans son en-tête.
Uint8List installe(List<int> contenu) =>
    withUserVersion(base(contenu), CorpusDatabase.version);

/// Des assets factices : un manifeste de [version] et un fichier fait de
/// [octets]. [empreinte] remplace l'empreinte SHA-256 du manifeste (`''`
/// pour ne pas en mettre) ; [taille] ajoute une taille au manifeste.
/// [envoi] transforme le fichier servi (par exemple, le compresse).
({
  Future<String> Function(String) loadString,
  Future<ByteData> Function(String) loadBytes,
  int Function() copies,
})
assets(
  String version,
  List<int> octets, {
  String? empreinte,
  int? taille,
  List<int> Function(Uint8List)? envoi,
}) {
  var lectures = 0;
  final fichier = base(octets);
  final servi = Uint8List.fromList(envoi == null ? fichier : envoi(fichier));
  return (
    loadString: (String a) async {
      expect(a, corpusManifestAsset);
      return jsonEncode({
        'corpus_version': version,
        if (empreinte != '')
          'sha256': empreinte ?? sha256.convert(fichier).toString(),
        'size': ?taille,
      });
    },
    loadBytes: (String a) async {
      expect(a, corpusAsset);
      lectures++;
      return ByteData.sublistView(servi);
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
    expect(f.readAsBytesSync(), installe([1, 2, 3]));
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
    expect(f.readAsBytesSync(), installe([4, 5]));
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

  group('intégrité (SEC-01) : un corpus altéré n\'est pas installé', () {
    Future<void> refuse(
      ({
        Future<String> Function(String) loadString,
        Future<ByteData> Function(String) loadBytes,
        int Function() copies,
      })
      a,
      String raison,
    ) async {
      await expectLater(
        installer(a),
        throwsA(
          isA<CorpusIntegrityException>().having(
            (e) => e.message,
            'message',
            contains(raison),
          ),
        ),
      );
      expect(fichiers(), isEmpty);
    }

    test('empreinte différente de celle du manifeste', () async {
      final autre = sha256.convert(base([9])).toString();
      await refuse(assets('1.0.0', [1, 2, 3], empreinte: autre), 'SHA-256');
    });

    test('manifeste sans empreinte', () async {
      await refuse(assets('1.0.0', [1, 2, 3], empreinte: ''), 'manifeste');
    });

    test('fichier tronqué : la taille ne correspond pas', () async {
      await refuse(assets('1.0.0', [1, 2, 3], taille: 4096), 'octets');
    });

    test('un octet changé suffit', () {
      final bon = base([1, 2, 3]);
      final manifeste = {'sha256': sha256.convert(bon).toString()};
      checkCorpusBytes(bon, manifeste);
      final change = Uint8List.fromList(bon)..[50] = 1;
      expect(
        () => checkCorpusBytes(change, manifeste),
        throwsA(isA<CorpusIntegrityException>()),
      );
    });

    test('l\'empreinte du manifeste peut être en majuscules', () {
      final bon = base([1, 2, 3]);
      checkCorpusBytes(bon, {
        'sha256': sha256.convert(bon).toString().toUpperCase(),
      });
    });
  });

  group('numéro de schéma (SEC-02) : inscrit à l\'installation', () {
    test('le fichier installé le porte', () async {
      final f = await installer(assets('1.0.0', [1, 2, 3]));
      expect(userVersionOf(f.readAsBytesSync()), CorpusDatabase.version);
    });

    test('une ancienne copie qui ne l\'a pas est refaite', () async {
      final ancien = File(p.join(dossier.path, 'corpus', 'corpus-1.0.0.sqlite'))
        ..createSync(recursive: true)
        ..writeAsBytesSync(base([1, 2, 3]));
      final a = assets('1.0.0', [1, 2, 3]);
      final f = await installer(a);
      expect(f.path, ancien.path);
      expect(a.copies(), 1);
      expect(f.readAsBytesSync(), installe([1, 2, 3]));
    });

    test('un fichier trop court pour être une base SQLite est refusé', () {
      expect(
        () => withUserVersion(Uint8List.fromList([1, 2, 3]), 1),
        throwsA(isA<CorpusIntegrityException>()),
      );
    });
  });

  group('asset compressé en gzip (corpus.sqlite.gz)', () {
    test('il est décompressé, vérifié puis installé', () async {
      final a = assets('1.0.0', [1, 2, 3], envoi: gzip.encode);
      final f = await installer(a);
      expect(f.readAsBytesSync(), installe([1, 2, 3]));
    });

    test('une archive tronquée n\'est pas installée', () async {
      final a = assets(
        '1.0.0',
        List.generate(5000, (i) => i * 7 % 251),
        envoi: (f) {
          final gz = gzip.encode(f);
          return gz.sublist(0, gz.length ~/ 2);
        },
      );
      await expectLater(installer(a), throwsA(isA<CorpusIntegrityException>()));
      expect(fichiers().where((f) => !f.endsWith('.tmp')), isEmpty);
    });

    test('isGzip reconnaît la signature, pas un en-tête SQLite', () {
      expect(isGzip(Uint8List.fromList(gzip.encode([1, 2]))), isTrue);
      expect(
        isGzip(Uint8List.fromList(utf8.encode('SQLite format 3'))),
        isFalse,
      );
      expect(isGzip(Uint8List(1)), isFalse);
    });
  });

  test('l\'asset embarqué correspond à son manifeste', () {
    final asset = File(p.join('assets', 'corpus', 'corpus.sqlite.gz'));
    expect(asset.path, endsWith(p.basename(corpusAsset)));
    final manifeste = jsonDecode(
      File(p.join('assets', 'corpus', 'manifest.json')).readAsStringSync(),
    ) as Map<String, dynamic>;
    final octets = gunzipCorpus(asset.readAsBytesSync());
    expect(sha256.convert(octets).toString(), manifeste['sha256']);
    expect(octets.length, manifeste['size']);
    expect(manifeste['books'], 66);
    expect(manifeste['verses'], greaterThan(30000));
  });
}
