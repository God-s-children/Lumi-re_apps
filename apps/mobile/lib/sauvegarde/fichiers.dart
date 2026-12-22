import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Donner un fichier à l'utilisateur, et en recevoir un (LUM-100). Les tests
/// remplacent [fichiersProvider] : ni feuille de partage, ni sélecteur.
class Fichiers {
  const Fichiers();

  /// Un téléchargement sur le Web, la feuille de partage ailleurs.
  Future<void> donner(Uint8List octets, String nom) async {
    const type = 'application/gzip';
    if (kIsWeb) {
      await FilePicker.saveFile(fileName: nom, bytes: octets, mimeType: type);
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(octets, name: nom, mimeType: type)],
        // `XFile.fromData` perd son nom sur Android.
        fileNameOverrides: [nom],
      ),
    );
  }

  /// Le contenu du fichier choisi, ou `null` si l'utilisateur renonce.
  ///
  /// Tous les fichiers sont proposés : Android filtre par type et non par
  /// extension, et `.json.gz` n'a pas de type sûr. Le contenu est vérifié à
  /// la lecture.
  Future<Uint8List?> choisir() async =>
      await (await FilePicker.pickFile())?.readAsBytes();
}

final fichiersProvider = Provider<Fichiers>((ref) => const Fichiers());
