import 'dart:io';

/// Note un compte supprimé hors de la base (LUM-167) : une sauvegarde plus
/// ancienne le contient encore, et `resupprimer.sh` l'enlève après une
/// restauration. Rien que l'identifiant interne et la date, un fichier par
/// jour ; `sauvegarder.sh` les efface après 30 jours.
Future<void> noterSuppression(
  String dossier,
  String userId, {
  required DateTime quand,
}) async {
  final date = quand.toUtc().toIso8601String();
  await File('$dossier/lumiere-suppressions-${date.substring(0, 10)}.txt')
      .writeAsString('$userId $date\n', mode: FileMode.append, flush: true);
}
