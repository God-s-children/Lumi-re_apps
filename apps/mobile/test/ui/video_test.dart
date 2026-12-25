// Les résumés animés de BibleProject : chaque livre a le sien, chaque
// chapitre mène à la bonne vidéo, et rien ne part vers YouTube avant qu'on
// touche « Regarder ».
import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/livres_provisoires.dart';
import 'package:lumiere/video/videos_bible.dart';
import 'package:material_ui/material_ui.dart';

import 'bible_support.dart';

void main() {
  late CorpusRepository corpus;
  setUpAll(() async => corpus = await corpusDeLecture());

  test('chaque chapitre des 66 livres a une vidéo, et une seule', () async {
    expect(videosDesLivres.keys, nomsCourtsProvisoires.keys);
    for (final livre in await corpus.books()) {
      for (var n = 1; n <= livre.chapterCount; n++) {
        expect(
          videosDesLivres[livre.id]!.where((v) => v.raconte(n)),
          hasLength(1),
          reason: '${livre.id} $n',
        );
      }
    }
  });

  testWidgets('la vidéo du chapitre lu, citée, ouverte seulement au toucher', (
    tester,
  ) async {
    final appels = <MethodCall>[];
    const canal = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (
      appel,
    ) async {
      appels.add(appel);
      return true;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        canal,
        null,
      ),
    );
    await ouvrirBible(tester, corpus, '/bible/Rev/22');
    await tester.tap(find.byTooltip('Voir la vidéo'));
    await tester.pumpAndSettle();
    expect(find.text('Apocalypse 12–22'), findsOneWidget);
    expect(find.textContaining('créé par BibleProject'), findsOneWidget);
    expect(find.text('www.bibleproject.com'), findsOneWidget);
    expect(appels, isEmpty);

    await tester.tap(find.text('Chapitres 1 à 11'));
    await tester.pump();
    expect(find.text('Apocalypse 1–11'), findsOneWidget);
    await tester.tap(find.text('Regarder'));
    await tester.pumpAndSettle();
    expect('${appels.map((a) => a.arguments)}', contains('v=cAOAPSfpbR4'));

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Regarder'), findsNothing);
  });

  for (final (largeur, echelle) in [(360.0, 2.0), (1440.0, 1.0)]) {
    testWidgets('table des livres à $largeur px, texte × $echelle : les trois '
        'vidéos, sans débordement', (tester) async {
      fenetre(tester, largeur, 5000);
      tester.platformDispatcher.textScaleFactorTestValue = echelle;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await ouvrirBible(tester, corpus, '/bible');
      expect(find.text('La Bible en vidéo'), findsOneWidget);
      expect(find.text('L\'Ancien Testament en vidéo'), findsOneWidget);
      await tester.tap(find.text('La Bible en vidéo'));
      await tester.pumpAndSettle();
      expect(find.text('L\'histoire de la Bible'), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
    });
  }
}
