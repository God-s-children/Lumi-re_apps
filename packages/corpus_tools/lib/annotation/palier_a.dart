/// Chaîne complète du palier A (LUM-023 à LUM-027) sur toute la Segond :
/// éligibilité, notoriété, difficulté et allocation des niveaux. Les mots
/// masquables (LUM-024) se calculent livre par livre avec [PalierA.masquables].
///
/// Utilisée par les commandes `eligibilite`, `notoriete`, `difficulte`,
/// `allocation` et `build` (LUM-016), pour qu'elles calculent toutes la même
/// chose à partir des mêmes fichiers.
library;

import 'dart:io';

import 'package:corpus_tools/annotation/allocation.dart';
import 'package:corpus_tools/annotation/difficulte.dart';
import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/annotation/masquables.dart';
import 'package:corpus_tools/annotation/notoriete.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:corpus_tools/text/verset_corpus.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;

/// Tous les versets de la Segond, prêts pour le corpus (texte NFC et texte
/// normalisé), dans l'ordre canonique.
List<VersetCorpus> lireVersetsCorpus(String data) {
  final versets = [
    for (final f in Directory(
      p.join(data, 'source', 'fraLSG', 'usfm'),
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm')))
      for (final v in lireFichierUsfm(f)) versetCorpus(v),
  ]..sort((a, b) => a.ordre.compareTo(b.ordre));
  return versets;
}

/// Identifiant et texte des versets, tous ou seulement ceux de [livre]
/// (code OSIS), dans l'ordre canonique.
List<(String, String)> textesVersets(String data, {String? livre}) => [
  for (final v in lireVersetsCorpus(data))
    if (livre == null || v.id.startsWith('$livre.')) (v.id, v.texte),
];

/// Statut d'éligibilité de chaque verset de [versets] (LUM-023), dérogations
/// de `data/regles/derogations_eligibilite.yaml` comprises.
Map<String, StatutEligibilite> statutsEligibilite(
  String data,
  List<(String, String)> versets,
  LexiquesPalierA lexiques,
) =>
    ReglesEligibilite(
      motsVides: lexiques.motsVides,
      negations: lexiques.negations,
      nomsPropres: lexiques.formesNomsPropres,
      nomsPropresCandidats: lexiques.formesNomsPropresCandidats,
    ).evaluerTout(
      versets,
      derogations: lireDerogations(
        File(p.join(data, 'regles', 'derogations_eligibilite.yaml')),
      ),
    );

/// Lexiques utilisés par le palier A (LUM-020 à LUM-022).
class LexiquesPalierA {
  /// Lit les lexiques de `data/lexiques/`.
  factory LexiquesPalierA.lire(String data) {
    final dossier = p.join(data, 'lexiques');
    return LexiquesPalierA._(
      motsVides: lireLexique(File(p.join(dossier, 'mots_vides.txt'))),
      negations: lireLexique(File(p.join(dossier, 'negations.txt'))),
      nomsPropres: LexiqueNomsPropres.lire(
        File(p.join(dossier, 'noms_propres.yaml')),
      ),
      titresDivins: File(p.join(dossier, 'titres_divins.txt'))
          .readAsLinesSync()
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toSet(),
      noms: lireFormes(File(p.join(dossier, 'noms_communs.txt'))),
      nombres: lireFormes(File(p.join(dossier, 'nombres.txt'))),
    );
  }

  LexiquesPalierA._({
    required this.motsVides,
    required this.negations,
    required this.nomsPropres,
    required this.titresDivins,
    required Set<String> noms,
    required this.nombres,
  }) : nomsAmbigus = {
         for (final n in noms)
           if (n.startsWith('*')) n.substring(1),
       },
       nomsCommuns = {
         for (final n in noms) n.startsWith('*') ? n.substring(1) : n,
       };

  /// Mots vides normalisés.
  final Set<String> motsVides;

  /// Négations normalisées.
  final Set<String> negations;

  /// Lexique des noms propres.
  final LexiqueNomsPropres nomsPropres;

  /// Titres divins (formes exactes).
  final Set<String> titresDivins;

  /// Noms communs qu'un trou peut cacher (D26, #229).
  final Set<String> nomsCommuns;

  /// Ceux de [nomsCommuns] marqués « * » : aussi verbe ou adjectif.
  final Set<String> nomsAmbigus;

  /// Nombres qu'un trou peut cacher (D26, #229).
  final Set<String> nombres;

  /// Formes validées des noms propres (hors `a_verifier`) : ratio
  /// d'éligibilité, masquables et pré-annotation.
  late final Set<String> formesNomsPropres = nomsPropres.formes.toSet();

  /// Formes candidates (y compris `a_verifier`) : seuils de motifs
  /// d'éligibilité et contrôles du lexique.
  late final Set<String> formesNomsPropresCandidats = nomsPropres
      .formesCandidats
      .toSet();

  /// Calcul des mots masquables pour les versets d'**un** livre (LUM-024).
  CalculMasquables masquables(List<(String, String)> versetsDuLivre) =>
      CalculMasquables(
        motsVides: motsVides,
        negations: negations,
        nomsPropres: formesNomsPropres,
        titresDivins: titresDivins,
        nomsCommuns: nomsCommuns,
        nomsAmbigus: nomsAmbigus,
        nombres: nombres,
        versetsDuLivre: versetsDuLivre,
      );
}

/// Résultat du palier A sur toute la Segond.
class PalierA {
  PalierA._({
    required this.versets,
    required this.lexiques,
    required this.statuts,
    required this.brute,
    required this.notoriete,
    required this.surchargesInconnues,
    required this.difficulte,
    required this.allocation,
  });

  /// Calcule le palier A à partir des fichiers de [data] (le dossier `data/`
  /// du dépôt).
  factory PalierA.calculer(String data) {
    final versets = lireVersetsCorpus(data);
    final lexiques = LexiquesPalierA.lire(data);
    final statuts = statutsEligibilite(data, [
      for (final v in versets) (v.id, v.texte),
    ], lexiques);
    final openbible = p.join(data, 'source', 'openbible');
    final brute = notorieteBrute(
      lireReferencesCroisees(
        File(p.join(openbible, 'cross_references.txt')).readAsLinesSync(),
      ),
      versetsSegond: statuts.keys.toSet(),
      correspondance: lireCorrespondance(
        File(p.join(openbible, 'correspondance_kjv.tsv')),
      ),
    );
    final notoriete = notorieteParLivre(brute.votes, [
      for (final v in versets)
        if (statuts[v.id]!.eligible) v.id,
    ]);
    final inconnues = appliquerSurcharges(
      notoriete,
      lireSurcharges(File(p.join(data, 'regles', 'notoriete_surcharges.yaml'))),
    );
    final difficulte = difficultes(notoriete, statuts);
    return PalierA._(
      versets: versets,
      lexiques: lexiques,
      statuts: statuts,
      brute: brute,
      notoriete: notoriete,
      surchargesInconnues: inconnues,
      difficulte: difficulte,
      allocation: allouerTout(difficulte),
    );
  }

  /// Tous les versets, dans l'ordre canonique.
  final List<VersetCorpus> versets;

  /// Lexiques utilisés.
  final LexiquesPalierA lexiques;

  /// Statut d'éligibilité de chaque verset (LUM-023).
  final Map<String, StatutEligibilite> statuts;

  /// Notoriété brute (LUM-025).
  final NotorieteBrute brute;

  /// Notoriété de chaque verset éligible, entre 0 et 1 (LUM-025).
  final Map<String, double> notoriete;

  /// Versets de `notoriete_surcharges.yaml` qui ne sont pas éligibles (doit
  /// rester vide).
  final List<String> surchargesInconnues;

  /// Difficulté de chaque verset éligible, entre 0 et 1 (LUM-026).
  final Map<String, double> difficulte;

  /// Niveaux de chaque livre (LUM-027).
  final Map<String, List<NiveauAlloue>> allocation;

  /// Mots masquables de chaque verset éligible du livre [livre] (LUM-024),
  /// la rareté étant mesurée dans ce livre.
  Map<String, List<MotMasquable>> masquables(String livre) {
    final duLivre = [
      for (final v in versets)
        if (v.id.startsWith('$livre.')) (v.id, v.texte),
    ];
    final calcul = lexiques.masquables(duLivre);
    return {
      for (final (id, texte) in duLivre)
        if (statuts[id]!.eligible) id: calcul.pour(texte),
    };
  }

  /// Réduit le palier aux versets de [livre] dont le chapitre est au plus
  /// [maxChapitre], et recalcule l'allocation sur ce sous-ensemble (LUM-041).
  PalierA reduire({required String livre, required int maxChapitre}) {
    final retenus = [
      for (final v in versets)
        if (v.id.startsWith('$livre.'))
          if (int.parse(v.id.split('.')[1]) <= maxChapitre) v,
    ];
    final ids = {for (final v in retenus) v.id};
    final difficulteReduite = {
      for (final MapEntry(:key, :value) in difficulte.entries)
        if (ids.contains(key)) key: value,
    };
    return PalierA._(
      versets: retenus,
      lexiques: lexiques,
      statuts: {for (final id in ids) id: statuts[id]!},
      brute: brute,
      notoriete: {
        for (final MapEntry(:key, :value) in notoriete.entries)
          if (ids.contains(key)) key: value,
      },
      surchargesInconnues: [
        for (final id in surchargesInconnues)
          if (ids.contains(id)) id,
      ],
      difficulte: difficulteReduite,
      allocation: allouerTout(difficulteReduite),
    );
  }
}
