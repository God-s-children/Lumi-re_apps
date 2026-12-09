import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// Chemin de la base du corpus dans les assets (LUM-008, puis LUM-094).
const String corpusAsset = 'assets/corpus/corpus.sqlite';

/// Chemin de son manifeste (même format que `build/manifest.json`).
const String corpusManifestAsset = 'assets/corpus/manifest.json';

/// Copie le corpus des assets dans [directory] (dossier de l'application),
/// s'il n'y est pas déjà dans la même version, et rend le fichier local
/// (LUM-091, CLI-03).
///
/// Le fichier local s'appelle `corpus-<version>.sqlite` : une nouvelle
/// version de l'application avec un nouveau corpus écrit un nouveau fichier,
/// puis supprime les anciens. La base de l'utilisateur (`user.sqlite`) n'est
/// jamais touchée. La copie passe par un fichier temporaire renommé à la
/// fin : un arrêt pendant la copie ne laisse pas de corpus à moitié écrit.
Future<File> installCorpus(
  Directory directory, {
  required Future<String> Function(String asset) loadString,
  required Future<ByteData> Function(String asset) loadBytes,
}) async {
  final manifest =
      jsonDecode(await loadString(corpusManifestAsset)) as Map<String, dynamic>;
  final version = '${manifest['corpus_version']}';
  final folder = Directory(p.join(directory.path, 'corpus'))
    ..createSync(recursive: true);
  final target = File(p.join(folder.path, 'corpus-${_safe(version)}.sqlite'));

  if (!target.existsSync()) {
    final data = await loadBytes(corpusAsset);
    final temporary = File('${target.path}.tmp');
    await temporary.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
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

/// Une version utilisable dans un nom de fichier.
String _safe(String version) =>
    version.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
