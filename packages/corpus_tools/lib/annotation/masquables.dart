/// Mots masquables par verset (LUM-024, ANN-A3).
///
/// Pour chaque verset éligible, la liste des mots qu'on ne trouve qu'en
/// connaissant le texte (D26, #229) : noms propres, titres divins, nombres et
/// noms communs de `noms_communs.txt`. Jamais un verbe ni un mot courant.
/// Chaque mot a sa position exacte et un score : nom propre
/// +3, titre divin +2, rareté dans le livre façon IDF de +0 à +2, au moins
/// 5 lettres +1. C'est la matière première des questions à trous.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:domain/domain.dart';

/// Catégories d'un mot masquable.
abstract final class CategorieMot {
  /// Nom propre du lexique (LUM-022).
  static const nomPropre = 'nom_propre';

  /// Titre divin (`titres_divins.txt`).
  static const titreDivin = 'titre_divin';

  /// Nombre (`nombres.txt`).
  static const nombre = 'nombre';

  /// Nom commun (`noms_communs.txt`).
  static const autre = 'autre';
}

/// Mot : lettres, éventuellement liées par un tiret (`Tais-toi`, `est-ce`).
/// L'apostrophe n'est pas un lien : `l'homme` reste deux jetons, et les
/// mots entiers du type `aujourd'hui` sont filtrés à part.
final RegExp _mot = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);
final RegExp _lettre = RegExp(r'\p{L}', unicode: true);

/// Caractères ignorés avant un mot pour savoir s'il commence une phrase.
const String _ouvrants = ' \t«‹"“([—–-';

/// Ponctuation qui termine une phrase.
const String _finsDePhrase = '.!?:…';

/// Mots entiers coupés par l'apostrophe (formes affichées, minuscules).
const List<String> _motsEntiersVides = [
  "aujourd'hui",
  'aujourd’hui',
  "quelqu'un",
  'quelqu’un',
];

/// Clitiques admis dans un composé (`a-t-il`, `est-ce`).
const Set<String> _clitiques = {
  't',
  'ce',
  'il',
  'elle',
  'on',
  'je',
  'tu',
  'nous',
  'vous',
};

/// Titres qu'on devine toujours (« L'____ parla à Moïse », D26).
const Set<String> _titresDevines = {'eternel', 'dieu', 'seigneur'};

/// Devant un verbe, jamais devant un nom.
const Set<String> _pronoms = {
  'il', 'ils', 'elle', 'elles', 'je', 'j', 'tu', 'on', 'nous', 'vous', //
  'ne', 'n', 'se', 's', 'me', 'm', 'te', 't', 'y', 'qui',
};

/// Devant un nom, jamais devant un verbe.
const Set<String> _determinantsSurs = {
  'un', 'une', 'des', 'du', 'au', 'aux', 'ce', 'cet', 'cette', 'ces', //
  'mon', 'ton', 'son', 'ma', 'ta', 'sa', 'mes', 'tes', 'ses',
  'notre', 'nos', 'votre', 'vos', 'leurs', 'chaque', 'plusieurs', 'quelques',
};

/// Devant un nom ou un verbe (« la porte », « il la porte »).
const Set<String> _articles = {'le', 'la', 'l', 'les', 'leur'};

/// Mot collé à gauche de [position], normalisé, et sa position ; `null` si
/// une ponctuation ou le début du verset les sépare.
(String, int)? _motAGauche(String texte, int position) {
  final fin = position - 1;
  if (fin < 1 || !" '’".contains(texte[fin])) return null;
  var debut = fin;
  while (debut > 0 &&
      (texte[debut - 1] == '-' || _lettre.hasMatch(texte[debut - 1]))) {
    debut--;
  }
  if (debut == fin) return null;
  return (normaliser(texte.substring(debut, fin)), debut);
}

/// Vrai si le mot à [position] suit un déterminant, et non un pronom.
bool _apresDeterminant(String texte, int position) {
  final gauche = _motAGauche(texte, position);
  if (gauche == null) return false;
  if (_determinantsSurs.contains(gauche.$1)) return true;
  if (!_articles.contains(gauche.$1)) return false;
  final avant = _motAGauche(texte, gauche.$2);
  return avant == null || !_pronoms.contains(avant.$1);
}

