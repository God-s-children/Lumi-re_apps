import 'dart:io';

import 'package:corpus_tools/annotation/allocation.dart';
import 'package:corpus_tools/annotation/annotations.dart';
import 'package:corpus_tools/annotation/difficulte.dart';
import 'package:corpus_tools/annotation/echantillon.dart';
import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/annotation/noms_propres.dart';
import 'package:corpus_tools/annotation/notoriete.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/annotation/preannotation.dart';
import 'package:corpus_tools/annotation/preannotation_locuteurs.dart';
import 'package:corpus_tools/annotation/preannotation_pericopes.dart';
import 'package:corpus_tools/annotation/structure_usfm.dart';
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/corpus/compression.dart';
import 'package:corpus_tools/corpus/construction.dart';
import 'package:corpus_tools/corpus/livres.dart';
import 'package:corpus_tools/corpus_tools.dart';
import 'package:corpus_tools/encouragements/bank_file.dart';
import 'package:corpus_tools/encouragements/grammars.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/relecture/questions.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:yaml/yaml.dart';

Future<void> main(List<String> arguments) async {
  final commande = arguments.isEmpty ? '' : arguments.first;
  switch (commande) {
    case 'check':
      _check();
    case 'noms-propres':
      _nomsPropres();
    case 'annotations' when arguments.length > 1 && arguments[1] == 'check':
      _annotationsCheck(arguments.sublist(2));
    case 'preannoter' when arguments.length > 1:
      _preannoter(arguments[1]);
    case 'preannoter-locuteurs' when arguments.length > 1:
      _preannoterLocuteurs(arguments[1]);
    case 'preannoter-pericopes' when arguments.length > 1:
      _preannoterPericopes(arguments[1]);
    case 'eligibilite':
      _eligibilite();
    case 'notoriete':
      _notoriete();
    case 'difficulte':
      _difficulte();
    case 'allocation':
      _allocation();
    case 'sample':
      _sample(arguments.sublist(1));
    case 'sample-report':
      _sampleReport();
    case 'questions-sample':
      await _questionsSample(arguments.sublist(1));
    case 'questions-report':
      _questionsReport();
    case 'build':
      _build(arguments.sublist(1));
    case 'encouragements' when arguments.length > 1 && arguments[1] == 'check':
      _encouragementsCheck(arguments.sublist(2));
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
  final versets = textesVersets(p.join(racine.path, 'data'));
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
    ..writeln('${versets.length} versets lus.')
    ..writeln(
      '${candidats.length} candidats : $orthographe avec une variante '
      "d'orthographe, $proches avec une variante proche.",
    )
    ..writeln('Liste : ${p.relative(sortie.path, from: racine.path)}');
}

/// `annotations check [dossier] [--livre <Livre>] [--termine]` : contrôle
/// `data/annotations/` (ou le dossier donné, relatif à la racine du dépôt).
void _annotationsCheck(List<String> options) {
  String? dossierDonne;
  String? livre;
  var termine = false;
  var invalide = false;
  for (var i = 0; i < options.length; i++) {
    final option = options[i];
    if (option == '--livre' && i + 1 < options.length) {
      livre = options[++i];
    } else if (option == '--termine') {
      termine = true;
    } else if (!option.startsWith('--') && dossierDonne == null) {
      dossierDonne = option;
    } else {
      invalide = true;
    }
  }
  if (invalide) {
    stderr.writeln(
      'Usage : annotations check [dossier] [--livre <code OSIS>] [--termine]',
    );
    exitCode = 64;
    return;
  }
  final racine = trouverRacine(Directory.current);
  final dossier = Directory(
    p.join(racine.path, dossierDonne ?? p.join('data', 'annotations')),
  );
  if (!dossier.existsSync()) {
    stderr.writeln('Dossier introuvable : ${dossier.path}');
    exitCode = 1;
    return;
  }
  final versetsParLivre = <String, List<(String, String)>>{};
  for (final (id, texte) in textesVersets(p.join(racine.path, 'data'))) {
    versetsParLivre.putIfAbsent(id.split('.').first, () => []).add((id, texte));
  }
  final livres = [
    for (final l in livresAnnotes(dossier))
      if (livre == null || l == livre) l,
  ];
  final erreurs = verifierAnnotations(
    dossier,
    versetsParLivre,
    livre: livre,
    termine: termine,
  );
  stdout.writeln(
    livres.isEmpty
        ? 'Aucun livre annoté dans '
              '${p.relative(dossier.path, from: racine.path)}.'
        : 'Livres contrôlés : ${livres.join(', ')}.',
  );
  for (final e in erreurs) {
    stderr.writeln('  $e');
  }
  stdout.writeln('${erreurs.length} erreur(s).');
  if (erreurs.isNotEmpty) exitCode = 1;
}

/// `preannoter <Livre>` : propose une entité pour chaque mention de nom
/// propre du livre (LUM-031).
void _preannoter(String livre) {
  final chrono = Stopwatch()..start();
  final racine = trouverRacine(Directory.current);
  final dossierLivre = Directory(
    p.join(racine.path, 'data', 'annotations', livre),
  );
  final fichierEntites = File(p.join(dossierLivre.path, 'entites.yaml'));
  if (!fichierEntites.existsSync()) {
    stderr.writeln(
      'Pas de ${p.relative(fichierEntites.path, from: racine.path)}.',
    );
    exitCode = 1;
    return;
  }
  final versets = textesVersets(p.join(racine.path, 'data'), livre: livre);
  final lexiques = LexiquesPalierA.lire(p.join(racine.path, 'data'));
  final formesLexique = {
    ...lexiques.formesNomsPropres,
    ...lexiques.titresDivins,
  };
  final resultat = preannoter(
    versets: versets,
    entites: lireFormesEntites(fichierEntites),
    formesLexique: formesLexique,
    regles: lireRegles(
      File(p.join(racine.path, 'data', 'regles', 'regles_preannotation.yaml')),
      livre: livre,
    ),
    motsVides: lexiques.motsVides,
  );
  final fichierMentions = File(p.join(dossierLivre.path, 'mentions.yaml'));
  final existantes = <YamlMap>[
    if (fichierMentions.existsSync())
      for (final e
          in (loadYaml(fichierMentions.readAsStringSync()) as YamlList?) ??
              YamlList())
        if (e is YamlMap) e,
  ];
  fichierMentions.writeAsStringSync(
    mentionsEnYaml(resultat.propositions, existantes: existantes),
  );
  final csv = File(p.join(racine.path, 'build', 'a_verifier_$livre.csv'))
    ..createSync(recursive: true)
    ..writeAsStringSync(
      aVerifierEnCsv(resultat.propositions, {
        for (final (id, texte) in versets) id: texte,
      }),
    );
  final doutes = resultat.aVerifier.length;
  stdout
    ..writeln(
      '${versets.length} versets, '
      '${resultat.propositions.length} mentions proposées.',
    )
    ..writeln(
      '${resultat.propositions.length - doutes} avec une confiance '
      '≥ $seuilConfiance (relecture rapide), $doutes à vérifier : '
      '${p.relative(csv.path, from: racine.path)}.',
    )
    ..writeln('Durée : ${chrono.elapsedMilliseconds} ms.');
  if (resultat.sansEntite.isNotEmpty) {
    stderr.writeln('Formes du lexique sans entité dans entites.yaml :');
    for (final (verset, forme) in resultat.sansEntite) {
      stderr.writeln('  $verset : $forme');
    }
    exitCode = 1;
  }
}

/// Le fichier USFM du livre [livre] (code OSIS), ou `null`.
File? _fichierUsfm(Directory racine, String livre) {
  final dossier = Directory(
    p.join(racine.path, 'data', 'source', 'fraLSG', 'usfm'),
  );
  for (final f in dossier.listSync().whereType<File>()) {
    if (!f.path.endsWith('.usfm')) continue;
    final code = RegExp(
      r'^\\id ([0-9A-Z]{3})',
      multiLine: true,
    ).firstMatch(f.readAsStringSync())?.group(1);
    if (code != null && livreDepuisUsfm(code).osis == livre) return f;
  }
  return null;
}

/// Entrées d'un fichier d'annotation existant (liste YAML), ou liste vide.
List<YamlMap> _entreesExistantes(File fichier) => [
  if (fichier.existsSync())
    for (final e
        in (loadYaml(fichier.readAsStringSync()) as YamlList?) ?? YamlList())
      if (e is YamlMap) e,
];

/// Versets et structure du livre, ou `null` (message déjà écrit).
(List<(String, String)>, Map<String, InfosVerset>)? _lireLivre(
  Directory racine,
  String livre,
) {
  final fichier = _fichierUsfm(racine, livre);
  if (fichier == null) {
    stderr.writeln('Livre inconnu ou absent de data/source : $livre.');
    exitCode = 1;
    return null;
  }
  final usfm = fichier.readAsStringSync();
  final versets = [
    for (final v in parseUsfm(usfm, fichier: fichier.path))
      (idDepuisRawVerse(v), v.texte),
  ];
  return (versets, lireStructureUsfm(usfm));
}

/// `preannoter-locuteurs <Livre>` : propose le locuteur de chaque parole
/// (LUM-032).
void _preannoterLocuteurs(String livre) {
  final chrono = Stopwatch()..start();
  final racine = trouverRacine(Directory.current);
  final dossierLivre = Directory(
    p.join(racine.path, 'data', 'annotations', livre),
  );
  final fichierMentions = File(p.join(dossierLivre.path, 'mentions.yaml'));
  if (!fichierMentions.existsSync()) {
    stderr.writeln(
      'Pas de ${p.relative(fichierMentions.path, from: racine.path)} : '
      'lancer d\'abord « preannoter $livre » (LUM-031).',
    );
    exitCode = 1;
    return;
  }
  final lu = _lireLivre(racine, livre);
  if (lu == null) return;
  final (versets, structure) = lu;
  final resultat = preannoterLocuteurs(
    versets: versets,
    structure: structure,
    mentions: lireMentions(fichierMentions.readAsStringSync()),
  );
  final textes = {for (final (id, t) in versets) id: t};
  final fichier = File(p.join(dossierLivre.path, 'locuteurs.yaml'));
  fichier.writeAsStringSync(
    locuteursEnYaml(
      resultat.propositions,
      textes: textes,
      existantes: _entreesExistantes(fichier),
    ),
  );
  final csv =
      File(p.join(racine.path, 'build', 'a_verifier_locuteurs_$livre.csv'))
        ..createSync(recursive: true)
        ..writeAsStringSync(locuteursAVerifierEnCsv(resultat, textes));
  final doutes = resultat.propositions.where((x) => x.aVerifier).length;
  stdout
    ..writeln(
      '${versets.length} versets, '
      '${resultat.propositions.length} paroles avec un locuteur proposé.',
    )
    ..writeln(
      '${resultat.propositions.length - doutes} avec une confiance '
      '≥ $seuilConfiance, $doutes à vérifier, '
      '${resultat.sansLocuteur.length} sans locuteur : '
      '${p.relative(csv.path, from: racine.path)}.',
    )
    ..writeln('Durée : ${chrono.elapsedMilliseconds} ms.');
}

/// `preannoter-pericopes <Livre>` : propose un découpage en péricopes
/// (LUM-032).
void _preannoterPericopes(String livre) {
  final racine = trouverRacine(Directory.current);
  final lu = _lireLivre(racine, livre);
  if (lu == null) return;
  final (versets, structure) = lu;
  final propositions = preannoterPericopes(
    versets: versets,
    structure: structure,
  );
  final fichier = File(
    p.join(racine.path, 'data', 'annotations', livre, 'pericopes.yaml'),
  )..parent.createSync(recursive: true);
  fichier.writeAsStringSync(
    pericopesEnYaml(
      propositions,
      livre: livre,
      rangs: {for (var i = 0; i < versets.length; i++) versets[i].$1: i},
      existantes: _entreesExistantes(fichier),
    ),
  );
  final titrees = propositions.where((x) => x.titre != titreATrouver).length;
  stdout.writeln(
    '${propositions.length} péricopes proposées '
    '($titrees avec un titre de section) : '
    '${p.relative(fichier.path, from: racine.path)}.',
  );
}

/// `eligibilite` : statut de chaque verset et statistiques livre par livre
/// dans `build/rapport_eligibilite.md` (LUM-023).
void _eligibilite() {
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  final statuts = statutsEligibilite(
    data,
    textesVersets(data),
    LexiquesPalierA.lire(data),
  );
  final rapport = File(p.join(racine.path, 'build', 'rapport_eligibilite.md'))
    ..createSync(recursive: true)
    ..writeAsStringSync(
      rapportEligibilite(statuts, [for (final l in codesLivres) l.osis]),
    );
  final eligibles = statuts.values.where((s) => s.eligible).length;
  stdout
    ..writeln('${statuts.length} versets, $eligibles éligibles.')
    ..writeln('Rapport : ${p.relative(rapport.path, from: racine.path)}');
}

/// Calcule le palier A et signale sur la sortie d'erreur, et par le code de
/// sortie, une cible OpenBible.info sans verset Segond ou une surcharge de
/// notoriété sur un verset non éligible.
PalierA _palierA(String data) {
  final palier = PalierA.calculer(data);
  if (palier.brute.ignorees.isNotEmpty ||
      palier.surchargesInconnues.isNotEmpty) {
    stderr.writeln(
      'Cibles sans verset Segond : ${palier.brute.ignorees.length} ; '
      'surcharges sur des versets non éligibles : '
      '${palier.surchargesInconnues.join(', ')}',
    );
    exitCode = 1;
  }
  return palier;
}

/// Écrit [contenu] dans `build/<nom>` et affiche son chemin.
void _rapport(Directory racine, String nom, String contenu) {
  final fichier = File(p.join(racine.path, 'build', nom))
    ..createSync(recursive: true)
    ..writeAsStringSync(contenu);
  stdout.writeln('Rapport : ${p.relative(fichier.path, from: racine.path)}');
}

/// `notoriete` : notoriété de chaque verset éligible ; les cinq versets les
/// plus cités de chaque livre dans `build/rapport_notoriete.md` (LUM-025).
void _notoriete() {
  final racine = trouverRacine(Directory.current);
  final palier = _palierA(p.join(racine.path, 'data'));
  stdout.writeln('${palier.notoriete.length} versets éligibles notés.');
  _rapport(
    racine,
    'rapport_notoriete.md',
    rapportNotoriete(palier.notoriete, palier.brute.votes, [
      for (final l in codesLivres) l.osis,
    ], ignorees: palier.brute.ignorees),
  );
}

/// `difficulte` : difficulté de chaque verset éligible ; minimum, médiane,
/// maximum et versets les plus faciles de chaque livre dans
/// `build/rapport_difficulte.md` (LUM-026).
void _difficulte() {
  final racine = trouverRacine(Directory.current);
  final palier = _palierA(p.join(racine.path, 'data'));
  stdout.writeln('${palier.difficulte.length} versets éligibles notés.');
  _rapport(
    racine,
    'rapport_difficulte.md',
    rapportDifficulte(palier.difficulte, [for (final l in codesLivres) l.osis]),
  );
}

/// `allocation` : niveaux de chaque livre, lignes de grille et tailles des
/// tranches dans `build/rapport_allocation.md` (LUM-027).
void _allocation() {
  final racine = trouverRacine(Directory.current);
  final palier = _palierA(p.join(racine.path, 'data'));
  final niveaux = palier.allocation.values.fold<int>(0, (s, n) => s + n.length);
  stdout.writeln(
    '${niveauParVerset(palier.allocation).length} versets alloués, '
    '$niveaux niveaux dans ${palier.allocation.length} livres.',
  );
  _rapport(
    racine,
    'rapport_allocation.md',
    rapportAllocation(palier.allocation, [for (final l in codesLivres) l.osis]),
  );
}

/// `build [--check]` : construit `build/corpus.sqlite` et
/// `build/manifest.json` (LUM-016). Avec `--check`, construit une seconde
/// fois et échoue si les deux fichiers diffèrent, si la taille dépasse
/// 25 Mo ou si une clé étrangère est violée.
void _build(List<String> options) {
  final verifier = options.contains('--check');
  if (options.any((o) => o != '--check')) {
    stderr.writeln('Usage : build [--check]');
    exitCode = 64;
    return;
  }
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  final fichierLivres = File(p.join(data, 'livres.yaml'));
  if (!fichierLivres.existsSync()) {
    stderr.writeln(
      'data/livres.yaml est absent : il est produit par LUM-014 '
      '(métadonnées des livres). Le corpus ne peut pas être construit sans.',
    );
    exitCode = 1;
    return;
  }
  final livres = lireLivres(fichierLivres);
  final banque = _banqueEncouragements(data);
  if (banque == null) {
    exitCode = 1;
    return;
  }
  final palier = _palierA(data);
  final version = lireVersionCorpus(data);
  final empreinte = empreinteSources(data);
  Manifeste construire(String nom) => construireCorpus(
    palier: palier,
    livres: livres,
    versionCorpus: version,
    empreinte: empreinte,
    sortie: File(p.join(racine.path, 'build', nom)),
    encouragements: banque,
    dossierAnnotations: Directory(p.join(data, 'annotations')),
    dossierQuestionBank: Directory(p.join(data, 'question_bank')),
  );

  final manifeste = construire('corpus.sqlite');
  File(p.join(racine.path, 'build', 'manifest.json'))
      .writeAsStringSync(manifeste.enJson());
  final compresse = ecrireCorpusCompresse(
    File(p.join(racine.path, 'build', 'corpus.sqlite')),
    File(p.join(racine.path, 'build', nomCorpusCompresse)),
  );
  String mio(int octets) => (octets / 1024 / 1024).toStringAsFixed(1);
  stdout
    ..writeln(
      'Corpus ${manifeste.versionCorpus} : ${manifeste.livres} livres, '
      '${manifeste.versets} versets, ${manifeste.eligibles} éligibles, '
      '${mio(manifeste.taille)} Mio (${mio(compresse)} Mio en gzip).',
    )
    ..writeln('SHA-256 : ${manifeste.sha256}')
    ..writeln(
      'build/corpus.sqlite, build/$nomCorpusCompresse et build/manifest.json '
      'écrits.',
    );
  // CORP-09 : la limite porte sur le fichier embarqué et servi, le gzip.
  if (compresse > tailleMaxCorpus) {
    stderr.writeln('Le corpus compressé dépasse 25 Mio.');
    exitCode = 1;
  }
  if (verifier) {
    final second = construire('corpus.check.sqlite');
    File(p.join(racine.path, 'build', 'corpus.check.sqlite')).deleteSync();
    if (second.sha256 != manifeste.sha256) {
      stderr.writeln(
        'Build non reproductible : ${manifeste.sha256} puis ${second.sha256}.',
      );
      exitCode = 1;
    } else {
      stdout.writeln('Second build identique : build reproductible.');
    }
  }
}

/// `sample [--livre X] [--n 50] [--graine 1] [--forcer]` : tire un
/// échantillon reproductible et écrit `docs/relectures/<X>.csv` pour la
/// relecture du palier A (LUM-028, LUM-029). Sans `--livre`, tire les 66
/// livres. Avec `--livre`, refuse d'écraser un fichier existant sans
/// `--forcer`. Sans `--livre`, saute les fichiers déjà présents.
void _sample(List<String> options) {
  String? livre;
  var n = 50;
  var graine = 1;
  var forcer = false;
  var invalide = false;
  for (var i = 0; i < options.length; i++) {
    final valeur = i + 1 < options.length ? options[i + 1] : null;
    switch (options[i]) {
      case '--livre' when valeur != null:
        livre = valeur;
        i++;
      case '--n' when valeur != null && int.tryParse(valeur) != null:
        n = int.parse(valeur);
        i++;
      case '--graine' when valeur != null && int.tryParse(valeur) != null:
        graine = int.parse(valeur);
        i++;
      case '--forcer':
        forcer = true;
      default:
        invalide = true;
        i = options.length;
    }
  }
  if (invalide ||
      n < 1 ||
      (livre != null && !codesLivres.any((l) => l.osis == livre))) {
    stderr.writeln(
      'Usage : sample [--livre <code OSIS>] [--n 50] [--graine 1] [--forcer]',
    );
    exitCode = 64;
    return;
  }
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  final livres = livre == null
      ? [for (final l in codesLivres) l.osis]
      : [livre];
  // Même texte (NFC) et mêmes lexiques que le corpus (LUM-016).
  final lexiques = LexiquesPalierA.lire(data);
  for (final id in livres) {
    final sortie = File(p.join(racine.path, 'docs', 'relectures', '$id.csv'));
    if (sortie.existsSync() && !forcer) {
      if (livre != null) {
        stderr.writeln(
          '${p.relative(sortie.path, from: racine.path)} existe déjà '
          '(peut-être déjà relu) : ajoutez --forcer pour le remplacer.',
        );
        exitCode = 1;
        return;
      }
      stdout.writeln(
        '${p.relative(sortie.path, from: racine.path)} existe déjà, ignoré.',
      );
      continue;
    }
    final versets = textesVersets(data, livre: id);
    final statuts = statutsEligibilite(data, versets, lexiques);
    final calcul = lexiques.masquables(versets);
    final lignes = lignesRelecture(
      tirerEchantillon(versets, n, graine),
      statuts,
      calcul,
    );
    sortie
      ..createSync(recursive: true)
      ..writeAsStringSync(echantillonEnCsv(lignes));
    stdout.writeln(
      '$id : ${lignes.length} versets sur ${versets.length} '
      '(graine $graine) : ${p.relative(sortie.path, from: racine.path)}',
    );
  }
}

/// `sample-report` : taux d'erreur des CSV de `docs/relectures/<Livre>.csv`.
void _sampleReport() {
  final racine = trouverRacine(Directory.current);
  final dossier = Directory(p.join(racine.path, 'docs', 'relectures'));
  if (!dossier.existsSync()) {
    stderr.writeln('docs/relectures/ est absent.');
    exitCode = 1;
    return;
  }
  final connus = {for (final l in codesLivres) l.osis};
  final fichiers = dossier.listSync().whereType<File>().where((f) {
    final nom = p.basenameWithoutExtension(f.path);
    return f.path.endsWith('.csv') && connus.contains(nom);
  }).toList()..sort((a, b) => a.path.compareTo(b.path));
  if (fichiers.isEmpty) {
    stderr.writeln('Aucun CSV de livre dans docs/relectures/.');
    exitCode = 1;
    return;
  }
  try {
    final lignes = <LigneRapportEchantillon>[
      for (final fichier in fichiers)
        rapportEchantillonLivre(
          p.basenameWithoutExtension(fichier.path),
          lireEchantillonCsv(fichier.readAsStringSync()),
        ),
    ];
    stdout.write(RapportEchantillon(lignes).texte());
    final depasses = [
      for (final l in lignes)
        if (l.auDessusDuSeuil) l.livre,
    ];
    if (depasses.isNotEmpty) {
      stderr.writeln(
        'Taux d\'erreur au-dessus de 5 % : ${depasses.join(', ')}. '
        'Corriger la règle (LUM-023 ou LUM-024), puis tirer un nouvel '
        'échantillon.',
      );
      exitCode = 1;
    }
  } on FormatException catch (e) {
    stderr.writeln(e.message);
    exitCode = 1;
  }
}

class _SqliteReader implements SqlReader {
  _SqliteReader(this.db);

  final Database db;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) async => [for (final row in db.select(sql, arguments)) Map.of(row)];
}

