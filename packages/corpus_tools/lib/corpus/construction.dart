/// Construction de `corpus.sqlite` et du manifeste (LUM-016, CORP-08,
/// CORP-09).
///
/// Le build est **reproductible** : insertions dans l'ordre canonique, aucune
/// date dans les données, `VACUUM` à la fin. Deux builds à partir des mêmes
/// fichiers donnent un fichier identique, octet pour octet (même SHA-256).
///
/// Le corpus ne contient que les livres décrits dans `data/livres.yaml`
/// (LUM-014) : en J1, Marc peut y être seul.
///
/// `maskable_json` : une seule liste d'entiers, quatre par mot masquable
/// (`d, f, c, s, d, f, c, s…`), du plus intéressant au moins intéressant.
/// Des objets avec leurs clés prenaient 11 Mo sur les 26 du corpus (LUM-171).
/// - `d`, `f` : position du premier et du dernier caractère du mot dans
///   `verses.text` (le mot est `text.substring(d, f + 1)`) ;
/// - `c` : catégorie (0 `autre`, 1 `nom_propre`, 2 `titre_divin`, 3 `nombre`) ;
/// - `s` : score, en centièmes.
/// La forme affichée et la forme normalisée ne sont pas stockées : elles se
/// déduisent du texte.
library;

import 'dart:convert';
import 'dart:io';

import 'package:corpus_tools/annotation/allocation.dart';
import 'package:corpus_tools/annotation/masquables.dart';
import 'package:corpus_tools/annotation/notoriete.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/annotation/palier_b.dart';
import 'package:corpus_tools/books/osis_codes.dart';
import 'package:corpus_tools/corpus/livres.dart';
import 'package:corpus_tools/corpus/schema.dart';
import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Taille maximale du corpus **compressé en gzip** (`corpus.sqlite.gz`), en
/// octets (critère de LUM-016, CORP-09) : c'est le fichier embarqué dans
/// l'application et servi sur le Web, où Cloudflare Pages refuse les
/// fichiers de plus de 25 Mio.
const int tailleMaxCorpus = 25 * 1024 * 1024;

final RegExp _semver = RegExp(r'^\d+\.\d+\.\d+$');

/// Lit la version du corpus dans `data/VERSION` (versionnage sémantique,
/// par exemple `0.1.0`).
String lireVersionCorpus(String data) {
  final version = File(p.join(data, 'VERSION')).readAsStringSync().trim();
  if (!_semver.hasMatch(version)) {
    throw FormatException("data/VERSION : « $version » n'est pas X.Y.Z.");
  }
  return version;
}

/// Empreinte des sources figées : SHA-256 de la concaténation des fichiers
/// `SHA256SUMS` de la Segond et d'OpenBible.info. Elle change dès qu'une
/// source change.
String empreinteSources(String data) {
  final octets = <int>[
    for (final source in ['fraLSG', 'openbible'])
      ...File(p.join(data, 'source', source, 'SHA256SUMS')).readAsBytesSync(),
  ];
  return sha256.convert(octets).toString();
}

/// Les mots masquables au format de `maskable_json` (voir l'en-tête).
String masquablesCorpusJson(List<MotMasquable> mots) => jsonEncode([
  for (final m in mots) ...[
    m.debut,
    m.fin,
    switch (m.categorie) {
      'autre' => 0,
      'nom_propre' => 1,
      'titre_divin' => 2,
      'nombre' => 3,
      final autre => throw ArgumentError.value(autre, 'categorie'),
    },
    (m.score * 100).round(),
  ],
]);

/// Le manifeste (`build/manifest.json`).
class Manifeste {
  /// Crée un manifeste.
  const Manifeste({
    required this.versionCorpus,
    required this.versionAllocation,
    required this.sha256,
    required this.taille,
    required this.livres,
    required this.versets,
    required this.eligibles,
  });

  /// Version du corpus (`data/VERSION`).
  final String versionCorpus;

  /// Version de l'allocation des niveaux (LUM-027).
  final int versionAllocation;

  /// SHA-256 de `corpus.sqlite`.
  final String sha256;

  /// Taille de `corpus.sqlite`, en octets.
  final int taille;

  /// Nombre de livres.
  final int livres;

  /// Nombre de versets.
  final int versets;

  /// Nombre de versets éligibles.
  final int eligibles;

