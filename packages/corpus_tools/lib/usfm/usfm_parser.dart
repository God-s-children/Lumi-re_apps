/// Parseur USFM maison (LUM-011, section 3.1 du document des tickets).
///
/// Règles :
/// - `\id`, `\c` et `\v` donnent le livre, le chapitre et le verset ;
/// - les marqueurs de paragraphe (`\p`, `\m`, `\q1`…) rattachent leur texte
///   au verset en cours ;
/// - les notes (`\f … \f*`) et les références croisées (`\x … \x*`) sont
///   ignorées ;
/// - les balises de mots (`\w mot|attributs\w*`) et les marqueurs de
///   caractère (`\wj`, `\qs`…) sont retirés, leur texte est gardé ;
/// - les en-têtes, l'introduction (tout ce qui précède le premier `\c`) et
///   les titres de section ne sont pas du texte biblique : ils sont ignorés ;
/// - tout autre marqueur fait échouer la lecture, avec le fichier et la
///   ligne : on ne perd jamais de texte sans le savoir.
library;

import 'dart:io';

import 'raw_verse.dart';

/// Erreur de lecture d'un fichier USFM.
class UsfmException implements Exception {
  /// Crée une erreur pour [fichier], à la [ligne] donnée (à partir de 1).
  UsfmException(this.fichier, this.ligne, this.message);

  /// Nom ou chemin du fichier lu.
  final String fichier;

  /// Numéro de la ligne fautive, à partir de 1.
  final int ligne;

  /// Description de l'erreur.
  final String message;

  @override
  String toString() => 'UsfmException : $fichier, ligne $ligne : $message';
}

/// Lit un fichier USFM et renvoie ses versets, dans l'ordre du fichier.
List<RawVerse> lireFichierUsfm(File fichier) =>
    parseUsfm(fichier.readAsStringSync(), fichier: fichier.path);

/// Lit un texte USFM et renvoie ses versets, dans l'ordre du texte.
///
/// [fichier] sert seulement aux messages d'erreur.
List<RawVerse> parseUsfm(String contenu, {String fichier = '<texte>'}) =>
    _Lecteur(fichier).lire(contenu);

/// En-têtes, introduction, titres de section et tableaux d'introduction :
/// la ligne entière est ignorée.
const Set<String> _entetes = {
  'h',
  'toc1',
  'toc2',
  'toc3',
  'mt1',
  'mt2',
  'mt3',
  'imt1',
  'imt2',
  'imt3',
  'is1',
  'is2',
  'ip',
  'ipi',
  'io1',
  'io2',
  'io3',
  'ie',
  'ib',
  'rem',
  'ide',
  's1',
  's2',
  's3',
  'ms1',
  'ms2',
  'mr',
  'r',
  'tr',
  'tc1',
  'tc2',
  'tc3',
  'th1',
  'th2',
  'th3',
};

/// Marqueurs de paragraphe : leur texte continue le verset en cours.
const Set<String> _paragraphes = {
  'p',
  'm',
  'q1',
  'q2',
  'q3',
  'pi',
  'pi1',
  'pi2',
  'b',
  'nb',
};

/// Marqueurs de caractère : la balise est retirée, le texte est gardé.
const Set<String> _caracteres = {
  'wj',
  'it',
  'qs',
  'ord',
  'add',
  'nd',
  'bk',
  'pn',
  'sc',
  'em',
  'bd',
  'k',
  'tl',
};

/// Notes de bas de page et références croisées : tout leur contenu est
/// ignoré, jusqu'à la balise fermante.
const Set<String> _notes = {'f', 'x'};

/// Marqueurs admis à l'intérieur d'une note.
const Set<String> _dansNote = {
  'fr',
  'ft',
  'fk',
  'fq',
  'fqa',
  'fv',
  'fl',
  'fp',
  'xo',
  'xt',
  'xk',
  'xq',
  'xta',
};

/// `\w mot|attributs\w*` ou `\+w …\+w*` : on garde « mot ».
final RegExp _motBalise = RegExp(r'\\\+?w ([^|\\]*)(?:\|[^\\]*)?\\\+?w\*');

/// Un marqueur : `\nom ` (l'espace qui suit fait partie du marqueur),
/// `\nom` en fin de ligne, ou `\nom*` (fermant). Le `+` marque l'imbrication.
final RegExp _marqueur = RegExp(r'\\(\+?)([a-z]+[0-9]*)(?:(\*)|(?: |$))');

/// Marqueur en début de ligne.
final RegExp _debutLigne = RegExp(r'^\\([a-z]+[0-9]*)(?: |$)');

/// Numéro de verset qui suit `\v`.
final RegExp _numeroVerset = RegExp(r'^(\d+)(?: |$)');

