import 'dart:typed_data';

/// Chemin de la base du corpus dans les assets (LUM-008, puis LUM-094).
const String corpusAsset = 'assets/corpus/corpus.sqlite';

/// Chemin de son manifeste (même format que `build/manifest.json`).
const String corpusManifestAsset = 'assets/corpus/manifest.json';

/// Une version utilisable dans un nom de fichier ou de base.
String safeCorpusVersion(String version) =>
    version.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

/// Une copie de [bytes] (un fichier SQLite) dont l'en-tête porte le numéro de
/// schéma [userVersion] (octets 60 à 63, gros-boutiste). Drift trouve ainsi
/// le corpus à la bonne version et n'a rien à y écrire à l'ouverture.
Uint8List withUserVersion(Uint8List bytes, int userVersion) {
  final copy = Uint8List.fromList(bytes);
  ByteData.sublistView(copy).setUint32(60, userVersion);
  return copy;
}
