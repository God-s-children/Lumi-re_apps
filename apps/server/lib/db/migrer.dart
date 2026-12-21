import 'dart:io';

import 'package:postgres/postgres.dart';

/// Applique, dans l'ordre, les fichiers SQL absents de `schema_migrations`.
/// Chaque fichier est une transaction. Un second passage ne refait rien
/// (LUM-142).
Future<int> migrer(Connection connexion, Directory dossier) async {
  final fichiers =
      dossier
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.sql'))
          .toList()
        ..sort(
          (a, b) => a.uri.pathSegments.last.compareTo(b.uri.pathSegments.last),
        );

  var appliquees = 0;
  for (final fichier in fichiers) {
    final nom = fichier.uri.pathSegments.last;
    final version = int.parse(nom.split('_').first);
    final deja = await _dejaAppliquee(connexion, version);
    if (deja) continue;
    final sql = await fichier.readAsString();
    await connexion.runTx((session) async {
      for (final ordre in _ordres(sql)) {
        await session.execute(ordre);
      }
      await session.execute(
        Sql.named('INSERT INTO schema_migrations (version) VALUES (@version)'),
        parameters: {'version': version},
      );
    });
    appliquees++;
  }
  return appliquees;
}

Future<bool> _dejaAppliquee(Connection connexion, int version) async {
  final existe = await connexion.execute(
    "SELECT to_regclass('public.schema_migrations') AS nom",
  );
  if (existe.first.toColumnMap()['nom'] == null) return false;
  final lignes = await connexion.execute(
    Sql.named('SELECT 1 FROM schema_migrations WHERE version = @version'),
    parameters: {'version': version},
  );
  return lignes.isNotEmpty;
}

List<String> _ordres(String sql) {
  final sansCommentaires = sql
      .split('\n')
      .where((ligne) => !ligne.trimLeft().startsWith('--'))
      .join('\n');
  return [
    for (final morceau in sansCommentaires.split(';'))
      if (morceau.trim().isNotEmpty) morceau.trim(),
  ];
}
