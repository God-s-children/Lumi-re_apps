/// Lecture des lexiques de `data/lexiques/` (LUM-020).
library;

import 'dart:io';

import 'package:domain/domain.dart';

/// Lit un lexique : un mot par ligne, déjà normalisé (`normaliser()` du
/// paquet `domain`), sans doublon. Les lignes vides sont ignorées.
///
/// Lève une [FormatException] sur un mot non normalisé ou en double, pour
/// qu'une erreur de saisie ne passe jamais inaperçue.
Set<String> lireLexique(File fichier) {
  final mots = <String>{};
  final lignes = fichier.readAsLinesSync();
  for (var i = 0; i < lignes.length; i++) {
    final mot = lignes[i].trim();
    if (mot.isEmpty) continue;
    if (normaliser(mot) != mot || mot.contains(' ')) {
      throw FormatException(
        '${fichier.path}, ligne ${i + 1} : « $mot » n’est pas un mot normalisé',
      );
    }
    if (!mots.add(mot)) {
      throw FormatException(
        '${fichier.path}, ligne ${i + 1} : « $mot » est en double',
      );
    }
  }
  return mots;
}
