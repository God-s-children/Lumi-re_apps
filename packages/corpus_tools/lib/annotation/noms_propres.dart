/// Extraction automatique des noms propres candidats (LUM-021, ANN-A2).
///
/// Un candidat est un mot qui commence par une majuscule **hors début de
/// phrase** (début de verset, ou après `.`, `!`, `?`, `:`, `…`). La liste
/// est relue à la main dans LUM-022 : elle contient des faux positifs (mots
/// en tête de vers poétique, comme « Et » ou « Car »), que deux colonnes
/// aident à repérer.
library;

import 'package:domain/domain.dart';

/// Un mot : lettres, éventuellement reliées par des traits d'union
/// (`Jésus-Christ`, `Beth-Schémesch`). L'apostrophe sépare (`d’Israël`).
final RegExp _mot = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);

/// Caractères ignorés avant un mot pour savoir s'il commence une phrase.
const String _ouvrants = '   «“([—–';

/// Ponctuation qui termine une phrase.
const String _finsDePhrase = '.!?:…';

/// Un nom propre candidat.
class CandidatNomPropre {
  CandidatNomPropre._(this.forme, this.exempleId, this.extrait);

  /// Forme exacte, avec sa majuscule et ses accents (`Saül`).
  final String forme;

  /// Premier verset où la forme apparaît hors début de phrase.
  final String exempleId;

  /// Début du texte de ce verset.
  final String extrait;

  /// Occurrences hors début de phrase.
  int occurrences = 0;

  /// Occurrences de la même forme en minuscule (`pierre` pour `Pierre`).
  int enMinuscule = 0;

  /// Vrai si la forme normalisée est un mot vide (LUM-020).
  bool motVide = false;

  /// Même nom écrit autrement : mêmes lettres une fois les accents et la
  /// casse retirés (`Saul` pour `Saül`, `Egypte` pour `Égypte`), ou simple
  /// pluriel (`Lévites` pour `Lévite`). Signal fort pour LUM-022.
  final List<String> variantesOrthographe = [];

  /// Autres candidats à une lettre près (sans tenir compte des accents),
  /// pour les formes de 6 lettres ou plus (`Barsabbas` pour `Barsabas`).
  /// Signal faible : les noms bibliques se ressemblent souvent.
  final List<String> variantes = [];

  /// Indication pour le relecteur de LUM-022.
  String get suggestion {
    if (motVide) return 'mot vide : rejeter';
    if (enMinuscule > 0) return 'aussi en minuscule ($enMinuscule) : vérifier';
    return 'nom propre probable';
  }
}

/// Extrait les candidats des [versets] (identifiant, texte).
///
/// Le résultat est trié par nombre d'occurrences décroissant, puis par
/// forme : deux exécutions donnent la même liste.
List<CandidatNomPropre> extraireCandidats(
  Iterable<(String, String)> versets, {
  Set<String> motsVides = const {},
}) {
  final candidats = <String, CandidatNomPropre>{};
  final minuscules = <String, int>{};

  for (final (id, texte) in versets) {
    for (final m in _mot.allMatches(texte)) {
      final forme = m.group(0)!;
      final premiere = forme.substring(0, 1);
      if (premiere == premiere.toLowerCase()) {
        minuscules[forme] = (minuscules[forme] ?? 0) + 1;
        continue;
      }
      if (_debutDePhrase(texte, m.start)) continue;
      final extrait = texte.length > 80 ? '${texte.substring(0, 80)}…' : texte;
      candidats
          .putIfAbsent(forme, () => CandidatNomPropre._(forme, id, extrait))
          .occurrences++;
    }
  }

  for (final c in candidats.values) {
    final minuscule =
        c.forme.substring(0, 1).toLowerCase() + c.forme.substring(1);
    c
      ..enMinuscule = minuscules[minuscule] ?? 0
      ..motVide = motsVides.contains(normaliser(c.forme));
  }
  _signalerVariantes(candidats.values.where((c) => !c.motVide).toList());

  return candidats.values.toList()..sort((a, b) {
    final parNombre = b.occurrences.compareTo(a.occurrences);
    return parNombre != 0 ? parNombre : a.forme.compareTo(b.forme);
  });
}