/// Teste si le mot à [position] commence une phrase.
bool _debutDePhrase(String texte, int position) {
  var i = position - 1;
  while (i >= 0 && _ouvrants.contains(texte[i])) {
    i--;
  }
  return i < 0 || _finsDePhrase.contains(texte[i]);
}

/// Vrai si le mot qui commence à [position] suit une apostrophe (« d’On »).
bool _apresElision(String texte, int position) =>
    position > 0 && (texte[position - 1] == '’' || texte[position - 1] == "'");

/// Teste si [start, end) est un fragment d'un mot entier vide (apostrophe).
bool _estFragmentMotEntierVide(String texte, int start, int end) {
  final lower = texte.toLowerCase();
  for (final mot in _motsEntiersVides) {
    var from = 0;
    while (true) {
      final i = lower.indexOf(mot, from);
      if (i < 0) break;
      if (start >= i && end <= i + mot.length) return true;
      from = i + 1;
    }
  }
  return false;
}

/// Teste si un mot composé est formé uniquement de mots vides ou clitiques.
bool _estComposeDeMotsVides(String forme, Set<String> motsVides) {
  if (!forme.contains('-')) return false;
  final parties = forme.split('-');
  for (final partie in parties) {
    final n = normaliser(partie);
    if (!motsVides.contains(n) && !_clitiques.contains(n)) {
      return false;
    }
  }
  return true;
}

/// Un mot masquable d'un verset.
class MotMasquable {
  /// Crée un mot masquable.
  const MotMasquable({
    required this.forme,
    required this.normalise,
    required this.categorie,
    required this.debut,
    required this.fin,
    required this.occurrence,
    required this.score,
  });

  /// Forme affichée, exactement comme dans le texte (`Tais-toi`).
  final String forme;

  /// Forme normalisée par `normaliser()` (`tais toi`).
  final String normalise;

  /// Voir [CategorieMot].
  final String categorie;

  /// Index du premier caractère dans le texte du verset.
  final int debut;

  /// Index du dernier caractère (inclus) dans le texte du verset.
  final int fin;

  /// Rang de cette forme dans le verset : distingue deux mots identiques.
  final int occurrence;

  /// Score : plus il est haut, plus le mot est intéressant à masquer.
  final double score;

  /// Forme JSON, telle que `corpus_tools build` la stockera (LUM-016).
  Map<String, Object> toJson() => {
    'forme': forme,
    'normalise': normalise,
    'categorie': categorie,
    'debut': debut,
    'fin': fin,
    'occurrence': occurrence,
    'score': score,
  };
}

/// Calcule les mots masquables des versets d'**un** livre : la rareté est
/// mesurée dans ce livre.
class CalculMasquables {
  /// Prépare le calcul pour les [versetsDuLivre] (identifiant et texte).
  CalculMasquables({
    required this.motsVides,
    required this.negations,
    required this.nomsPropres,
    required this.titresDivins,
    required this.nomsCommuns,
    required this.nomsAmbigus,
    required this.nombres,
    required Iterable<(String, String)> versetsDuLivre,
  }) {
    for (final (_, texte) in versetsDuLivre) {
      _nombreVersets++;
      final vus = {
        for (final m in _mot.allMatches(texte)) normaliser(m.group(0)!),
      };
      for (final n in vus) {
        _frequenceDocuments[n] = (_frequenceDocuments[n] ?? 0) + 1;
      }
    }
  }

  /// Mots vides normalisés (LUM-020).
  final Set<String> motsVides;

  /// Négations normalisées (LUM-020) : jamais masquées seules.
  final Set<String> negations;

  /// Formes exactes des noms propres (LUM-022).
  final Set<String> nomsPropres;

  /// Formes exactes des titres divins (LUM-022).
  final Set<String> titresDivins;

  /// Noms communs admis, en minuscules et avec leurs accents (D26).
  final Set<String> nomsCommuns;

  /// Ceux de [nomsCommuns] qui sont aussi un verbe ou un adjectif : admis
  /// juste après un déterminant seulement.
  final Set<String> nomsAmbigus;

  /// Nombres admis, en minuscules et avec leurs accents (D26).
  final Set<String> nombres;

  int _nombreVersets = 0;
  final Map<String, int> _frequenceDocuments = {};

  /// Rareté du mot normalisé [n] dans le livre, de 0 (dans tous les
  /// versets) à 2 (dans un seul verset).
  double rarete(String n) {
    final df = _frequenceDocuments[n] ?? 1;
    if (_nombreVersets < 2) return 0;
    return 2 * math.log(_nombreVersets / df) / math.log(_nombreVersets);
  }

