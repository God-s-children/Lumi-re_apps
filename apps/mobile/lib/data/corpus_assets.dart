import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Chemin de la base du corpus dans les assets (LUM-008, puis LUM-094),
/// **compressée en gzip** : 25 Mo de SQLite deviennent environ 6 Mo, sous la
/// limite de 25 Mio par fichier de Cloudflare Pages et plus légers à
/// télécharger. Le manifeste décrit la base **décompressée** (empreinte
/// SHA-256 et taille) : c'est elle qu'on vérifie.
const String corpusAsset = 'assets/corpus/corpus.sqlite.gz';

/// Chemin de son manifeste (même format que `build/manifest.json`).
const String corpusManifestAsset = 'assets/corpus/manifest.json';

/// Les deux premiers octets d'un fichier gzip (RFC 1952).
const List<int> _gzipMagic = [0x1f, 0x8b];

/// [bytes] commence par la signature gzip. Un corpus reçu **déjà
/// décompressé** (serveur qui l'a envoyé avec `Content-Encoding: gzip`, et
/// que le navigateur a décompressé lui-même) commence par l'en-tête SQLite :
/// il ne faut pas le décompresser une seconde fois.
bool isGzip(Uint8List bytes) =>
    bytes.length >= 2 && bytes[0] == _gzipMagic[0] && bytes[1] == _gzipMagic[1];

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
///
/// [actualSha256] : l'empreinte de [bytes], en hexadécimal, si l'appelant
/// l'a déjà calculée (le navigateur le fait bien plus vite, LUM-112).
void checkCorpusBytes(
  Uint8List bytes,
  Map<String, dynamic> manifest, {
  String? actualSha256,
}) {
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
  final actual = actualSha256 ?? sha256.convert(bytes).toString();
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
  final copy = Uint8List.fromList(bytes);
  setUserVersion(copy, userVersion);
  return copy;
}

/// Comme [withUserVersion], mais dans [bytes] lui-même : sur le Web, copier
/// 25 Mo entre JavaScript et WebAssembly se voit (LUM-112).
void setUserVersion(Uint8List bytes, int userVersion) {
  if (bytes.length < sqliteHeaderLength) {
    throw const CorpusIntegrityException("ce n'est pas un fichier SQLite.");
  }
  ByteData.sublistView(bytes).setUint32(_userVersionOffset, userVersion);
}

/// Le numéro de schéma inscrit dans [header], le début d'un fichier SQLite ;
/// `null` si [header] est trop court pour le contenir.
int? userVersionOf(Uint8List header) => header.length < _userVersionOffset + 4
    ? null
    : ByteData.sublistView(header).getUint32(_userVersionOffset);
