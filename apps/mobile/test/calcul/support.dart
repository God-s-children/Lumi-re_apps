// Outils des tests de LUM-093 : la vraie couche de données sur le corpus
// embarqué, un corpus qui compte ses lectures, des demandes de série.
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/data/open_data_layer_native.dart';

/// Les assets du projet, lus sur le disque.
class AssetsDuDisque extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

/// La couche de données de l'application (Drift, SQLite natif) sur le
/// corpus embarqué, dans un dossier temporaire fermé à la fin du test.
Future<DataLayer> ouvrirDonnees() async {
  // Plusieurs couches de données dans un même test : c'est voulu.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final dossier = Directory.systemTemp.createTempSync('lumiere-calcul');
  final donnees = await openDataLayer(
    directory: dossier,
    bundle: AssetsDuDisque(),
  );
  addTearDown(() async {
    await donnees.close();
    dossier.deleteSync(recursive: true);
  });
  return donnees;
}

/// Le vrai générateur (LUM-050, LUM-051). Fonction de premier niveau : elle
/// part dans un autre isolat.
SeriesGenerator vraiGenerateur(
  CorpusRepository corpus,
  Future<void> Function()? pause,
) => DiscoverySeriesGenerator(corpus, pause: pause);

SeriesRequest decouverte(int index, {int niveau = 1}) => SeriesRequest(
  seriesId: 'serie-$niveau-$index',
  profileId: 'profil',
  bookId: 'Mark',
  level: niveau,
  kind: SeriesKind.discovery,
  index: index,
);

/// Un corpus qui compte les lectures qu'on lui demande.
class CorpusCompte implements CorpusRepository {
  CorpusCompte(this._c);

  final CorpusRepository _c;
  int lectures = 0;

  /// Si vrai, la prochaine lecture échoue (une fois).
  bool panne = false;

  Future<T> _lire<T>(Future<T> Function() lecture) {
    lectures++;
    if (panne) {
      panne = false;
      throw StateError('lecture impossible');
    }
    return lecture();
  }

  @override
  Future<CorpusManifest> manifest() => _lire(_c.manifest);
  @override
  Future<List<Category>> categories() => _lire(_c.categories);
  @override
  Future<List<Book>> books() => _lire(_c.books);
  @override
  Future<Book?> book(String bookId) => _lire(() => _c.book(bookId));
  @override
  Future<List<Chapter>> chapters(String bookId) =>
      _lire(() => _c.chapters(bookId));
  @override
  Future<Verse?> verse(String verseId) => _lire(() => _c.verse(verseId));
  @override
  Future<List<Verse>> verses(List<String> verseIds) =>
      _lire(() => _c.verses(verseIds));
  @override
  Future<List<Verse>> chapterVerses(String bookId, int chapter) =>
      _lire(() => _c.chapterVerses(bookId, chapter));
  @override
  Future<VerseAnnotation?> annotation(String verseId) =>
      _lire(() => _c.annotation(verseId));
  @override
  Future<List<VerseAnnotation>> levelAnnotations(String bookId, int level) =>
      _lire(() => _c.levelAnnotations(bookId, level));
  @override
  Future<List<LevelAllocation>> levelAllocations(String bookId) =>
      _lire(() => _c.levelAllocations(bookId));
  @override
  Future<List<ProperName>> properNames() => _lire(_c.properNames);
  @override
  Future<List<Entity>> entities(String bookId) =>
      _lire(() => _c.entities(bookId));
  @override
  Future<List<Mention>> mentions(String bookId) =>
      _lire(() => _c.mentions(bookId));
  @override
  Future<List<SpeakerAnnotation>> speakers(String bookId) =>
      _lire(() => _c.speakers(bookId));
  @override
  Future<List<StoryEvent>> storyEvents(String bookId) =>
      _lire(() => _c.storyEvents(bookId));
  @override
  Future<List<Pericope>> pericopes(String bookId) =>
      _lire(() => _c.pericopes(bookId));
  @override
  Future<List<EncouragementMessage>> encouragements() =>
      _lire(_c.encouragements);
  @override
  Future<List<PreparedQuestion>> preparedQuestions(String bookId) =>
      _lire(() => _c.preparedQuestions(bookId));
}
