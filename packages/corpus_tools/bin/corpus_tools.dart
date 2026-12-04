import 'dart:io';

import 'package:corpus_tools/annotation/annotations.dart';
import 'package:corpus_tools/annotation/noms_propres.dart';
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/corpus_tools.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;

void main(List<String> arguments) {
  final commande = arguments.isEmpty ? '' : arguments.first;
  switch (commande) {
    case 'check':
      _check();
    case 'noms-propres':
      _nomsPropres();
    case 'annotations' when arguments.length > 1 && arguments[1] == 'check':
      _annotationsCheck(arguments.length > 2 ? arguments[2] : null);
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

void _nomsPropres() {
  final racine = trouverRacine(Directory.current);
  final fichiers =
      Directory(p.join(racine.path, 'data', 'source', 'fraLSG', 'usfm'))
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.usfm'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final versets = [
    for (final f in fichiers)
      for (final v in lireFichierUsfm(f)) (idDepuisRawVerse(v), v.texte),
  ];
  final motsVides = lireLexique(
    File(p.join(racine.path, 'data', 'lexiques', 'mots_vides.txt')),
  );
  final candidats = extraireCandidats(versets, motsVides: motsVides);
  final sortie =
      File(p.join(racine.path, 'build', 'noms_propres_candidats.csv'))
        ..createSync(recursive: true)
        ..writeAsStringSync(candidatsEnCsv(candidats));
  final orthographe = candidats
      .where((c) => c.variantesOrthographe.isNotEmpty)
      .length;
  final proches = candidats.where((c) => c.variantes.isNotEmpty).length;
  stdout
    ..writeln('${versets.length} versets lus, ${fichiers.length} livres.')
    ..writeln(
      '${candidats.length} candidats : $orthographe avec une variante '
      "d'orthographe, $proches avec une variante proche.",
    )
    ..writeln('Liste : ${p.relative(sortie.path, from: racine.path)}');
}

/// `annotations check [dossier]` : contrôle `data/annotations/` (ou le
/// dossier donné, relatif à la racine du dépôt).
void _annotationsCheck(String? dossierDonne) {
  final racine = trouverRacine(Directory.current);
  final dossier = Directory(
    p.join(racine.path, dossierDonne ?? p.join('data', 'annotations')),
  );
  final fichiers = Directory(
    p.join(racine.path, 'data', 'source', 'fraLSG', 'usfm'),
  ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm'));
  final versetsParLivre = <String, List<(String, String)>>{};
  for (final f in fichiers) {
    for (final v in lireFichierUsfm(f)) {
      versetsParLivre
          .putIfAbsent(livreDepuisUsfm(v.livreUsfm).osis, () => [])
          .add((idDepuisRawVerse(v), v.texte));
    }
  }
  final livres = livresAnnotes(dossier);
  final erreurs = verifierAnnotations(dossier, versetsParLivre);
  stdout.writeln(
    livres.isEmpty
        ? 'Aucun livre annoté dans ${p.relative(dossier.path, from: racine.path)}.'
        : 'Livres contrôlés : ${livres.join(', ')}.',
  );
  for (final e in erreurs) {
    stderr.writeln('  $e');
  }
  stdout.writeln('${erreurs.length} erreur(s).');
  if (erreurs.isNotEmpty) exitCode = 1;
}
