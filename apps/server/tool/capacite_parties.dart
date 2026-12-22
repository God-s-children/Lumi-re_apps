/// Écrit `data/capacite_parties.json` : pour chaque livre, les niveaux
/// dont une série de découverte fournit les 10 questions d'une partie
/// (LUM-151). À relancer quand le corpus embarqué change.
///
/// Depuis la racine, après avoir décompressé le corpus :
/// `dart run apps/server/tool/capacite_parties.dart /tmp/corpus.sqlite`
library;

import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:sqlite3/sqlite3.dart';

Future<void> main(List<String> arguments) async {
  if (arguments.length != 1) {
    stderr.writeln(
      'Usage : dart run tool/capacite_parties.dart <corpus.sqlite>',
    );
    exitCode = 64;
    return;
  }
  final db = sqlite3.open(arguments.single, mode: OpenMode.readOnly);
  try {
    final corpus = SqlCorpusRepository(_Lecteur(db));
    final generateur = DiscoverySeriesGenerator(corpus);
    final capacite = <String, List<int>>{};
    for (final livre in await corpus.books()) {
      final niveaux = <int>[];
      for (var niveau = 1; niveau <= livre.levelCount; niveau++) {
        final serie = await serieDePartie(
          generateur: generateur,
          livre: livre.id,
          niveau: niveau,
          graine: 1,
        );
        if (serie != null) niveaux.add(niveau);
      }
      capacite[livre.id] = niveaux;
      stdout.writeln('${livre.id} ${niveaux.join(',')}');
    }
    final sortie = File('data/capacite_parties.json');
    await sortie.parent.create(recursive: true);
    await sortie.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert(capacite)}\n',
    );
  } finally {
    db.close();
  }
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
