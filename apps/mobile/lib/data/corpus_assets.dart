import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Chemin de la base du corpus dans les assets (LUM-008, puis LUM-094).
const String corpusAsset = 'assets/corpus/corpus.sqlite';

/// Chemin de son manifeste (même format que `build/manifest.json`).
const String corpusManifestAsset = 'assets/corpus/manifest.json';

/// Une version utilisable dans un nom de fichier ou de base.
String safeCorpusVersion(String version) =>
    version.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

/// Le corpus reçu n'est pas celui que décrit son manifeste : fichier
/// tronqué ou altéré (cache, CDN, déploiement à moitié fait). Il ne doit
/// pas être ouvert.
class CorpusIntegrityException implements Exception {
  const CorpusIntegrityException(this.message);

  final String message;

  @override
  String toString() => 'Corpus refusé : $message';
}

/// Vérifie que [bytes] est bien le corpus décrit par [manifest] : même
/// SHA-256 (LUM-016), et même taille quand le manifeste la donne. Lève une
/// [CorpusIntegrityException] sinon, y compris si le manifeste n'a pas
/// d'empreinte : un corpus qu'on ne peut pas vérifier n'est pas ouvert.
void checkCorpusBytes(Uint8List bytes, Map<String, dynamic> manifest) {
  final expected = manifest['sha256'];
  if (expected is! String || expected.isEmpty) {
    throw const CorpusIntegrityException(
      'le manifeste ne donne pas son empreinte SHA-256.',
    );
  }
  final size = manifest['size'];
  if (size is int && size != bytes.length) {
    throw CorpusIntegrityException(
      '${bytes.length} octets reçus, $size attendus.',
    );
  }
  final actual = sha256.convert(bytes).toString();
  if (actual != expected.toLowerCase()) {
    throw CorpusIntegrityException(
      'empreinte SHA-256 $actual, $expected attendue.',
    );
  }
}

/// Octets 60 à 63 de l'en-tête d'un fichier SQLite : son numéro de schéma
/// (`user_version`), gros-boutiste.
const int _userVersionOffset = 60;

/// Taille de l'en-tête d'un fichier SQLite.
const int sqliteHeaderLength = 100;

/// Une copie de [bytes] (un fichier SQLite) dont l'en-tête porte le numéro de
/// schéma [userVersion]. Drift trouve ainsi le corpus à la bonne version et
/// n'a rien à y écrire à l'ouverture.
Uint8List withUserVersion(Uint8List bytes, int userVersion) {
  if (bytes.length < sqliteHeaderLength) {
    throw const CorpusIntegrityException("ce n'est pas un fichier SQLite.");
  }
  final copy = Uint8List.fromList(bytes);
  ByteData.sublistView(copy).setUint32(_userVersionOffset, userVersion);
  return copy;
}

/// Le numéro de schéma inscrit dans [header], le début d'un fichier SQLite ;
/// `null` si [header] est trop court pour le contenir.
int? userVersionOf(Uint8List header) => header.length < _userVersionOffset + 4
    ? null
    : ByteData.sublistView(header).getUint32(_userVersionOffset);