  /// Contenu JSON, clés dans un ordre fixe.
  Map<String, Object> toJson() => {
    'corpus_version': versionCorpus,
    'allocation_version': versionAllocation,
    'sha256': sha256,
    'size': taille,
    'books': livres,
    'verses': versets,
    'eligible_verses': eligibles,
  };

  /// Le manifeste tel qu'il est écrit sur le disque.
  String enJson() =>
      '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';
}

/// Écrit [sortie] (`corpus.sqlite`) à partir du palier A, du palier B
/// ([dossierAnnotations], `data/annotations/` par défaut si fourni) et des
/// métadonnées des [livres], et rend le manifeste. Remplace un fichier
/// existant. Lève une [StateError] si une clé étrangère est violée.
Manifeste construireCorpus({
  required PalierA palier,
  required List<MetaLivre> livres,
  required String versionCorpus,
  required String empreinte,
  required File sortie,
  List<EncouragementMessage> encouragements = const [],
  Directory? dossierAnnotations,
  /// Banque préparée (`data/question_bank/*.json`) injectée dans
  /// `prepared_questions`. Ignorée si absente.
  Directory? dossierQuestionBank,
}) {
  for (final f in [sortie, File('${sortie.path}-journal')]) {
    if (f.existsSync()) f.deleteSync();
  }
  sortie.parent.createSync(recursive: true);
  final retenus = {for (final l in livres) l.id};
  final versets = [
    for (final v in palier.versets)
      if (retenus.contains(_livre(v.id))) v,
  ];
  final niveaux = niveauParVerset(palier.allocation);

  final db = sqlite3.open(sortie.path);
  try {
    db
      ..execute('PRAGMA foreign_keys = ON;')
      ..execute(schemaCorpus)
      ..execute('BEGIN;');

    for (final (id, nom) in testaments) {
      db.execute('INSERT INTO testaments VALUES (?, ?)', [id, nom]);
    }
    for (final c in categoriesLivres) {
      db.execute('INSERT INTO categories VALUES (?, ?, ?, ?)', [
        c.id,
        c.nom,
        c.testament,
        c.rang,
      ]);
    }

    for (final livre in livres) {
      final duLivre = versets.where((v) => _livre(v.id) == livre.id).toList();
      final chapitres = <int, int>{};
      for (final v in duLivre) {
        final c = _chapitre(v.id);
        chapitres[c] = (chapitres[c] ?? 0) + 1;
      }
      db.execute(
        'INSERT INTO books VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          livre.id,
          codesLivres.firstWhere((l) => l.osis == livre.id).usfm,
          livre.rang,
          livre.nomCourt,
          livre.nomLong,
          livre.formeNominale,
          livre.formeGenitive,
          livre.testament,
          livre.idCategorie,
          chapitres.length,
          duLivre.length,
          duLivre.where((v) => palier.statuts[v.id]!.eligible).length,
          palier.allocation[livre.id]?.length ?? 0,
          0, // palier_b : rempli après data/annotations/.
        ],
      );
      for (final MapEntry(key: numero, value: nombre) in chapitres.entries) {
        db.execute('INSERT INTO chapters VALUES (?, ?, ?, ?)', [
          '${livre.id}.$numero',
          livre.id,
          numero,
          nombre,
        ]);
      }
      final masquables = palier.masquables(livre.id);
      for (final v in duLivre) {
        final (_, chapitre, numero) = _decouper(v.id);
        db.execute('INSERT INTO verses VALUES (?, ?, ?, ?, ?, ?, ?)', [
          v.id,
          v.ordre,
          livre.id,
          chapitre,
          numero,
          v.texte,
          v.texteNormalise,
        ]);
        final statut = palier.statuts[v.id]!;
        db.execute(
          'INSERT INTO verse_annotations VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            v.id,
            statut.eligible ? 1 : 0,
            statut.motif,
            masquablesCorpusJson(masquables[v.id] ?? const []),
            // Un verset non éligible n'est jamais proposé : notoriété 0,
            // difficulté 1, pas de niveau.
            palier.notoriete[v.id] ?? 0.0,
            palier.difficulte[v.id] ?? 1.0,
            niveaux[v.id],
            0, // sensitive : palier B.
            0, // hors_episode : palier B.
          ],
        );
      }
      for (final n in palier.allocation[livre.id] ?? const <NiveauAlloue>[]) {
        db.execute('INSERT INTO level_allocation VALUES (?, ?, ?, ?)', [
          livre.id,
          n.niveau,
          n.ligne,
          n.versets.length,
        ]);
      }
    }

    // Noms propres : deux canoniques distincts peuvent partager la même
    // forme normalisée (Saul et Saül). La clé est (forme_norm, canonique).
    for (final nom in palier.lexiques.nomsPropres.noms) {
      if (nom.aVerifier) continue;
      for (final forme in nom.formes) {
        db.execute('INSERT OR IGNORE INTO proper_names VALUES (?, ?, ?)', [
          normaliser(forme),
          nom.canonique,
          nom.type,
        ]);
      }
    }

    // Banque d'encouragements (LUM-081) : seuls les messages actifs, tous
    // relus (vérifié par bankProblems avant la construction).
    for (final m in encouragements.where((m) => m.active)) {
      db.execute('INSERT INTO encouragements VALUES (?, ?, ?, ?)', [
        m.id,
        m.toJson()['trigger'],
        jsonEncode(m.conditions.toJson()),
        m.text,
      ]);
    }

    // Palier B (LUM-030…036) : data/annotations/<Livre>/*.yaml
    if (dossierAnnotations != null) {
      final textes = {for (final v in versets) v.id: v.texte};
      final ords = {for (final v in versets) v.id: v.ordre};
      insererPalierB(
        db,
        dossierAnnotations: dossierAnnotations,
        textes: textes,
        ords: ords,
      );
    }

    // Banque préparée Biblolingo (66 livres) → prepared_questions.
    if (dossierQuestionBank != null && dossierQuestionBank.existsSync()) {
      insererQuestionBank(db, dossierQuestionBank: dossierQuestionBank);
    }

    for (final (cle, valeur) in [
      ('allocation_version', '$versionAllocation'),
      ('attribution_openbible', attributionOpenBible),
      ('corpus_version', versionCorpus),
      ('generated_from', 'corpus_tools build (LUM-016)'),
      ('source_sha256', empreinte),
    ]) {
      db.execute('INSERT INTO meta VALUES (?, ?)', [cle, valeur]);
    }
    db.execute('COMMIT;');

    final violations = db.select('PRAGMA foreign_key_check;');
    if (violations.isNotEmpty) {
      throw StateError('Clés étrangères violées : ${violations.rows.take(5)}');
    }
    db.execute('VACUUM;');
  } finally {
    db.close();
  }

  final octets = sortie.readAsBytesSync();
  return Manifeste(
    versionCorpus: versionCorpus,
    versionAllocation: versionAllocation,
    sha256: sha256.convert(octets).toString(),
    taille: octets.length,
    livres: livres.length,
    versets: versets.length,
    eligibles: versets.where((v) => palier.statuts[v.id]!.eligible).length,
  );
}

