/// Graines de série et de question (GEN-02, LUM-042).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../model/series.dart';

/// Premiers 32 bits de SHA-256(`profil|livre|niveau|type|index`).
///
/// [kind] est sérialisé avec [SeriesKind.name] (`discovery` / `review`).
int seriesSeed({
  required String profileId,
  required String bookId,
  required int level,
  required SeriesKind kind,
  required int index,
}) => _first32Bits('$profileId|$bookId|$level|${kind.name}|$index');

/// Graine d'une question : premiers 32 bits de SHA-256(`graineSerie|rang`).
///
/// [rank] commence à 0 (rang dans la série).
int questionSeed(int seriesSeedValue, int rank) =>
    _first32Bits('$seriesSeedValue|$rank');

int _first32Bits(String input) {
  final bytes = sha256.convert(utf8.encode(input)).bytes;
  return ((bytes[0] << 24) | (bytes[1] << 16) | (bytes[2] << 8) | bytes[3])
      .toUnsigned(32);
}
