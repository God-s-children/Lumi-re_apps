import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';

/// Version du fichier `lumiere-sauvegarde-….json.gz` (LUM-100, CLI-05).
const int formatSauvegarde = 1;

/// Pourquoi un fichier est refusé.
enum MotifRefus {
  /// Pas une sauvegarde de Lumière, ou une sauvegarde abîmée.
  illisible,

  /// Un format que cette version de l'application ne connaît pas.
  versionInconnue,
}

/// Le fichier n'a pas été importé : le journal n'a pas changé.
class SauvegardeRefusee implements Exception {
  const SauvegardeRefusee(this.motif);

  final MotifRefus motif;

  @override
  String toString() => 'Sauvegarde refusée : ${motif.name}';
}

/// Nom du fichier, à la date locale : `lumiere-sauvegarde-AAAA-MM-JJ.json.gz`.
String nomFichierSauvegarde(DateTime date) {
  String deux(int n) => n.toString().padLeft(2, '0');
  return 'lumiere-sauvegarde-${date.year}-${deux(date.month)}-'
      '${deux(date.day)}.json.gz';
}

/// Le journal compressé, avec un en-tête : version du format, date, nombre
/// d'événements et SHA-256 du contenu.
Uint8List exporterSauvegarde(
  List<JournalEvent> evenements, {
  required DateTime date,
}) {
  final contenu = [for (final e in evenements) e.toJson()];
  return _compresser({
    'format': formatSauvegarde,
    'exported_at': date.toUtc().toIso8601String(),
    'event_count': contenu.length,
    'sha256': _empreinte(contenu),
    'events': contenu,
  });
}

/// Vérifie [octets], puis ajoute à [journal] ce qui n'y est pas déjà (union :
/// un second import du même fichier n'ajoute rien). Renvoie le nombre de
/// réponses ajoutées ; les autres événements (séries, paliers) suivent sans
/// être comptés.
///
/// Lance [SauvegardeRefusee] sans rien écrire si le fichier n'est pas bon.
Future<int> importerSauvegarde(Uint8List octets, EventStore journal) async {
  final evenements = lireSauvegarde(octets);
  final connus = {for (final e in await journal.all()) e.eventId};
  final reponses = {
    for (final e in evenements)
      if (e is AnswerEvent && !connus.contains(e.eventId)) e.eventId,
  };
  await journal.appendAll(evenements);
  return reponses.length;
}

/// Les événements du fichier, une fois l'en-tête et l'empreinte vérifiés.
List<JournalEvent> lireSauvegarde(Uint8List octets) {
  final Object? document;
  try {
    document = jsonDecode(utf8.decode(GZipDecoder().decodeBytes(octets)));
  } on Object {
    throw const SauvegardeRefusee(MotifRefus.illisible);
  }
  if (document is! Map || document['format'] is! int) {
    throw const SauvegardeRefusee(MotifRefus.illisible);
  }
  // Avant l'empreinte : un format futur peut la calculer autrement.
  if (document['format'] != formatSauvegarde) {
    throw const SauvegardeRefusee(MotifRefus.versionInconnue);
  }
  final contenu = document['events'];
  if (contenu is! List ||
      document['event_count'] != contenu.length ||
      document['sha256'] != _empreinte(contenu)) {
    throw const SauvegardeRefusee(MotifRefus.illisible);
  }
  try {
    return [
      for (final e in contenu)
        JournalEvent.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  } on Object {
    // L'empreinte est bonne, donc le fichier est intact : il contient ce
    // qu'une version plus récente a écrit (un nouveau patron, D26).
    throw const SauvegardeRefusee(MotifRefus.versionInconnue);
  }
}

Uint8List _compresser(Map<String, Object?> document) =>
    Uint8List.fromList(GZipEncoder().encode(utf8.encode(jsonEncode(document))));

String _empreinte(List<Object?> contenu) =>
    sha256.convert(utf8.encode(jsonEncode(contenu))).toString();
