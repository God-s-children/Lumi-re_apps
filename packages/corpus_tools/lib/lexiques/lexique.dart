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

/// Lit une liste de formes exactes, en minuscules et avec leurs accents
/// (`noms_communs.txt`, `nombres.txt`) : un mot par ligne, sans doublon. Les
/// lignes vides ou qui commencent par « # » sont ignorées.
Set<String> lireFormes(File fichier) {
  final formes = <String>{};
  final vues = <String>{};
  for (final ligne in fichier.readAsLinesSync()) {
    final forme = ligne.trim();
    if (forme.isEmpty || forme.startsWith('#')) continue;
    final nue = forme.startsWith('*') ? forme.substring(1) : forme;
    if (nue.isEmpty || nue != nue.toLowerCase() || nue.contains(' ')) {
      throw FormatException('${fichier.path} : « $forme » est mal écrit');
    }
    if (!vues.add(nue)) {
      throw FormatException('${fichier.path} : « $nue » est en double');
    }
    formes.add(forme);
  }
  return formes;
}
