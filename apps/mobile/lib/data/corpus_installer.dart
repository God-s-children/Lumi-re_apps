import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'corpus_assets.dart';
import 'corpus_database.dart';

export 'corpus_assets.dart';

/// Copie le corpus des assets dans [directory] (dossier de l'application),
/// s'il n'y est pas déjà dans la même version, et rend le fichier local
/// (LUM-091, CLI-03).
///
/// Le fichier local s'appelle `corpus-<version>.sqlite` : une nouvelle
/// version de l'application avec un nouveau corpus écrit un nouveau fichier,
/// puis supprime les anciens. La base de l'utilisateur (`user.sqlite`) n'est
/// jamais touchée. La copie passe par un fichier temporaire renommé à la
/// fin : un arrêt pendant la copie ne laisse pas de corpus à moitié écrit.
///
/// L'asset est compressé en gzip ([corpusAsset]) : il est décompressé
/// avant la vérification.
///
/// Avant la copie, les octets sont comparés à l'empreinte SHA-256 du
/// manifeste ([checkCorpusBytes]) : un corpus altéré n'est pas installé.
/// Le numéro de schéma attendu par Drift ([userVersion]) est inscrit dans
/// la copie **ici, une fois** : le fichier installé n'est ensuite ouvert
/// qu'en lecture seule.
Future<File> installCorpus(
  Directory directory, {
  required Future<String> Function(String asset) loadString,
  required Future<ByteData> Function(String asset) loadBytes,
  int userVersion = CorpusDatabase.version,
}) async {
  final manifest =
      jsonDecode(await loadString(corpusManifestAsset)) as Map<String, dynamic>;
  final version = '${manifest['corpus_version']}';
  final folder = Directory(p.join(directory.path, 'corpus'))
    ..createSync(recursive: true);
  final target = File(
    p.join(folder.path, 'corpus-${safeCorpusVersion(version)}.sqlite'),
  );

  // Une copie faite avant que le numéro de schéma soit inscrit à
  // l'installation est refaite : elle ne s'ouvrirait pas en lecture seule.
  if (!target.existsSync() || _userVersion(target) != userVersion) {
    final data = await loadBytes(corpusAsset);
    final bytes = gunzipCorpus(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    checkCorpusBytes(bytes, manifest);
    final temporary = File('${target.path}.tmp');
    await temporary.writeAsBytes(
      withUserVersion(bytes, userVersion),
      flush: true,
    );
    await temporary.rename(target.path);
  }

  // Les anciennes versions du corpus ne servent plus.
  for (final f in folder.listSync().whereType<File>()) {
    if (f.path != target.path && p.basename(f.path).startsWith('corpus-')) {
      f.deleteSync();
    }
  }
  return target;
}

/// Le corpus décompressé, si [bytes] est en gzip ; sinon [bytes] tel quel
/// (un corpus non compressé reste accepté).
Uint8List gunzipCorpus(Uint8List bytes) {
  if (!isGzip(bytes)) return bytes;
  try {
    return Uint8List.fromList(gzip.decode(bytes));
  } on FormatException catch (e) {
    throw CorpusIntegrityException('archive gzip illisible (${e.message}).');
  }
}

int? _userVersion(File file) {
  final reader = file.openSync();
  try {
    return userVersionOf(reader.readSync(sqliteHeaderLength));
  } finally {
    reader.closeSync();
  }
}
