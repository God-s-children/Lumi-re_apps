import 'dart:io';

import 'package:domain/domain.dart';
import 'package:sqlite3/sqlite3.dart';

/// Série et versets d'une partie, lus dans le corpus embarqué.
class CorpusPartie {
  CorpusPartie(this._db, this.corpus)
    : generateur = DiscoverySeriesGenerator(corpus);

  final Database _db;
  final SqlCorpusRepository corpus;
  final DiscoverySeriesGenerator generateur;

  /// Cherche le corpus décompressé, puis l'archive de l'application.
  static Future<CorpusPartie?> ouvrir() async {
    final chemin = await _cheminCorpus();
    if (chemin == null) return null;
    final db = sqlite3.open(chemin, mode: OpenMode.readOnly);
    return CorpusPartie(db, SqlCorpusRepository(_Lecteur(db)));
  }

  Future<List<Question>?> serie({
    required String livre,
    required int niveau,
    required int graine,
  }) => serieDePartie(
    generateur: generateur,
    livre: livre,
    niveau: niveau,
    graine: graine,
  );

  Future<ProperNameLexicon> lexique() async =>
      ProperNameLexicon(await corpus.properNames());

  Future<List<Map<String, String>>> versets(List<String> ids) async {
    final sortie = <Map<String, String>>[];
    for (final id in ids) {
      final verset = await corpus.verse(id);
      if (verset == null) continue;
      sortie.add({
        'id': verset.id,
        'texte': verset.text,
        'reference': '${verset.bookId} ${verset.chapter}:${verset.number}',
      });
    }
    return sortie;
  }

  void fermer() => _db.close();
}

Future<String?> _cheminCorpus() async {
  for (final chemin in [
    Platform.environment['CORPUS_PATH'] ?? '',
    '/data/corpus.sqlite',
    'data/corpus.sqlite',
    'build/corpus.sqlite',
    '../../build/corpus.sqlite',
  ]) {
    if (chemin.isNotEmpty && File(chemin).existsSync()) return chemin;
  }
  for (final archive in [
    '/data/corpus.sqlite.gz',
    'apps/mobile/assets/corpus/corpus.sqlite.gz',
    '../../apps/mobile/assets/corpus/corpus.sqlite.gz',
  ]) {
    final fichier = File(archive);
    if (!fichier.existsSync()) continue;
    final cible = File('${Directory.systemTemp.path}/lumiere-corpus.sqlite');
    if (!cible.existsSync() ||
        cible.lastModifiedSync().isBefore(fichier.lastModifiedSync())) {
      await cible.writeAsBytes(gzip.decode(await fichier.readAsBytes()));
    }
    return cible.path;
  }
  return null;
}

class _Lecteur implements SqlReader {
  _Lecteur(this.db);

  final Database db;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) async => [for (final row in db.select(sql, arguments)) Map.of(row)];
}
