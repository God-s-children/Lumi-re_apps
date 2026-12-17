import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

/// Propose le fichier à l'utilisateur : feuille de partage sur Android,
/// téléchargement sur le Web (LUM-100).
Future<void> partagerSauvegarde(Uint8List octets, String nom) {
  return Share.shareXFiles([
    XFile.fromData(octets, name: nom, mimeType: 'application/gzip'),
  ]);
}

/// Le fichier choisi, ou `null` si l'utilisateur annule.
Future<Uint8List?> choisirSauvegarde() async {
  final fichiers = await FilePicker.pickFiles();
  if (fichiers.isEmpty) return null;
  return fichiers.first.readAsBytes();
}
