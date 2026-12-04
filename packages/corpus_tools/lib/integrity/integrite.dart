/// Contrôle d'intégrité du texte et de la versification (LUM-015).
///
/// Détecte les livres manquants, les nombres anormaux de chapitres ou de
/// versets, les lacunes dans la numérotation, les versets vides, les
/// doublons et les caractères hors de la liste autorisée. Toute anomalie qui
/// n'est pas justifiée dans `data/source/versification.md` fait échouer
/// `corpus_tools check`.
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:path/path.dart' as p;

import '../books/osis_codes.dart';
import '../usfm/raw_verse.dart';
import '../usfm/usfm_parser.dart';

/// Une anomalie, avec une clé stable (par exemple `lacune:Rom.16.24`) qui
/// permet de la justifier dans `versification.md`.
class Anomalie {
  /// Crée une anomalie.
  const Anomalie(this.cle, this.description);

  /// Clé stable : `type:référence`.
  final String cle;

  /// Explication lisible.
  final String description;

  @override
  String toString() => '$cle : $description';
}

/// Caractères autorisés dans le texte des versets : lettres latines et
/// lettres accentuées du français, espaces (dont insécables) et ponctuation
/// de la Segond. Les chiffres n'y sont pas : la Segond écrit les nombres en
/// toutes lettres, un chiffre trahirait un reste de balise.
const String caracteresAutorises =
    'abcdefghijklmnopqrstuvwxyz'
    'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
    'àâäçéèêëîïôöùûüÿæœ'
    'ÀÂÄÇÉÈÊËÎÏÔÖÙÛÜŸÆŒ'
    "   .,;:!?’'-–—()[]«»“”…";

/// Table de référence : pour chaque code OSIS, le nombre de versets de
/// chaque chapitre (`data/source/versification_reference.txt`).
class ReferenceVersification {
  /// Crée une table de référence.
  const ReferenceVersification(this.versetsParChapitre);

  /// Lit la table : une ligne par livre, code OSIS puis nombres de versets.
  /// Les lignes vides et celles qui commencent par `#` sont ignorées.
  factory ReferenceVersification.lire(File fichier) {
    final table = <String, List<int>>{};
    final lignes = fichier.readAsLinesSync();
    for (var i = 0; i < lignes.length; i++) {
      final ligne = lignes[i].trim();
      if (ligne.isEmpty || ligne.startsWith('#')) continue;
      final champs = ligne.split(RegExp(r'\s+'));
      final nombres = [for (final c in champs.skip(1)) int.tryParse(c)];
      if (nombres.isEmpty || nombres.any((n) => n == null || n < 1)) {
        throw FormatException('ligne ${i + 1} : nombres illisibles', ligne);
      }
      if (table.containsKey(champs.first)) {
        throw FormatException('ligne ${i + 1} : livre en double', ligne);
      }
      table[champs.first] = [for (final n in nombres) n!];
    }
    return ReferenceVersification(table);
  }

  /// Code OSIS → nombre de versets de chaque chapitre (chapitre 1 en tête).
  final Map<String, List<int>> versetsParChapitre;
}

CodeLivre? _livreOuNull(String usfm) {
  for (final livre in codesLivres) {
    if (livre.usfm == usfm) return livre;
  }
  return null;
}

String _codePoint(int rune) =>
    'U+${rune.toRadixString(16).toUpperCase().padLeft(4, '0')}';

/// Compare les [versets] lus à la [reference] et à la liste des 66 livres.
List<Anomalie> verifierCorpus(
  Iterable<RawVerse> versets,
  ReferenceVersification reference,
) {
  final anomalies = <Anomalie>[];
  final autorises = caracteresAutorises.runes.toSet();
  final structure = <String, Map<int, List<int>>>{};
  final vus = <String>{};

  for (final v in versets) {
    final livre = _livreOuNull(v.livreUsfm);
    if (livre == null) {
      anomalies.add(
        Anomalie('livre-inconnu:${v.livreUsfm}', 'code USFM inconnu'),
      );
      continue;
    }
    final id = '${livre.osis}.${v.chapitre}.${v.verset}';
    if (!vus.add(id)) {
      anomalies.add(Anomalie('doublon:$id', '$id apparaît plusieurs fois'));
    }
    if (v.texte.trim().isEmpty) {
      anomalies.add(Anomalie('verset-vide:$id', '$id est vide'));
    }
    final horsListe = v.texte.runes.where((r) => !autorises.contains(r));
    for (final rune in horsListe.toSet()) {
      final code = _codePoint(rune);
      anomalies.add(
        Anomalie(
          'caractere:$code:$id',
          'caractère « ${String.fromCharCode(rune)} » ($code) non autorisé '
              'dans $id',
        ),
      );
    }
    structure
        .putIfAbsent(livre.osis, () => {})
        .putIfAbsent(v.chapitre, () => [])
        .add(v.verset);
  }

  for (final livre in codesLivres) {
    final osis = livre.osis;
    final chapitres = structure[osis];
    if (chapitres == null) {
      anomalies.add(Anomalie('livre-manquant:$osis', '$osis est absent'));
      continue;
    }
    if (chapitres.length != livre.chapitres) {
      anomalies.add(
        Anomalie(
          'chapitres:$osis',
          '$osis a ${chapitres.length} chapitres, ${livre.chapitres} attendus',
        ),
      );
    }
    final attendus = reference.versetsParChapitre[osis];
    if (attendus == null) {
      anomalies.add(
        Anomalie('reference-absente:$osis', '$osis absent de la référence'),
      );
      continue;
    }
    for (var c = 1; c <= attendus.length; c++) {
      final numeros = chapitres[c];
      if (numeros == null) {
        anomalies.add(
          Anomalie('chapitre-manquant:$osis.$c', 'chapitre $osis.$c absent'),
        );
        continue;
      }
      final distincts = numeros.toSet();
      if (distincts.length != attendus[c - 1]) {
        anomalies.add(
          Anomalie(
            'versets:$osis.$c',
            '$osis.$c a ${distincts.length} versets, ${attendus[c - 1]} '
                'attendus',
          ),
        );
      }
      final dernier = distincts.reduce(math.max);
      for (var n = 1; n <= dernier; n++) {
        if (!distincts.contains(n)) {
          anomalies.add(Anomalie('lacune:$osis.$c.$n', '$osis.$c.$n manque'));
        }
      }
    }
    final enTrop = chapitres.keys.where((c) => c < 1 || c > attendus.length);
    for (final c in enTrop.toList()..sort()) {
      anomalies.add(
        Anomalie('chapitre-en-trop:$osis.$c', 'chapitre $osis.$c inattendu'),
      );
    }
  }
  return anomalies;
}