  /// Mots masquables du [texte], du meilleur score au moins bon (à score
  /// égal, dans l'ordre du texte).
  ///
  /// La forme exacte d'un nom propre (majuscule, accents) est testée **avant**
  /// le filtre des mots vides : ainsi « Aï » et « On » (ville) restent
  /// masquables alors que « ai » et « on » restent des mots vides. En tête
  /// de phrase, un homographe de mot vide (« On » pronom) est laissé de côté.
  /// En poésie, chaque vers commence par une majuscule, même après une
  /// virgule : un nom écrit exactement comme un mot vide (« On ») n'est donc
  /// retenu qu'après une élision (« prêtre d’On »).
  List<MotMasquable> pour(String texte) {
    final occurrences = <String, int>{};
    final mots = <MotMasquable>[];
    for (final m in _mot.allMatches(texte)) {
      final forme = m.group(0)!;
      final n = normaliser(forme);
      final estNomPropre = nomsPropres.contains(forme);
      if (estNomPropre) {
        if (motsVides.contains(n) &&
            (_debutDePhrase(texte, m.start) ||
                (forme.toLowerCase() == n && !_apresElision(texte, m.start)))) {
          continue;
        }
      } else if (motsVides.contains(n) ||
          negations.contains(n) ||
          _estFragmentMotEntierVide(texte, m.start, m.end) ||
          _estComposeDeMotsVides(forme, motsVides)) {
        continue;
      }
      final categorie = estNomPropre
          ? CategorieMot.nomPropre
          : _categorie(texte, forme, m.start);
      if (categorie == null || _titresDevines.contains(n)) continue;
      final bonus = switch (categorie) {
        CategorieMot.nomPropre => 3,
        CategorieMot.titreDivin => 2,
        _ => 0,
      };
      final longueur = _lettre.allMatches(forme).length >= 5 ? 1 : 0;
      final score = ((bonus + rarete(n) + longueur) * 100).round() / 100;
      mots.add(
        MotMasquable(
          forme: forme,
          normalise: n,
          categorie: categorie,
          debut: m.start,
          fin: m.end - 1,
          occurrence: occurrences[forme] = (occurrences[forme] ?? 0) + 1,
          score: score,
        ),
      );
    }
    return mots..sort((a, b) {
      final parScore = b.score.compareTo(a.score);
      return parScore != 0 ? parScore : a.debut.compareTo(b.debut);
    });
  }

  /// Catégorie de [forme], qui n'est pas un nom propre ; `null` si le mot se
  /// devine sans connaître le texte (verbe, adjectif, mot courant).
  String? _categorie(String texte, String forme, int position) {
    if (titresDivins.contains(forme) && !_debutDePhrase(texte, position)) {
      return CategorieMot.titreDivin;
    }
    final minuscules = forme.toLowerCase();
    // En tête de phrase ou de vers, la majuscule trahirait la réponse : les
    // autres choix n'en ont pas.
    if (forme != minuscules &&
        (_debutDePhrase(texte, position) ||
            _motAGauche(texte, position) == null)) {
      return null;
    }
    if (nombres.contains(minuscules)) return CategorieMot.nombre;
    if (!nomsCommuns.contains(minuscules)) return null;
    final estNom = nomsAmbigus.contains(minuscules)
        ? _apresDeterminant(texte, position)
        : !_pronoms.contains(_motAGauche(texte, position)?.$1);
    return estNom ? CategorieMot.autre : null;
  }
}

/// Remplace le [mot] par [trou] dans le [texte].
String masquer(String texte, MotMasquable mot, {String trou = '____'}) =>
    texte.replaceRange(mot.debut, mot.fin + 1, trou);

/// Remet [reponse] à la place du [trou] laissé par [masquer].
String remplir(
  String texteMasque,
  MotMasquable mot,
  String reponse, {
  String trou = '____',
}) => texteMasque.replaceRange(mot.debut, mot.debut + trou.length, reponse);

/// Les mots masquables d'un verset en JSON, avec tous leurs champs (pour les
/// outils et les rapports). Le corpus stocke un format plus court :
/// `masquablesCorpusJson()` (LUM-016).
String masquablesEnJson(List<MotMasquable> mots) =>
    jsonEncode([for (final m in mots) m.toJson()]);