/// `questions-sample [--livre Mark] [--graine 1] [--forcer]`.
Future<void> _questionsSample(List<String> options) async {
  String? livre;
  var graine = 1;
  var forcer = false;
  for (var i = 0; i < options.length; i++) {
    final valeur = i + 1 < options.length ? options[i + 1] : null;
    switch (options[i]) {
      case '--livre' when valeur != null:
        livre = valeur;
        i++;
      case '--graine' when valeur != null && int.tryParse(valeur) != null:
        graine = int.parse(valeur);
        i++;
      case '--forcer':
        forcer = true;
      default:
        stderr.writeln(
          'Usage : questions-sample [--livre <code OSIS>] [--graine 1] [--forcer]',
        );
        exitCode = 64;
        return;
    }
  }
  if (livre != null && !codesLivres.any((l) => l.osis == livre)) {
    stderr.writeln('Livre inconnu : $livre');
    exitCode = 64;
    return;
  }
  final racine = trouverRacine(Directory.current);
  final fichier = File(p.join(racine.path, 'build', 'corpus.sqlite'));
  if (!fichier.existsSync()) {
    stderr.writeln(
      'build/corpus.sqlite absent : lancez d’abord corpus_tools build.',
    );
    exitCode = 1;
    return;
  }
  final db = sqlite3.open(fichier.path, mode: OpenMode.readOnly);
  final corpus = SqlCorpusRepository(_SqliteReader(db), checksum: 'corpus');
  try {
    final livres = livre == null
        ? [for (final b in await corpus.books()) b.id]
        : [livre];
    var incomplet = false;
    for (final id in livres) {
      final sortie = File(
        p.join(racine.path, 'docs', 'relectures', 'questions', '$id.csv'),
      );
      if (sortie.existsSync() && !forcer) {
        stderr.writeln(
          '${p.relative(sortie.path, from: racine.path)} existe déjà '
          '(peut-être déjà relu) : ajoutez --forcer pour le remplacer.',
        );
        exitCode = 1;
        return;
      }
      final echantillon = await tirerQuestions(corpus, id, graine: graine);
      sortie
        ..createSync(recursive: true)
        ..writeAsStringSync(
          questionsEnCsv([
            for (final q in echantillon.questions) ligneQuestion(id, q),
          ]),
        );
      stdout.writeln(
        '$id : ${echantillon.questions.length} questions '
        '(graine $graine) → ${p.relative(sortie.path, from: racine.path)}',
      );
      if (!echantillon.complet) {
        incomplet = true;
        stderr.writeln('  quota incomplet : ${echantillon.manquants}');
      }
    }
    if (incomplet) exitCode = 1;
  } finally {
    db.close();
  }
}

