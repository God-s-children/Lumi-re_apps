import 'dart:io';
import 'dart:typed_data';

/// Nom du corpus compressé, à côté de `corpus.sqlite` dans `build/`, et dans
/// les assets de l'application (`apps/mobile/assets/corpus/`).
const String nomCorpusCompresse = 'corpus.sqlite.gz';

/// Octet de l'en-tête gzip qui nomme le système de la machine (RFC 1952,
/// section 2.3.1).
const int _octetSysteme = 9;

/// « Système inconnu » (RFC 1952).
const int _systemeInconnu = 0xff;

/// [octets] (le corpus SQLite) compressés en gzip, **les mêmes sur toutes
/// les machines** : zlib n'écrit pas de date dans l'en-tête (champ à zéro),
/// mais il y écrit le système (Windows, Unix…). On le remplace par
/// « inconnu », pour que le fichier embarqué ne change pas selon la machine
/// qui l'a construit.
///
/// Le corpus en gzip pèse environ le quart de la base : c'est sa taille
/// compressée que limite `tailleMaxCorpus` (CORP-09), car c'est elle qui
/// est embarquée dans l'application et servie sur le Web.
Uint8List compresserCorpus(List<int> octets) {
  final compresse = Uint8List.fromList(GZipCodec(level: 9).encode(octets));
  compresse[_octetSysteme] = _systemeInconnu;
  return compresse;
}

/// Écrit [source] compressé dans [cible] ([compresserCorpus]) et rend la
/// taille écrite.
int ecrireCorpusCompresse(File source, File cible) {
  final compresse = compresserCorpus(source.readAsBytesSync());
  cible.writeAsBytesSync(compresse, flush: true);
  return compresse.length;
}
