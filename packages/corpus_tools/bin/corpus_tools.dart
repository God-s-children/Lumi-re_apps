import 'dart:io';

import 'package:corpus_tools/corpus_tools.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;

void main(List<String> arguments) {
  final commande = arguments.isEmpty ? '' : arguments.first;
  switch (commande) {
    case 'check':
      _check();
    default:
      stdout.write(usage);
      if (commande.isNotEmpty && commande != 'help') exitCode = 64;
  }
}

void _check() {
  final racine = trouverRacine(Directory.current);
  final ResultatVerification resultat;
  try {
    resultat = verifierDepot(racine);
  } on UsfmException catch (e) {
    stderr.writeln(e);
    exitCode = 1;
    return;
  }
  final rapport = File(p.join(racine.path, 'build', 'rapport_integrite.md'))
    ..createSync(recursive: true)
    ..writeAsStringSync(resultat.rapport());
  stdout
    ..writeln('${resultat.nombreVersets} versets lus.')
    ..writeln(
      '${resultat.anomalies.length} anomalies, '
      '${resultat.nonJustifiees.length} non justifiées.',
    )
    ..writeln('Rapport : ${p.relative(rapport.path, from: racine.path)}');
  for (final a in resultat.nonJustifiees) {
    stderr.writeln('  $a');
  }
  if (!resultat.ok) exitCode = 1;
}