void _questionsReport() {
  final racine = trouverRacine(Directory.current);
  final dossier = Directory(
    p.join(racine.path, 'docs', 'relectures', 'questions'),
  );
  if (!dossier.existsSync()) {
    stderr.writeln('docs/relectures/questions/ est absent.');
    exitCode = 1;
    return;
  }
  final fichiers =
      dossier
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.csv'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  if (fichiers.isEmpty) {
    stderr.writeln('Aucun CSV dans docs/relectures/questions/.');
    exitCode = 1;
    return;
  }
  try {
    final lignes = <LigneQuestion>[
      for (final fichier in fichiers)
        ...lireQuestionsCsv(fichier.readAsStringSync()),
    ];
    stdout.write(rapportQuestions(lignes).texte());
  } on FormatException catch (e) {
    stderr.writeln(e.message);
    exitCode = 1;
  }
}

/// La banque d'encouragements (LUM-081), ou `null` si elle a des problèmes
/// (ils sont écrits sur la sortie d'erreur). Sans fichier, la banque est
/// vide.
List<EncouragementMessage>? _banqueEncouragements(String data) {
  final fichier = File(p.join(data, 'encouragements', 'banque.yaml'));
  if (!fichier.existsSync()) return const [];
  final banque = readEncouragementBank(fichier);
  if (banque.problems.isNotEmpty) {
    stderr
      ..writeln(
        'data/encouragements/banque.yaml : ${banque.problems.length} '
        'problème(s).',
      )
      ..writeAll(banque.problems.map((e) => '  $e\n'));
    return null;
  }
  return banque.messages;
}

