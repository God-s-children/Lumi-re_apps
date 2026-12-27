// LUM-110 : un verset qui convient à deux titres ne sert jamais à « De quel
// épisode ? », mais garde les autres questions.
library;

import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../series/discovery_fixture.dart';

void main() {
  Future<List<Question>> questions(
    bool Function(String verseId)? excluded,
  ) async {
    final result = <Question>[];
    for (final row in [3, 7]) {
      final gen = DiscoverySeriesGenerator(
        discoveryCorpus(
          gridRow: row,
          verseCount: 24,
          excludedFromEpisode: excluded,
        ),
      );
      for (var i = 0; i < 100; i++) {
        final s = await gen.buildSeries(
          discoveryRequest(bookId: 'Demo', index: i),
        );
        result.addAll(s?.questions ?? const []);
      }
    }
    return result;
  }

  Set<String> supports(List<Question> qs, {required bool episode}) => {
    for (final q in qs)
      if ((q.patternId == PatternId.episode) == episode) ...q.supportVerseIds,
  };

  // Le chapitre 1 est écarté.
  bool chapitre1(String id) => id.startsWith('Demo.1.');

  test('sans exclusion, le chapitre 1 sert à « De quel épisode ? »', () async {
    final qs = await questions(null);
    expect(supports(qs, episode: true).any(chapitre1), isTrue);
  });

  test('un verset écarté n’y sert plus, les autres si', () async {
    final qs = await questions(chapitre1);
    final episodes = supports(qs, episode: true);
    expect(episodes, isNotEmpty);
    expect(episodes.any(chapitre1), isFalse);
    expect(supports(qs, episode: false).any(chapitre1), isTrue);
  });

  test('tout est écarté : la série se fait sans ce type de question', () async {
    final qs = await questions((_) => true);
    expect(qs, isNotEmpty);
    expect(supports(qs, episode: true), isEmpty);
  });
}