final RegExp _espaces = RegExp(r'\s+');

class _Lecteur {
  _Lecteur(this.fichier);

  final String fichier;
  final List<RawVerse> _versets = [];
  final StringBuffer _texte = StringBuffer();
  String? _livre;
  int? _chapitre;
  int? _verset;
  String? _noteOuverte;
  int _ligne = 0;

  Never _erreur(String message) =>
      throw UsfmException(fichier, _ligne, message);

  List<RawVerse> lire(String contenu) {
    final lignes = contenu.split('\n');
    for (var i = 0; i < lignes.length; i++) {
      _ligne = i + 1;
      _lireLigne(lignes[i]);
    }
    if (_noteOuverte != null) _erreur('note \\$_noteOuverte non fermée');
    if (_livre == null) _erreur('balise \\id absente');
    _terminerVerset();
    return _versets;
  }

  void _lireLigne(String brute) {
    var ligne = brute.replaceAll('\uFEFF', '');
    if (ligne.endsWith('\r')) ligne = ligne.substring(0, ligne.length - 1);
    ligne = ligne.replaceAllMapped(_motBalise, (m) => m.group(1)!);

    final debut = _noteOuverte == null ? _debutLigne.firstMatch(ligne) : null;
    if (debut != null) {
      final marqueur = debut.group(1)!;
      final suite = ligne.substring(debut.end);
      if (marqueur == 'id') {
        final code = suite.trim().split(_espaces).first;
        if (code.isEmpty) _erreur('code de livre absent après \\id');
        _livre = code;
        return;
      }
      if (marqueur == 'c') {
        if (_livre == null) _erreur('\\c avant \\id');
        _terminerVerset();
        final numero = int.tryParse(suite.trim().split(_espaces).first);
        if (numero == null) _erreur('numéro de chapitre illisible');
        _chapitre = numero;
        return;
      }
      if (_entetes.contains(marqueur)) return;
      if (_chapitre == null) {
        _erreur('marqueur \\$marqueur avant le premier \\c');
      }
      if (_paragraphes.contains(marqueur)) {
        _ajouter(' ');
        ligne = suite;
      } else if (_caracteres.contains(marqueur) || _notes.contains(marqueur)) {
        // Ligne qui commence par un marqueur de caractère ou une note : elle
        // continue le verset en cours, comme une ligne de texte.
        _ajouter(' ');
      } else if (marqueur != 'v') {
        _erreur('marqueur inconnu \\$marqueur');
      }
    } else if (_chapitre == null) {
      if (ligne.trim().isNotEmpty) _erreur('texte avant le premier \\c');
      return;
    }
    _lireContenu(ligne);
  }

  void _lireContenu(String ligne) {
    var position = 0;
    while (true) {
      final suivants = _marqueur.allMatches(ligne, position).iterator;
      if (!suivants.moveNext()) {
        _ajouter(ligne.substring(position));
        return;
      }
      final m = suivants.current;
      _ajouter(ligne.substring(position, m.start));
      position = m.end;
      final marqueur = m.group(2)!;
      final fermant = m.group(3) != null;

      if (_noteOuverte != null) {
        if (marqueur == _noteOuverte && fermant) {
          _noteOuverte = null;
        } else if (!_dansNote.contains(marqueur)) {
          _erreur('marqueur \\$marqueur inattendu dans une note');
        }
        continue;
      }
      if (_notes.contains(marqueur) && !fermant) {
        _noteOuverte = marqueur;
        continue;
      }
      if (marqueur == 'v' && !fermant) {
        _terminerVerset();
        final numero = _numeroVerset.firstMatch(ligne.substring(position));
        if (numero == null) _erreur('numéro de verset illisible');
        _verset = int.parse(numero.group(1)!);
        position += numero.end;
        continue;
      }
      if (_caracteres.contains(marqueur)) continue;
      final nom = '${m.group(1)}$marqueur${fermant ? '*' : ''}';
      _erreur('marqueur inconnu \\$nom');
    }
  }

  void _ajouter(String segment) {
    if (_noteOuverte != null || segment.isEmpty) return;
    if (_verset == null) {
      if (segment.trim().isNotEmpty) {
        _erreur('texte hors d\'un verset : « ${segment.trim()} »');
      }
      return;
    }
    _texte.write(segment);
  }

  void _terminerVerset() {
    final verset = _verset;
    if (verset != null) {
      final texte = _texte.toString().replaceAll(_espaces, ' ').trim();
      if (texte.isEmpty) _erreur('verset $_livre $_chapitre:$verset vide');
      _versets.add(RawVerse(_livre!, _chapitre!, verset, texte));
    }
    _verset = null;
    _texte.clear();
  }
}
