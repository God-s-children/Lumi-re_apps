/// Lecture des annotations de palier B et insertion dans `corpus.sqlite`
/// (LUM-016 + LUM-030…036).
///
/// Format : `docs/annotation/format.md`. Seules les mentions / locuteurs /
/// péricopes en `valide` ou `corrige` sont écrites (les `propose` restent
/// hors base). Les locuteurs `exclu_qui: true` sont omis (pas de colonne
/// dédiée dans le schéma). Les événements n'ont pas de statut : tous sont
/// écrits dès que leurs versets sont présents.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:yaml/yaml.dart';

/// Positions (début, fin **incluse**) de la [occurrence]-ième [forme]
/// comme mot entier dans [texte]. `null` si absente.
(int, int)? spanForme(String texte, String forme, int occurrence) {
  final matches = RegExp(
    '(?<![\\p{L}-])${RegExp.escape(forme)}(?![\\p{L}-])',
    unicode: true,
  ).allMatches(texte).toList();
  if (occurrence < 1 || occurrence > matches.length) return null;
  final m = matches[occurrence - 1];
  return (m.start, m.end - 1);
}

/// Insère le palier B des livres présents sous [dossierAnnotations].
///
/// [textes] : `versetId → texte exact`. [ords] : `versetId → ord` global.
/// Les entrées dont le verset n'est pas dans [textes] sont ignorées
/// (construction partielle, ex. fixture Marc 1–4).
/// Un livre dont `livre.yaml` porte `dans_le_corpus: false` est ignoré.
/// Met `books.palier_b = 1` dès qu'un livre a au moins une mention, un
/// locuteur ou un événement écrit.
void insererPalierB(
  Database db, {
  required Directory dossierAnnotations,
  required Map<String, String> textes,
  required Map<String, int> ords,
}) {
  if (!dossierAnnotations.existsSync()) return;
  final livres = dossierAnnotations.listSync().whereType<Directory>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final dossier in livres) {
    final osis = p.basename(dossier.path);
    if (!_dansLeCorpus(dossier)) continue;
    final ok = _insererLivre(
      db,
      dossier: dossier,
      livre: osis,
      textes: textes,
      ords: ords,
    );
    if (ok) {
      db.execute('UPDATE books SET palier_b = 1 WHERE id = ?', [osis]);
    }
  }
}

/// Faux si `livre.yaml` retient le livre (`dans_le_corpus: false`) : sa
/// relecture n'est pas assez avancée pour en tirer des questions.
bool _dansLeCorpus(Directory dossier) {
  final f = File(p.join(dossier.path, 'livre.yaml'));
  if (!f.existsSync()) return true;
  final contenu = loadYaml(f.readAsStringSync());
  final valeur = contenu is YamlMap ? contenu['dans_le_corpus'] : null;
  if (valeur == null) return true;
  if (valeur is! bool) {
    throw FormatException('${f.path} : dans_le_corpus doit être true ou false');
  }
  return valeur;
}

bool _insererLivre(
  Database db, {
  required Directory dossier,
  required String livre,
  required Map<String, String> textes,
  required Map<String, int> ords,
}) {
  final entites = _liste(dossier, 'entites.yaml');
  final mentions = _liste(dossier, 'mentions.yaml');
  final locuteurs = _liste(dossier, 'locuteurs.yaml');
  final evenements = _liste(dossier, 'evenements.yaml');
  final pericopes = _liste(dossier, 'pericopes.yaml');
  final sensibles = _liste(dossier, 'sensibles.yaml');
  final horsEpisode = _liste(dossier, 'hors_episode.yaml');

  for (final e in entites) {
    db.execute('INSERT OR IGNORE INTO entities VALUES (?, ?, ?, ?)', [
      '${e['id']}',
      '${e['type']}',
      '${e['nom_affiche']}',
      e['description']?.toString(),
    ]);
  }

  var aDuContenu = false;

  for (final e in mentions) {
    final statut = '${e['statut']}';
    if (statut != 'valide' && statut != 'corrige') continue;
    final verset = '${e['verset']}';
    final texte = textes[verset];
    if (texte == null) continue;
    final forme = '${e['forme']}';
    final occurrence = e['occurrence'] as int;
    final span = spanForme(texte, forme, occurrence);
    if (span == null) {
      throw StateError(
        'mention : « $forme » occurrence $occurrence introuvable dans $verset',
      );
    }
    db.execute('INSERT INTO mentions VALUES (?, ?, ?, ?, ?)', [
      verset,
      span.$1,
      span.$2,
      forme,
      '${e['entite']}',
    ]);
    aDuContenu = true;
  }

  for (final e in locuteurs) {
    final statut = '${e['statut']}';
    if (statut != 'valide' && statut != 'corrige') continue;
    if (e['exclu_qui'] == true) continue;
    final verset = '${e['verset']}';
    if (!textes.containsKey(verset)) continue;
    final debut = e['debut'] as int;
    // Format YAML : fin exclusive → stockée inclusive (schéma / domain).
    final finExclusive = e['fin'] as int;
    db.execute('INSERT INTO speakers VALUES (?, ?, ?, ?)', [
      verset,
      debut,
      finExclusive - 1,
      '${e['entite']}',
    ]);
    aDuContenu = true;
  }

  for (final e in evenements) {
    final cle = '${e['verset_cle']}';
    if (!textes.containsKey(cle)) continue;
    final id = '${e['id']}';
    final versets = e['versets'];
    if (versets is! YamlList) {
      throw StateError('événement $id : versets doit être une liste');
    }
    final presents = [
      for (final v in versets)
        if (textes.containsKey('$v')) '$v',
    ];
    if (presents.isEmpty || !presents.contains(cle)) continue;
    db.execute('INSERT INTO events VALUES (?, ?, ?, ?, ?, ?)', [
      id,
      livre,
      '${e['sequence']}',
      e['rang'] as int,
      '${e['libelle']}',
      cle,
    ]);
    for (final v in presents) {
      db.execute('INSERT INTO event_verses VALUES (?, ?)', [id, v]);
    }
    aDuContenu = true;
  }

  for (final e in pericopes) {
    final statut = e['statut']?.toString();
    if (statut != null && statut != 'valide' && statut != 'corrige') continue;
    final debut = '${e['debut']}';
    final fin = '${e['fin']}';
    final firstOrd = ords[debut];
    final lastOrd = ords[fin];
    if (firstOrd == null || lastOrd == null) continue;
    db.execute('INSERT INTO pericopes VALUES (?, ?, ?, ?, ?)', [
      '${e['id']}',
      livre,
      '${e['titre']}',
      firstOrd,
      lastOrd,
    ]);
    aDuContenu = true;
  }

  for (final (liste, colonne) in [
    (sensibles, 'sensitive'),
    (horsEpisode, 'hors_episode'),
  ]) {
    for (final e in liste) {
      final verset = '${e['verset']}';
      if (!textes.containsKey(verset)) continue;
      db.execute(
        'UPDATE verse_annotations SET $colonne = 1 WHERE verse_id = ?',
        [verset],
      );
    }
  }

  return aDuContenu;
}

List<YamlMap> _liste(Directory dossier, String fichier) {
  final f = File(p.join(dossier.path, fichier));
  if (!f.existsSync()) return const [];
  final contenu = loadYaml(f.readAsStringSync());
  if (contenu == null) return const [];
  if (contenu is! YamlList) {
    throw FormatException('${dossier.path}/$fichier : une liste est attendue');
  }
  return [
    for (final e in contenu)
      if (e is YamlMap) e,
  ];
}