bool _debutDePhrase(String texte, int position) {
  var i = position - 1;
  while (i >= 0 && _ouvrants.contains(texte[i])) {
    i--;
  }
  return i < 0 || _finsDePhrase.contains(texte[i]);
}

/// Longueur minimale (sans accents) pour chercher des variantes proches.
const int _longueurVariantesProches = 6;

void _signalerVariantes(List<CandidatNomPropre> candidats) {
  final cles = {for (final c in candidats) c: normaliser(c.forme)};
  final parCle = <String, List<CandidatNomPropre>>{};
  final parLongueur = <int, List<CandidatNomPropre>>{};
  for (final c in candidats) {
    final cle = cles[c]!;
    parCle.putIfAbsent(cle, () => []).add(c);
    if (cle.length >= _longueurVariantesProches) {
      parLongueur.putIfAbsent(cle.length, () => []).add(c);
    }
  }
  for (final c in candidats) {
    final cle = cles[c]!;
    final orthographe = <String>{
      for (final autre in [
        ...?parCle[cle],
        ...?parCle['${cle}s'],
        if (cle.endsWith('s')) ...?parCle[cle.substring(0, cle.length - 1)],
      ])
        if (!identical(autre, c)) autre.forme,
    };
    c.variantesOrthographe.addAll(orthographe.toList()..sort());

    if (cle.length < _longueurVariantesProches) continue;
    final proches = <String>{};
    for (
      var longueur = cle.length - 1;
      longueur <= cle.length + 1;
      longueur++
    ) {
      for (final autre
          in parLongueur[longueur] ?? const <CandidatNomPropre>[]) {
        if (identical(autre, c) || orthographe.contains(autre.forme)) continue;
        if (distanceEdition(cle, cles[autre]!, 1) <= 1) {
          proches.add(autre.forme);
        }
      }
    }
    c.variantes.addAll(proches.toList()..sort());
  }
}

/// Distance de Levenshtein entre [a] et [b], en s'arrêtant dès qu'elle
/// dépasse [limite] (le résultat vaut alors `limite + 1`).
int distanceEdition(String a, String b, int limite) {
  if ((a.length - b.length).abs() > limite) return limite + 1;
  var precedente = List<int>.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final courante = List<int>.filled(b.length + 1, 0)..[0] = i;
    var minimum = courante[0];
    for (var j = 1; j <= b.length; j++) {
      final cout = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      final valeur = [
        precedente[j] + 1,
        courante[j - 1] + 1,
        precedente[j - 1] + cout,
      ].reduce((x, y) => x < y ? x : y);
      courante[j] = valeur;
      if (valeur < minimum) minimum = valeur;
    }
    if (minimum > limite) return limite + 1;
    precedente = courante;
  }
  return precedente[b.length];
}

String _champCsv(Object valeur) {
  final texte = '$valeur';
  if (texte.contains(RegExp('[",\n]'))) {
    return '"${texte.replaceAll('"', '""')}"';
  }
  return texte;
}

/// Contenu de `build/noms_propres_candidats.csv`.
String candidatsEnCsv(List<CandidatNomPropre> candidats) {
  final b = StringBuffer()
    ..writeln(
      'forme,occurrences,en_minuscule,suggestion,variantes_orthographe,'
      'variantes_proches,exemple,extrait',
    );
  for (final c in candidats) {
    b.writeln(
      [
        c.forme,
        c.occurrences,
        c.enMinuscule,
        c.suggestion,
        c.variantesOrthographe.join(' ; '),
        c.variantes.join(' ; '),
        c.exempleId,
        c.extrait,
      ].map(_champCsv).join(','),
    );
  }
  return b.toString();
}