void _encouragementsCheck(List<String> options) {
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  if (!File(p.join(data, 'encouragements', 'banque.yaml')).existsSync()) {
    stderr.writeln('data/encouragements/banque.yaml est absent.');
    exitCode = 1;
    return;
  }
  final messages = _banqueEncouragements(data);
  if (messages == null) {
    exitCode = 1;
    return;
  }
  final actifs = messages.where((m) => m.active).length;
  stdout.writeln(
    "Banque d'encouragements : ${messages.length} message(s), $actifs "
    'actif(s) et relu(s), ${messages.length - actifs} brouillon(s). OK.',
  );
  if (options.contains('--stats')) {
    stdout.write(encouragementVolumeReport(messages));
  }
  // LUM-082 : les grammaires, s'il y en a. Toutes leurs combinaisons doivent
  // avoir été relues.
  final grammaires = File(p.join(data, 'encouragements', 'grammaires.yaml'));
  if (!grammaires.existsSync()) return;
  final relues = File(p.join(data, 'encouragements', 'expansions_relues.txt'));
  final controle = controlerGrammaires(
    yaml: grammaires.readAsStringSync(),
    relues: relues.existsSync() ? relues.readAsStringSync() : '',
    source: 'data/encouragements/grammaires.yaml',
  );
  if (controle.problems.isNotEmpty || controle.manquantes.isNotEmpty) {
    final sortie = File(
      p.join(racine.path, 'build', 'expansions_a_relire.txt'),
    );
    sortie.parent.createSync(recursive: true);
    sortie.writeAsStringSync(expansionsARelire(controle.manquantes));
    stderr
      ..writeln(
        'Grammaires : ${controle.problems.length} problème(s), '
        '${controle.manquantes.length} combinaison(s) non relue(s).',
      )
      ..writeAll(controle.problems.map((e) => '  $e\n'));
    if (controle.manquantes.isNotEmpty) {
      stderr.writeln('  → ${p.relative(sortie.path, from: racine.path)}');
    }
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Grammaires : ${controle.total} combinaison(s), toutes relues. OK.',
  );
}
