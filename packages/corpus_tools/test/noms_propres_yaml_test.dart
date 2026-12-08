// LUM-022 : lexique des noms propres et des titres divins.
import 'dart:io';

import 'package:corpus_tools/annotation/noms_propres.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final racine = trouverRacine(Directory.current);
  final dossier = p.join(racine.path, 'data', 'lexiques');
  final lexique = LexiqueNomsPropres.lire(
    File(p.join(dossier, 'noms_propres.yaml')),
  );
  final titres = File(p.join(dossier, 'titres_divins.txt'))
      .readAsLinesSync()
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  final fichiers = Directory(
    p.join(racine.path, 'data', 'source', 'fraLSG', 'usfm'),
  ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm'));
  final versets = [
    for (final f in fichiers)
      for (final v in lireFichierUsfm(f)) (idDepuisRawVerse(v), v.texte),
  ];
  final mots = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);
  final formesDuCorpus = {
    for (final (_, texte) in versets)
      for (final m in mots.allMatches(texte)) m.group(0)!,
  };

  test('schéma valide : types connus, livres relus indiqués', () {
    expect(lexique.livres, contains('Mark'));
    expect(lexique.noms, isNotEmpty);
    for (final n in lexique.noms) {
      expect(typesNomsPropres, contains(n.type), reason: n.canonique);
    }
  });

  test('aucune forme en double', () {
    final toutes = [
      ...lexique.formes,
      ...titres,
      ...lexique.rejetes,
      ...lexique.aTrancher,
    ];
    final doublons = [
      for (final f in toutes.toSet())
        if (toutes.where((x) => x == f).length > 1) f,
    ];
    expect(doublons, isEmpty);
  });

  test('chaque forme et chaque titre divin apparaît dans le corpus', () {
    for (final forme in [...lexique.formes, ...titres]) {
      expect(formesDuCorpus, contains(forme), reason: forme);
    }
  });

  test('chaque candidat des livres relus est classé', () {
    final livres = lexique.livres.toSet();
    final candidats = extraireCandidats(
      versets.where((v) => livres.contains(v.$1.split('.').first)),
    );
    // formesCandidats : inclut a_verifier (premier jet pas encore relu).
    final classes = {
      ...lexique.formesCandidats,
      ...titres,
      ...lexique.rejetes,
      ...lexique.aTrancher,
    };
    final oublies = [
      for (final c in candidats)
        if (!classes.contains(c.forme)) c.forme,
    ];
    expect(oublies, isEmpty, reason: 'candidats non classés : $oublies');
  });

  test('Marc est validé à 100 %, avec relecteur et date (J1)', () {
    final (relecteur, date) = lexique.valides['Mark']!;
    expect(relecteur, isNotEmpty);
    expect(date, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
  });

  test('livres validés : plus rien à trancher ni à vérifier', () {
    final aVerifier = {for (final n in lexique.aVerifier) ...n.formes};
    final aTrancher = lexique.aTrancher.toSet();
    for (final livre in lexique.valides.keys) {
      final candidats = extraireCandidats(
        versets.where((v) => v.$1.split('.').first == livre),
      );
      // Les candidats, mais aussi toute forme du lexique présente dans le
      // texte du livre, même en début de phrase (« Allez », « Rabbi »…).
      final formesDuLivre = {
        for (final c in candidats) c.forme,
        for (final (id, texte) in versets)
          if (id.split('.').first == livre)
            for (final m in mots.allMatches(texte)) m.group(0)!,
      };
      for (final forme in formesDuLivre) {
        expect(aVerifier, isNot(contains(forme)), reason: '$livre : $forme');
      }
      // Les cas à trancher : seulement les vrais candidats (« On » en début
      // de phrase est le pronom, pas la ville d'On).
      for (final c in candidats) {
        expect(
          aTrancher,
          isNot(contains(c.forme)),
          reason: '$livre : ${c.forme}',
        );
      }
    }
  });

  test('le premier jet couvre les 66 livres', () {
    expect(lexique.livres, hasLength(66));
  });

  test(
    'relecture signée : nom, date, plus rien à trancher ni à vérifier',
    () {
      expect(lexique.aTrancher, isEmpty);
      expect(lexique.aVerifier.map((n) => n.canonique), isEmpty);
      expect(lexique.valide, isTrue);
    },
    skip: lexique.relecteur.isEmpty
        ? 'premier jet : relecture pas encore signée'
        : false,
  );
}
