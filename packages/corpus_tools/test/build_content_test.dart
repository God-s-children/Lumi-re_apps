// LUM-016 : contenu de corpus.sqlite et cohérence du manifeste.
import 'dart:convert';
import 'dart:io';

import 'package:corpus_tools/annotation/allocation.dart';
import 'package:corpus_tools/annotation/notoriete.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/corpus/construction.dart';
import 'package:corpus_tools/corpus/livres.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support/livres_provisoires.dart';

void main() {
  group('data/livres.yaml (format de LUM-014)', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('livres'));
    tearDown(() => tmp.deleteSync(recursive: true));

    File ecrire(String livres) => File(p.join(tmp.path, 'livres.yaml'))
      ..writeAsStringSync(
        'relecture: {relecteur: X, date: 2026-12-05}\n'
        'livres:\n$livres',
      );

    const marc =
        '  - id: Mark\n'
        '    nom_court: Marc\n'
        '    nom_long: Évangile selon Marc\n'
        "    forme_nominale: \"l'Évangile selon Marc\"\n"
        "    forme_genitive: \"de l'Évangile selon Marc\"\n"
        '    testament: NT\n'
        '    categorie: Évangiles\n'
        '    rang: 41\n';

    test('lit une entrée complète', () {
      final [livre] = lireLivres(ecrire(marc));
      expect(livre.id, 'Mark');
      expect(livre.formeGenitive, "de l'Évangile selon Marc");
      expect(livre.idCategorie, 'evangiles');
    });

    test('refuse un rang, une catégorie ou un testament faux', () {
      for (final (de, vers) in [
        ('rang: 41', 'rang: 42'),
        ('categorie: Évangiles', 'categorie: Évangile'),
        ('testament: NT', 'testament: AT'),
        ('nom_court: Marc', 'nom_court: ""'),
        ('id: Mark', 'id: Marc'),
      ]) {
        expect(
          () => lireLivres(ecrire(marc.replaceFirst(de, vers))),
          throwsFormatException,
          reason: vers,
        );
      }
      expect(() => lireLivres(ecrire(marc + marc)), throwsFormatException);
    });

    test('les 8 catégories, dans l’ordre', () {
      expect(
        [for (final c in categoriesLivres) c.id],
        [
          'pentateuque',
          'livres_historiques',
          'livres_poetiques',
          'prophetes',
          'evangiles',
          'actes',
          'epitres',
          'apocalypse',
        ],
      );
    });
  });

  group('corpus.sqlite', () {
    final data = p.join(trouverRacine(Directory.current).path, 'data');
    final palier = PalierA.calculer(data);
    final tmp = Directory.systemTemp.createTempSync('corpus');
    final fichier = File(p.join(tmp.path, 'corpus.sqlite'));
    final manifeste = construireCorpus(
      palier: palier,
      livres: livresProvisoires,
      versionCorpus: lireVersionCorpus(data),
      empreinte: empreinteSources(data),
      sortie: fichier,
      dossierAnnotations: Directory(p.join(data, 'annotations')),
      encouragements: const [
        EncouragementMessage(
          id: 'coverage_milestone_25_01',
          trigger: EncouragementTrigger.coverageMilestone,
          conditions: EncouragementConditions(milestone: 25),
          text: 'Vous avez étudié {pourcentage} % {livre.formeGenitive}.',
          reviewedBy: 'Djo145',
          reviewedOn: '2026-12-07',
          active: true,
        ),
        EncouragementMessage(
          id: 'brouillon_01',
          trigger: EncouragementTrigger.questionCorrect,
          text: 'Brouillon non relu.',
        ),
      ],
    );
    final db = sqlite3.open(fichier.path, mode: OpenMode.readOnly);
    tearDownAll(() {
      db.close();
      tmp.deleteSync(recursive: true);
    });

    test("banque d'encouragements : seuls les messages actifs (LUM-081)", () {
      expect(db.select('SELECT * FROM encouragements').map((r) => r.values), [
        [
          'coverage_milestone_25_01',
          'coverage_milestone',
          '{"milestone":25}',
          'Vous avez étudié {pourcentage} % {livre.formeGenitive}.',
        ],
      ]);
    });

    int nombre(String sql) => db.select(sql).single.values.single! as int;
    final eligibles = palier.statuts.values.where((s) => s.eligible).length;

    test('nombres attendus', () {
      expect(nombre('SELECT COUNT(*) FROM testaments'), 2);
      expect(nombre('SELECT COUNT(*) FROM categories'), 8);
      expect(nombre('SELECT COUNT(*) FROM books'), 66);
      expect(nombre('SELECT COUNT(*) FROM chapters'), 1189);
      expect(nombre('SELECT COUNT(*) FROM verses'), palier.versets.length);
      expect(
        nombre('SELECT COUNT(*) FROM verse_annotations'),
        palier.versets.length,
      );
      expect(
        nombre('SELECT COUNT(*) FROM verse_annotations WHERE eligible = 1'),
        eligibles,
      );
      expect(
        nombre(
          'SELECT COUNT(*) FROM verse_annotations WHERE level IS NOT NULL',
        ),
        eligibles,
      );
      expect(nombre('SELECT SUM(nb_versets) FROM level_allocation'), eligibles);
      expect(
        nombre('SELECT SUM(nb_niveaux) FROM books'),
        nombre('SELECT COUNT(*) FROM level_allocation'),
      );
      expect(nombre('SELECT COUNT(*) FROM proper_names'), greaterThan(3000));
    });

    test('Marc entièrement présent', () {
      final marc = palier.versets.where((v) => v.id.startsWith('Mark.'));
      expect(
        nombre("SELECT COUNT(*) FROM verses WHERE book_id = 'Mark'"),
        marc.length,
      );
      expect(nombre("SELECT nb_chapitres FROM books WHERE id = 'Mark'"), 16);
      expect(nombre("SELECT nb_niveaux FROM books WHERE id = 'Mark'"), 10);
      final v = db.select("SELECT * FROM verses WHERE id = 'Mark.4.39'").single;
      expect(v['ord'], 41004039);
      expect(
        v['text'],
        palier.versets.firstWhere((x) => x.id == v['id']).texte,
      );
    });

    test('maskable_json : le premier mot de Marc 4:39 est « réveillé »', () {
      final ligne = db
          .select(
            'SELECT v.text, a.maskable_json FROM verses v '
            "JOIN verse_annotations a ON a.verse_id = v.id WHERE v.id = 'Mark.4.39'",
          )
          .single;
      final mots = jsonDecode(ligne['maskable_json'] as String) as List;
      final premier = mots.first as Map<String, Object?>;
      expect(premier.keys, ['d', 'f', 'c', 's']);
      final texte = ligne['text'] as String;
      expect(
        texte.substring(premier['d']! as int, (premier['f']! as int) + 1),
        'réveillé',
      );
    });

    test('notoriété, difficulté et niveau entre leurs bornes', () {
      expect(
        nombre(
          'SELECT COUNT(*) FROM verse_annotations WHERE notoriety < 0 '
          'OR notoriety > 1 OR difficulty < 0 OR difficulty > 1 '
          'OR level < 1 OR level > 10',
        ),
        0,
      );
      expect(
        nombre(
          'SELECT COUNT(*) FROM verse_annotations '
          "WHERE eligible = 1 AND maskable_json = '[]'",
        ),
        0,
      );
    });

    test('aucune clé étrangère violée', () {
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
    });

    test('meta et manifeste cohérents avec le contenu', () {
      final meta = {
        for (final r in db.select('SELECT key, value FROM meta'))
          r['key'] as String: r['value'] as String,
      };
      expect(meta['corpus_version'], lireVersionCorpus(data));
      expect(meta['allocation_version'], '$versionAllocation');
      expect(meta['attribution_openbible'], attributionOpenBible);
      expect(meta['source_sha256'], empreinteSources(data));

      final octets = fichier.readAsBytesSync();
      expect(manifeste.sha256, sha256.convert(octets).toString());
      expect(manifeste.taille, octets.length);
      expect(manifeste.livres, 66);
      expect(manifeste.versets, nombre('SELECT COUNT(*) FROM verses'));
      expect(manifeste.eligibles, eligibles);
      expect(manifeste.versionAllocation, versionAllocation);
    });

    test('taille sous 25 Mo', () {
      expect(fichier.lengthSync(), lessThan(tailleMaxCorpus));
    });

    test('palier B de Marc : mentions et événements validés', () {
      expect(nombre("SELECT palier_b FROM books WHERE id = 'Mark'"), 1);
      expect(nombre('SELECT COUNT(*) FROM entities'), greaterThan(50));
      expect(
        nombre(
          "SELECT COUNT(*) FROM mentions m "
          "JOIN verses v ON v.id = m.verse_id WHERE v.book_id = 'Mark'",
        ),
        greaterThan(500),
      );
      expect(
        nombre("SELECT COUNT(*) FROM events WHERE book_id = 'Mark'"),
        greaterThan(50),
      );
      // Locuteurs relus (LUM-034) : en base, sauf ceux qui sont exclus du
      // patron QUI.
      expect(
        nombre(
          "SELECT COUNT(*) FROM speakers s "
          "JOIN verses v ON v.id = s.verse_id WHERE v.book_id = 'Mark'",
        ),
        greaterThan(300),
      );
      final parole = db
          .select(
            'SELECT s.*, v.text FROM speakers s '
            "JOIN verses v ON v.id = s.verse_id WHERE s.verse_id = 'Mark.6.24'",
          )
          .single;
      expect(parole.values, contains('PERS:herodias'));
      expect(parole['text'], contains('La tête de Jean-Baptiste.'));
      // Péricopes relues (LUM-036) : 90 épisodes, et les versets sensibles.
      expect(
        nombre("SELECT COUNT(*) FROM pericopes WHERE book_id = 'Mark'"),
        90,
      );
      expect(
        nombre(
          'SELECT COUNT(*) FROM verse_annotations a '
          "JOIN verses v ON v.id = a.verse_id WHERE v.book_id = 'Mark' "
          'AND a.sensitive = 1',
        ),
        31,
      );
      final m = db
          .select(
            "SELECT m.forme, m.debut, m.fin, v.text FROM mentions m "
            "JOIN verses v ON v.id = m.verse_id "
            "WHERE m.verse_id = 'Mark.1.1' AND m.forme = 'Jésus-Christ' "
            'LIMIT 1',
          )
          .single;
      final texte = m['text'] as String;
      expect(
        texte.substring(m['debut']! as int, (m['fin']! as int) + 1),
        m['forme'],
      );
    });

    test('les 65 autres livres ont un palier B tiré du texte', () {
      expect(nombre('SELECT COUNT(*) FROM books WHERE palier_b = 1'), 66);
      expect(
        nombre("SELECT COUNT(*) FROM pericopes WHERE book_id = 'Luke'"),
        greaterThan(20),
      );
      expect(
        nombre(
          "SELECT COUNT(*) FROM speakers s JOIN verses v ON v.id = s.verse_id "
          "WHERE v.book_id = 'Luke'",
        ),
        greaterThan(20),
      );
      expect(
        nombre(
          'SELECT COUNT(*) FROM speakers s JOIN verses v ON v.id = s.verse_id '
          "WHERE v.book_id = 'Luke' AND (s.debut < 0 OR s.fin < s.debut "
          'OR s.fin >= LENGTH(v.text))',
        ),
        0,
      );
      expect(
        nombre("SELECT COUNT(*) FROM events WHERE book_id = 'Gen'"),
        greaterThan(20),
      );
      expect(
        nombre("SELECT COUNT(*) FROM pericopes WHERE book_id = 'Mark'"),
        90,
      );
      expect(nombre("SELECT COUNT(*) FROM verses WHERE text_norm != ''"), 0);
    });
  });
}
