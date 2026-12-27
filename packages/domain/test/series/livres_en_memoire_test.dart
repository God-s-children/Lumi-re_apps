// LUM-053 : le générateur garde les derniers livres lus.
@TestOn('vm')
library;

import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:domain/generator/verse_ref.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/sqlite3_reader.dart';
import 'discovery_fixture.dart';

/// Compte les requêtes, et échoue sur demande.
class _Lecteur extends Sqlite3Reader {
  _Lecteur(super.db);

  int requetes = 0;
  bool enPanne = false;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) {
    requetes++;
    if (enPanne && sql.contains('verse_annotations WHERE verse_id')) {
      throw StateError('panne');
    }
    return super.select(sql, arguments);
  }
}

void main() {
  SeriesRequest demande(int index) => SeriesRequest(
    seriesId: 's$index',
    profileId: 'p',
    bookId: 'Mark',
    level: 1,
    kind: SeriesKind.discovery,
    index: index,
  );

  late Database db;
  late _Lecteur lecteur;
  setUp(() {
    db = sqlite3.open(
      'test/fixtures/mini_corpus.sqlite',
      mode: OpenMode.readOnly,
    );
    lecteur = _Lecteur(db);
  });
  tearDown(() => db.close());

  test('la deuxième série ne relit pas le livre', () async {
    final gen = DiscoverySeriesGenerator(SqlCorpusRepository(lecteur));
    expect(await gen.buildSeries(demande(0)), isNotNull);
    final premiere = lecteur.requetes;
    expect(await gen.buildSeries(demande(1)), isNotNull);
    expect(lecteur.requetes - premiere, lessThan(5));
    expect(premiere, greaterThan(50));
  });

  test('une série ne dépend pas de celles construites avant', () async {
    final corpus = discoveryCorpus(
      gridRow: 5,
      verseCount: 40,
      hasTierB: true,
      chapterCount: 6,
    );
    final garde = DiscoverySeriesGenerator(corpus);
    for (var i = 0; i < 12; i++) {
      final r = discoveryRequest(bookId: 'Demo', index: i);
      final neuf = await DiscoverySeriesGenerator(corpus).buildSeries(r);
      expect(neuf, isNotNull);
      expect(jsonEncode(await garde.buildSeries(r)), jsonEncode(neuf));
    }
  });

  test('un échec de lecture n’est pas gardé', () async {
    final gen = DiscoverySeriesGenerator(SqlCorpusRepository(lecteur));
    lecteur.enPanne = true;
    await expectLater(gen.buildSeries(demande(0)), throwsStateError);
    lecteur.enPanne = false;
    expect(await gen.buildSeries(demande(0)), isNotNull);
  });

  test('SamePericope : même épisode, à cheval sur deux chapitres', () {
    Pericope episode(String id, String premier, String dernier) => Pericope(
      id: id,
      bookId: 'Gen',
      title: id,
      firstVerseId: premier,
      lastVerseId: dernier,
    );
    final episodes = [
      episode('a', 'Gen.1.1', 'Gen.2.3'),
      episode('b', 'Gen.2.4', 'Gen.2.25'),
    ];
    final meme = SamePericope('Gen.1.31', episodes);
    expect(meme.contains('Gen.2.3'), isTrue);
    expect(meme.contains('Gen.2.3'), isTrue);
    expect(meme.contains('Gen.2.4'), isFalse);
    expect(meme.contains('Exod.1.31'), isFalse);
    expect(meme.contains('mal formé'), isFalse);
    expect(SamePericope('Gen.3.1', episodes).contains('Gen.3.1'), isFalse);
  });
}