/// Lit les clés des anomalies justifiées : les clés entre accents graves en
/// tête des lignes de tableau de la section « ## Anomalies acceptées ».
Set<String> lireAnomaliesAcceptees(File versificationMd) {
  final cles = <String>{};
  var dansSection = false;
  final cle = RegExp(r'^\|\s*`([^`]+)`');
  for (final ligne in versificationMd.readAsLinesSync()) {
    if (ligne.startsWith('## ')) {
      dansSection = ligne.trim() == '## Anomalies acceptées';
      continue;
    }
    if (!dansSection) continue;
    final m = cle.firstMatch(ligne);
    if (m != null) cles.add(m.group(1)!);
  }
  return cles;
}

/// Résultat d'une vérification.
class ResultatVerification {
  /// Crée un résultat.
  const ResultatVerification({
    required this.anomalies,
    required this.acceptees,
    required this.nombreVersets,
  });

  /// Toutes les anomalies détectées.
  final List<Anomalie> anomalies;

  /// Clés justifiées dans `versification.md`.
  final Set<String> acceptees;

  /// Nombre de versets lus.
  final int nombreVersets;

  /// Anomalies non justifiées : elles font échouer la commande.
  List<Anomalie> get nonJustifiees =>
      anomalies.where((a) => !acceptees.contains(a.cle)).toList();

  /// Justifications qui ne correspondent plus à aucune anomalie.
  List<String> get justificationsInutiles {
    final cles = anomalies.map((a) => a.cle).toSet();
    return acceptees.where((c) => !cles.contains(c)).toList()..sort();
  }

  /// Vrai si aucune anomalie n'est injustifiée.
  bool get ok => nonJustifiees.isEmpty;

  /// Rapport Markdown (`build/rapport_integrite.md`), sans date : deux
  /// exécutions sur le même texte donnent le même fichier.
  String rapport() {
    final b = StringBuffer()
      ..writeln("# Rapport d'intégrité du corpus (LUM-015)")
      ..writeln()
      ..writeln('- Versets lus : $nombreVersets')
      ..writeln('- Anomalies détectées : ${anomalies.length}')
      ..writeln(
        '- Anomalies justifiées : ${anomalies.length - nonJustifiees.length}',
      )
      ..writeln('- **Anomalies non justifiées : ${nonJustifiees.length}**')
      ..writeln()
      ..writeln(
        ok ? 'Résultat : **conforme**.' : 'Résultat : **non conforme**.',
      )
      ..writeln();
    void liste(String titre, Iterable<String> lignes) {
      b
        ..writeln('## $titre')
        ..writeln();
      if (lignes.isEmpty) b.writeln('Aucune.');
      for (final l in lignes) {
        b.writeln('- $l');
      }
      b.writeln();
    }

    liste(
      'Anomalies non justifiées',
      nonJustifiees.map((a) => '`${a.cle}` : ${a.description}'),
    );
    liste(
      'Anomalies justifiées (data/source/versification.md)',
      anomalies
          .where((a) => acceptees.contains(a.cle))
          .map((a) => '`${a.cle}` : ${a.description}'),
    );
    liste(
      'Justifications devenues inutiles',
      justificationsInutiles.map((c) => '`$c`'),
    );
    return b.toString();
  }
}

/// Cherche la racine du dépôt (le dossier qui contient `data/source`) en
/// remontant depuis [depart].
Directory trouverRacine(Directory depart) {
  var dossier = depart.absolute;
  while (true) {
    if (Directory(p.join(dossier.path, 'data', 'source')).existsSync()) {
      return dossier;
    }
    final parent = dossier.parent;
    if (parent.path == dossier.path) {
      throw StateError('racine du dépôt introuvable depuis ${depart.path}');
    }
    dossier = parent;
  }
}

/// Vérifie le texte de la Segond du dépôt dont [racine] est la racine.
ResultatVerification verifierDepot(Directory racine) {
  final source = p.join(racine.path, 'data', 'source');
  final fichiers =
      Directory(p.join(source, 'fraLSG', 'usfm'))
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.usfm'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final versets = [for (final f in fichiers) ...lireFichierUsfm(f)];
  final reference = ReferenceVersification.lire(
    File(p.join(source, 'versification_reference.txt')),
  );
  return ResultatVerification(
    anomalies: verifierCorpus(versets, reference),
    acceptees: lireAnomaliesAcceptees(File(p.join(source, 'versification.md'))),
    nombreVersets: versets.length,
  );
}
