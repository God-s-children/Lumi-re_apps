/// Structure d'un livre lue dans son fichier USFM (LUM-032) : ce que le
/// parseur de LUM-011 retire du texte, mais qui aide à pré-annoter.
///
/// - les paroles de Jésus, balisées `\wj … \wj*` dans la Segond d'eBible.org ;
/// - les débuts de paragraphe (`\p`) ;
/// - les titres de section (`\s1`), qui précèdent un verset.
///
/// Les positions des paroles sont données dans le texte des versets tel que
/// le rend `parseUsfm` : c'est le texte que lit le contrôle des annotations
/// (LUM-030), donc celui des champs `debut` et `fin` de `locuteurs.yaml`.
library;

import '../books/osis_codes.dart';
import '../ids/verse_ids.dart';
import '../usfm/usfm_parser.dart';

/// Ce que l'USFM dit d'un verset, en plus de son texte.
class InfosVerset {
  /// Crée les informations d'un verset.
  const InfosVerset({
    this.parolesJesus = const [],
    this.debutParagraphe = false,
    this.titreSection,
  });

  /// Plages `(debut, fin)` des paroles de Jésus dans le texte du verset,
  /// `debut` inclus, `fin` exclue, sans espace au bord.
  final List<(int, int)> parolesJesus;

  /// Vrai si un `\p` précède ce verset.
  final bool debutParagraphe;

  /// Titre de section (`\s1`) placé juste avant ce verset, ou `null`.
  final String? titreSection;
}

/// Début et fin d'une parole de Jésus : caractères d'usage privé, absents
/// du texte biblique, insérés avant la lecture puis retirés.
const String _debutJesus = '\uE000';
const String _finJesus = '\uE001';

final RegExp _blanc = RegExp(r'\s');
final RegExp _ligneMarqueur = RegExp(r'^\\([a-z]+[0-9]*)(?: (.*))?$');
final RegExp _numero = RegExp(r'^(\d+)');
final RegExp _motBalise = RegExp(r'\\\+?w ([^|\\]*)(?:\|[^\\]*)?\\\+?w\*');

/// Lit la structure d'un texte USFM : une entrée par verset, indexée par
/// l'identifiant OSIS (`Mark.4.39`).
Map<String, InfosVerset> lireStructureUsfm(String usfm) {
  final paroles = _parolesJesus(usfm);
  final paragraphes = <String>{};
  final titres = <String, String>{};

  // Paragraphes et titres : un `\p` ou un `\s1` vaut pour le prochain `\v`.
  String? livre;
  int? chapitre;
  var paragraphe = false;
  String? titre;
  for (final brute in usfm.split('\n')) {
    final ligne = brute.replaceAll('\r', '').trimRight();
    final m = _ligneMarqueur.firstMatch(ligne);
    if (m == null) continue;
    final marqueur = m.group(1)!;
    final suite = m.group(2) ?? '';
    switch (marqueur) {
      case 'id':
        livre = suite.trim().split(' ').first;
      case 'c':
        chapitre = int.tryParse(suite.trim());
      case 'p':
        paragraphe = true;
      case 's1':
        titre = suite.replaceAllMapped(_motBalise, (x) => x.group(1)!).trim();
      case 'v':
        final numero = _numero.firstMatch(suite);
        if (livre == null || chapitre == null || numero == null) continue;
        final id = _id(livre, chapitre, int.parse(numero.group(1)!));
        if (paragraphe) paragraphes.add(id);
        if (titre != null && titre.isNotEmpty) titres[id] = titre;
        paragraphe = false;
        titre = null;
    }
  }

  return {
    for (final id in {...paroles.keys, ...paragraphes, ...titres.keys})
      id: InfosVerset(
        parolesJesus: paroles[id] ?? const [],
        debutParagraphe: paragraphes.contains(id),
        titreSection: titres[id],
      ),
  };
}

String _id(String livreUsfm, int chapitre, int verset) =>
    idVerset(livreDepuisUsfm(livreUsfm).osis, chapitre, verset);

/// Paroles de Jésus, verset par verset.
///
/// Le texte est lu deux fois par le parseur : tel quel, et avec des
/// sentinelles autour de chaque `\wj … \wj*`. Les deux lectures ne diffèrent
/// que par les sentinelles et les espaces : on les aligne pour obtenir les
/// positions dans le texte réel.
Map<String, List<(int, int)>> _parolesJesus(String usfm) {
  final marque = usfm
      .replaceAll(r'\wj*', '$_finJesus\\wj*')
      .replaceAll(RegExp(r'\\wj(?=\s)'), '\\wj $_debutJesus');
  final reels = parseUsfm(usfm);
  final marques = parseUsfm(marque);
  if (reels.length != marques.length) {
    throw StateError('lecture des paroles de Jésus : versets décalés');
  }
  final resultat = <String, List<(int, int)>>{};
  // Une parole peut commencer dans un verset et finir dans un suivant.
  var ouverte = false;
  for (var k = 0; k < reels.length; k++) {
    final texte = marques[k].texte;
    if (!ouverte && !texte.contains(_debutJesus)) continue;
    final id = idDepuisRawVerse(reels[k]);
    final (plages, encoreOuverte) = _aligner(
      texte,
      reels[k].texte,
      id,
      ouverte: ouverte,
    );
    if (plages.isNotEmpty) resultat[id] = plages;
    ouverte = encoreOuverte;
  }
  return resultat;
}

/// Positions des plages marquées de [marque] dans [reel]. [ouverte] : une
/// parole commencée dans un verset précédent continue au début de celui-ci.
/// Renvoie aussi vrai si une parole reste ouverte à la fin du verset.
(List<(int, int)>, bool) _aligner(
  String marque,
  String reel,
  String id, {
  required bool ouverte,
}) {
  final plages = <(int, int)>[];
  int? debut = ouverte ? 0 : null;
  var i = 0;
  var j = 0;
  while (i < marque.length) {
    final c = marque[i];
    if (c == _debutJesus) {
      // Le début se place sur le premier caractère non blanc qui suit.
      while (j < reel.length && _blanc.hasMatch(reel[j])) {
        j++;
      }
      debut = j;
      i++;
      continue;
    }
    if (c == _finJesus) {
      var fin = j;
      while (fin > 0 && _blanc.hasMatch(reel[fin - 1])) {
        fin--;
      }
      if (debut != null && fin > debut) plages.add((debut, fin));
      debut = null;
      i++;
      continue;
    }
    if (_blanc.hasMatch(c)) {
      i++;
      if (j < reel.length && _blanc.hasMatch(reel[j])) j++;
      continue;
    }
    while (j < reel.length && _blanc.hasMatch(reel[j])) {
      j++;
    }
    if (j >= reel.length || reel[j] != c) {
      throw StateError('$id : texte marqué et texte réel divergent');
    }
    i++;
    j++;
  }
  if (debut == null) return (plages, false);
  var fin = reel.length;
  while (fin > debut && _blanc.hasMatch(reel[fin - 1])) {
    fin--;
  }
  if (fin > debut) plages.add((debut, fin));
  return (plages, true);
}
