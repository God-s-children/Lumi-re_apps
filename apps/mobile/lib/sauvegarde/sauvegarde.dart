import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';

/// Version du fichier `lumiere-sauvegarde-….json.gz` (LUM-100, CLI-05).
const int formatSauvegarde = 1;

/// Fichier refusé : corrompu, somme fausse, ou version inconnue.
class SauvegardeRefusee implements Exception {
  const SauvegardeRefusee(this.motif);

  final String motif;

  @override
  String toString() => 'Sauvegarde refusée : $motif';
}

/// Résultat d'un import : événements nouveaux, et total du fichier.
class ImportSauvegarde {
  const ImportSauvegarde({required this.ajoutes, required this.total});

  final int ajoutes;
  final int total;
}

/// Nom du fichier, en UTC : `lumiere-sauvegarde-AAAA-MM-JJ.json.gz`.
String nomFichierSauvegarde(DateTime date) {
  final d = date.toUtc();
  final mois = d.month.toString().padLeft(2, '0');
  final jour = d.day.toString().padLeft(2, '0');
  return 'lumiere-sauvegarde-${d.year}-$mois-$jour.json.gz';
}

/// Le journal compressé, avec un en-tête (version, date, nombre, SHA-256
/// du contenu).
Uint8List exporterSauvegarde(List<JournalEvent> evenements, {DateTime? date}) {
  final contenu = [for (final e in evenements) e.toJson()];
  final empreinte = sha256.convert(utf8.encode(jsonEncode(contenu))).toString();
  final document = jsonEncode({
    'format': formatSauvegarde,
    'exportedAt': (date ?? DateTime.now()).toUtc().toIso8601String(),
    'eventCount': evenements.length,
    'sha256': empreinte,
    'events': contenu,
  });
  return Uint8List.fromList(GZipEncoder().encode(utf8.encode(document)));
}

/// Vérifie le fichier et ajoute au journal ce qui n'y est pas déjà.
/// Un second import du même fichier n'ajoute rien.
Future<ImportSauvegarde> importerSauvegarde(
  Uint8List octets,
  EventStore journal,
) async {
  final List<int> brut;
  try {
    brut = GZipDecoder().decodeBytes(octets);
  } on Object {
    throw const SauvegardeRefusee('fichier illisible');
  }
  final Object? decode;
  try {
    decode = jsonDecode(utf8.decode(brut));
  } on Object {
    throw const SauvegardeRefusee('fichier illisible');
  }
  if (decode is! Map) throw const SauvegardeRefusee('fichier illisible');
  if (decode['format'] != formatSauvegarde) {
    throw const SauvegardeRefusee('version inconnue');
  }
  final events = decode['events'];
  if (events is! List) throw const SauvegardeRefusee('fichier illisible');
  final empreinte = sha256.convert(utf8.encode(jsonEncode(events))).toString();
  if (decode['sha256'] != empreinte || decode['eventCount'] != events.length) {
    throw const SauvegardeRefusee('somme de contrôle');
  }
  final lus = <JournalEvent>[];
  try {
    for (final e in events) {
      lus.add(JournalEvent.fromJson(Map<String, dynamic>.from(e as Map)));
    }
  } on Object {
    throw const SauvegardeRefusee('fichier illisible');
  }
  final ajoutes = await journal.appendAll(lus);
  return ImportSauvegarde(ajoutes: ajoutes, total: lus.length);
}