/// Injecte `data/question_bank/<book_id>.json` dans `prepared_questions`.
void insererQuestionBank(
  Database db, {
  required Directory dossierQuestionBank,
}) {
  final fichiers =
      [
        for (final f in dossierQuestionBank.listSync())
          if (f is File &&
              f.path.endsWith('.json') &&
              !f.path.endsWith('schema.json') &&
              !p.basename(f.path).startsWith('plan_'))
            f,
      ]..sort((a, b) => a.path.compareTo(b.path));
  for (final fichier in fichiers) {
    final raw = jsonDecode(fichier.readAsStringSync()) as Map<String, dynamic>;
    final bookId = raw['book_id'] as String? ?? p.basenameWithoutExtension(fichier.path);
    final questions = raw['questions'] as List? ?? const [];
    for (final item in questions) {
      final q = Map<String, dynamic>.from(item as Map);
      final payload = <String, dynamic>{
        'answer': q['answer'],
        if (q['choices'] != null) 'choices': q['choices'],
        if (q['pairs'] != null) 'pairs': q['pairs'],
        if (q['items'] != null) 'items': q['items'],
      };
      db.execute(
        'INSERT INTO prepared_questions VALUES '
        '(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          q['id'],
          q['book_id'] ?? bookId,
          q['chapter'],
          q['verse_start'],
          q['verse_end'],
          q['reference'],
          q['difficulty'],
          q['type'],
          q['prompt'],
          q['passage_hint'],
          jsonEncode(payload),
          q['explanation'],
          jsonEncode(q['tags'] ?? const []),
        ],
      );
    }
  }
}

String _livre(String id) => id.substring(0, id.indexOf('.'));

int _chapitre(String id) => _decouper(id).$2;

(String, int, int) _decouper(String id) {
  final parties = id.split('.');
  return (parties[0], int.parse(parties[1]), int.parse(parties[2]));
}
