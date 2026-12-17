/// Palier B des livres qui n'ont pas encore d'annotation relue.
///
/// Marc reste celui de `data/annotations/` (déjà `palier_b = 1`). Pour chaque
/// autre livre, le build reprend trois choses déjà dans les sources, sans
/// les faire passer pour une relecture :
///
/// - les titres de section (`\s1`) deviennent des péricopes, donc le patron
///   « De quel épisode » ;
/// - ces péricopes, dans l'ordre, deviennent la suite d'événements du patron
///   « Remettez dans l'ordre » ;
/// - les paroles balisées `\wj` sont attribuées à Jésus, donc « Qui a dit ».
///
/// « Qui est désigné » ne s'écrit pas ici : le lexique des noms propres est
/// déjà dans la base, et le dépôt le retrouve à la lecture. Ainsi le fichier
/// reste sous 25 Mo.
library;

import 'dart:io';

import 'package:corpus_tools/annotation/structure_usfm.dart';
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:domain/domain.dart';
import 'package:sqlite3/sqlite3.dart';

const String _entiteJesus = 'PERS:jesus';

/// Complète le palier B des livres encore à `palier_b = 0`.
void completerPalierBDepuisLeTexte(
  Database db, {
  required Directory dossierUsfm,
}) {
  if (!dossierUsfm.existsSync()) return;
  final fichiers = _fichiers(dossierUsfm);
  final livres = [
    for (final r in db.select(
      'SELECT id FROM books WHERE palier_b = 0 ORDER BY id',
    ))
      r['id'] as String,
  ];

  for (final livre in livres) {
    final fichier = fichiers[livre];
    if (fichier == null) continue;
    final structure = lireStructureUsfm(fichier.readAsStringSync());
    final versets = [
      for (final r in db.select(
        'SELECT id, chapter, text, ord FROM verses WHERE book_id = ? '
        'ORDER BY ord',
        [livre],
      ))
        (
          id: r['id'] as String,
          chapitre: r['chapter'] as int,
          texte: r['text'] as String,
          ord: r['ord'] as int,
        ),
    ];
    if (versets.isEmpty) continue;

    final episodes = _episodes(versets, structure);
    _locuteurJesus(db, versets, structure);
    for (var i = 0; i < episodes.length; i++) {
      final episode = episodes[i];
      final numero = (i + 1).toString().padLeft(3, '0');
      final id = 'PER:${livre.toLowerCase()}-auto-$numero';
      db.execute('INSERT INTO pericopes VALUES (?, ?, ?, ?, ?)', [
        id,
        livre,
        episode.titre,
        episode.premierOrd,
        episode.dernierOrd,
      ]);
      final evenement = 'EVT:${livre.toLowerCase()}-auto-$numero';
      db.execute('INSERT INTO events VALUES (?, ?, ?, ?, ?, ?)', [
        evenement,
        livre,
        'recit-$livre',
        i + 1,
        episode.titre,
        episode.versetCle,
      ]);
      db.execute('INSERT INTO event_verses VALUES (?, ?)', [
        evenement,
        episode.versetCle,
      ]);
    }
  }

  // Même sans épisode ni parole de Jésus : « Qui est désigné » s'appuie sur
  // le lexique, lu à la volée. Le drapeau ouvre les patrons du palier B.
  db.execute('UPDATE books SET palier_b = 1 WHERE palier_b = 0');
}

class _Episode {
  const _Episode({
    required this.titre,
    required this.premierOrd,
    required this.dernierOrd,
    required this.versetCle,
  });

  final String titre;
  final int premierOrd;
  final int dernierOrd;
  final String versetCle;
}

List<_Episode> _episodes(
  List<({String id, int chapitre, String texte, int ord})> versets,
  Map<String, InfosVerset> structure,
) {
  final coupures = <int>[0];
  for (var i = 1; i < versets.length; i++) {
    final titre = structure[versets[i].id]?.titreSection?.trim();
    if (titre != null && titre.isNotEmpty) coupures.add(i);
  }

  final titresPris = <String>{};
  final episodes = <_Episode>[];
  for (var k = 0; k < coupures.length; k++) {
    final debut = coupures[k];
    final fin = k + 1 < coupures.length
        ? coupures[k + 1] - 1
        : versets.length - 1;
    final propose =
        structure[versets[debut].id]?.titreSection?.trim() ?? 'Début';
    if (propose.isEmpty) continue;
    final titre = _titreUnique(propose, versets[debut].chapitre, titresPris);
    episodes.add(
      _Episode(
        titre: titre,
        premierOrd: versets[debut].ord,
        dernierOrd: versets[fin].ord,
        versetCle: versets[debut].id,
      ),
    );
  }
  return episodes.length < 2 ? const [] : episodes;
}

String _titreUnique(String titre, int chapitre, Set<String> pris) {
  if (pris.add(normaliser(titre))) return titre;
  final avecChapitre = '$titre, chapitre $chapitre';
  if (pris.add(normaliser(avecChapitre))) return avecChapitre;
  var n = 2;
  while (!pris.add(normaliser('$avecChapitre ($n)'))) {
    n++;
  }
  return '$avecChapitre ($n)';
}

bool _locuteurJesus(
  Database db,
  List<({String id, int chapitre, String texte, int ord})> versets,
  Map<String, InfosVerset> structure,
) {
  final lignes = <(String, int, int)>[];
  for (final verset in versets) {
    final texte = verset.texte;
    for (final (debut, finExclusive)
        in structure[verset.id]?.parolesJesus ?? const <(int, int)>[]) {
      if (debut < 0 || finExclusive <= debut || finExclusive > texte.length) {
        continue;
      }
      if (texte.substring(debut, finExclusive).trim().isEmpty) continue;
      lignes.add((verset.id, debut, finExclusive - 1));
    }
  }
  if (lignes.isEmpty) return false;
  db.execute('INSERT OR IGNORE INTO entities VALUES (?, ?, ?, ?)', [
    _entiteJesus,
    'PERS',
    'Jésus',
    null,
  ]);
  for (final (verset, debut, fin) in lignes) {
    db.execute('INSERT INTO speakers VALUES (?, ?, ?, ?)', [
      verset,
      debut,
      fin,
      _entiteJesus,
    ]);
  }
  return true;
}

Map<String, File> _fichiers(Directory dossier) {
  final fichiers = dossier.listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final id = RegExp(r'^\\id ([0-9A-Z]{3})', multiLine: true);
  final out = <String, File>{};
  for (final fichier in fichiers) {
    if (!fichier.path.endsWith('.usfm')) continue;
    final code = id.firstMatch(fichier.readAsStringSync())?.group(1);
    if (code == null) continue;
    out[livreDepuisUsfm(code).osis] = fichier;
  }
  return out;
}
