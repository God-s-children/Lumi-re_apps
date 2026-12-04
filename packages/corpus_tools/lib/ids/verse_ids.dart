/// Identifiants stables des versets (LUM-012, CORP-02).
///
/// Format : `Livre.chapitre.verset` avec le code OSIS du livre
/// (`Mark.4.39`). Un identifiant ne change jamais ; un identifiant supprimé
/// est inscrit dans `data/source/ids_retires.txt` et n'est jamais réutilisé.
library;

import 'dart:io';

import '../books/osis_codes.dart';
import '../usfm/raw_verse.dart';

/// Forme d'un identifiant de verset : code OSIS, chapitre et verset
/// strictement positifs, sans zéro en tête.
final RegExp formatIdVerset = RegExp(
  r'^[1-3]?[A-Z][a-z]+\.[1-9][0-9]*\.[1-9][0-9]*$',
);

/// Identifiant du verset [verset] du chapitre [chapitre] du livre [osis].
String idVerset(String osis, int chapitre, int verset) {
  if (chapitre < 1 || verset < 1) {
    throw ArgumentError('chapitre et verset doivent être positifs');
  }
  livreDepuisOsis(osis);
  return '$osis.$chapitre.$verset';
}

/// Identifiant d'un verset lu dans un fichier USFM.
String idDepuisRawVerse(RawVerse verset) => idVerset(
  livreDepuisUsfm(verset.livreUsfm).osis,
  verset.chapitre,
  verset.verset,
);

/// Ordre numérique d'un verset : `rang × 1 000 000 + chapitre × 1 000 +
/// verset` (Marc 4:39 donne 41004039). Sert à trier et à chercher des plages.
int ordreNumerique(String osis, int chapitre, int verset) {
  if (chapitre < 1 || chapitre > 999 || verset < 1 || verset > 999) {
    throw ArgumentError('chapitre et verset doivent être entre 1 et 999');
  }
  return livreDepuisOsis(osis).rang * 1000000 + chapitre * 1000 + verset;
}

/// Attribue un identifiant à chaque verset, dans l'ordre donné.
///
/// Lève une [StateError] si deux versets ont le même identifiant, ou si un
/// identifiant figure parmi les [retires].
Map<String, RawVerse> attribuerIds(
  Iterable<RawVerse> versets, {
  Set<String> retires = const {},
}) {
  final resultat = <String, RawVerse>{};
  for (final verset in versets) {
    final id = idDepuisRawVerse(verset);
    if (retires.contains(id)) {
      throw StateError('$id est retiré et ne peut pas être réutilisé');
    }
    if (resultat.containsKey(id)) {
      throw StateError('identifiant en double : $id');
    }
    resultat[id] = verset;
  }
  return resultat;
}

/// Lit le registre des identifiants retirés : un identifiant par ligne ;
/// les lignes vides et celles qui commencent par `#` sont ignorées.
///
/// Lève une [FormatException] sur une ligne qui n'est pas un identifiant.
Set<String> lireIdsRetires(File registre) {
  final retires = <String>{};
  final lignes = registre.readAsLinesSync();
  for (var i = 0; i < lignes.length; i++) {
    final ligne = lignes[i].trim();
    if (ligne.isEmpty || ligne.startsWith('#')) continue;
    final id = ligne.split(RegExp(r'\s+')).first;
    if (!formatIdVerset.hasMatch(id)) {
      throw FormatException('ligne ${i + 1} : identifiant mal formé', ligne);
    }
    retires.add(id);
  }
  return retires;
}
