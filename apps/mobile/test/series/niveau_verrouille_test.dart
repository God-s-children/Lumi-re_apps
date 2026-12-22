// PROG-05 : un niveau verrouillé ne s'ouvre pas, même demandé par son
// adresse (`/livre/Mark/niveau/2/serie`, tapée ou gardée en favori).
import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/providers/calcul.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/jeu.dart';
import 'package:lumiere/providers/routeur.dart';
import 'package:lumiere/series/session_serie.dart';
import 'package:sqlite3/sqlite3.dart';

import 'reponses.dart';

/// Marc 1 à 4, quatre niveaux : le mini-corpus du paquet `domain`.
class _Lecteur implements SqlReader {
  _Lecteur(this._db);

  final Database _db;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) async => [for (final r in _db.select(sql, arguments)) Map.of(r)];
}

void main() {
  late Database db;
  late InMemoryEventStore journal;
  late DataLayer donnees;
  late SeriesGenerator generateur;
  var n = 0;

  setUp(() {
    db = sqlite3.open(
      '../../packages/domain/test/fixtures/mini_corpus.sqlite',
      mode: OpenMode.readOnly,
    );
    journal = InMemoryEventStore();
    donnees = DataLayer(
      corpus: SqlCorpusRepository(_Lecteur(db), checksum: 'essai'),
      events: journal,
      series: InMemorySeriesStore(),
      storage: 'mémoire',
      close: () async {},
    );
    generateur = DiscoverySeriesGenerator(donnees.corpus);
  });
  tearDown(() => db.close());

  Future<SessionSerie?> ouvrir(int niveau) async => SessionSerie.ouvrir(
    donnees: donnees,
    generateur: generateur,
    validateur: LexicalAnswerValidator(
      ProperNameLexicon(await donnees.corpus.properNames()),
    ),
    idLivre: 'Mark',
    niveau: niveau,
    nouvelId: () => 'id-${n++}',
    maintenant: () => DateTime.utc(2026, 12, 22, 9).add(Duration(minutes: n)),
  );

  test('niveau verrouillé : pas de série, et rien au journal', () async {
    expect(await ouvrir(2), isNull);
    expect(await ouvrir(4), isNull);
    expect(await journal.all(), isEmpty);
  });

  test('deux séries validées au niveau 1 : le niveau 2 s\'ouvre, pas le '
      'niveau 3', () async {
    for (var i = 0; i < passedSeriesToUnlockNextLevel; i++) {
      final s = (await ouvrir(1))!;
      while (!s.finie) {
        await s.valider(bonneReponse(s.question));
        await s.suivante();
      }
    }
    expect(await ouvrir(3), isNull);
    expect((await ouvrir(2))?.serie.level, 2);
  });

  testWidgets('l\'écran dit comment ouvrir le niveau, et ramène au livre', (
    tester,
  ) async {
    final routeur = creerRouteur(adresseInitiale: '/livre/Mark/niveau/2/serie');
    addTearDown(routeur.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routeurProvider.overrideWithValue(routeur),
          executeurProvider.overrideWithValue(const ExecuteurDirect()),
          coucheDonneesProvider.overrideWith((ref) async => donnees),
          generateurProvider.overrideWithValue(generateur),
        ],
        child: const LumiereApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ce niveau est encore verrouillé. Validez 2 séries du niveau '
        'précédent pour l\'ouvrir.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Revenir au livre'));
    await tester.pumpAndSettle();
    expect(
      routeur.routerDelegate.currentConfiguration.uri.toString(),
      '/livre/Mark',
    );
  });
}
