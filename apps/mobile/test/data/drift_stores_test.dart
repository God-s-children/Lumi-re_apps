// LUM-091 : le journal et les séries sur Drift ; même comportement que les
// doublures en mémoire de LUM-070 et LUM-074, et persistance sur disque.
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/drift_stores.dart';
import 'package:lumiere/data/user_database.dart';
import 'package:path/path.dart' as p;

DateTime at(int minute) => DateTime.utc(2026, 12, 9, 10, minute);

JournalEvent reponse(
  String id,
  String verset,
  int minute, {
  String livre = 'Mark',
}) => JournalEvent.answer(
  eventId: id,
  profileId: 'profil-1',
  deviceId: 'appareil-1',
  occurredAt: at(minute),
  corpusVersion: 'v1',
  generatorVersion: 'fake-1',
  seriesId: 's1',
  seriesKind: SeriesKind.discovery,
  bookId: livre,
  level: 1,
  fingerprint: 'f-$id',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: [verset],
  status: AnswerStatus.correct,
);

void main() {
  // Plusieurs bases ouvertes dans un même test : c'est voulu.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late UserDatabase db;
  late DriftEventStore journal;
  setUp(() {
    db = UserDatabase(NativeDatabase.memory());
    journal = DriftEventStore(db);
  });
  tearDown(() => db.close());

  test('ajouter deux fois le même événement ne crée pas de doublon', () async {
    final e = reponse('a', 'Mark.1.1', 1);
    expect(await journal.append(e), isTrue);
    expect(await journal.append(e), isFalse);
    expect(await journal.all(), [e]);
  });

  test('appendAll : idempotent, union des journaux', () async {
    final a = reponse('a', 'Mark.1.1', 1);
    final b = reponse('b', 'Mark.1.2', 2);
    expect(await journal.appendAll([a, a, b]), 2);
    expect(await journal.appendAll([a, b]), 0);
    expect(await journal.all(), [a, b]);
  });

  test('ordre de lecture : date puis identifiant, quel que soit l\'ordre '
      'd\'arrivée', () async {
    final tard = reponse('z', 'Mark.1.3', 9);
    final tot = reponse('m', 'Mark.1.1', 1);
    final memeMinute = reponse('a', 'Mark.1.2', 9);
    await journal.appendAll([tard, tot, memeMinute]);
    expect((await journal.all()).map((e) => e.eventId), ['m', 'a', 'z']);
  });

  test('byBook : seulement les événements du livre', () async {
    await journal.appendAll([
      reponse('a', 'Mark.1.1', 1),
      reponse('b', 'Gen.1.1', 2, livre: 'Gen'),
    ]);
    expect((await journal.byBook('Gen')).single.eventId, 'b');
    expect(await journal.byBook('Luke'), isEmpty);
  });

  test('tous les types d\'événements font l\'aller-retour', () async {
    final serie = (await const FakeSeriesGenerator().buildSeries(
      const SeriesRequest(
        seriesId: 's1',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 0,
      ),
    ))!;
    EventStamp stamp(String id, int minute) => (
      eventId: id,
      profileId: 'profil-1',
      deviceId: 'appareil-1',
      occurredAt: at(minute),
      corpusVersion: 'v1',
      generatorVersion: 'fake-1',
    );
    final evenements = <JournalEvent>[
      seriesStarted(serie, stamp('e1', 1)),
      reponse('e2', 'Mark.4.40', 2),
      seriesAbandoned(serie, stamp('e3', 3)),
      bookReset('Mark', stamp('e4', 4)),
      JournalEvent.milestone(
        eventId: 'e5',
        profileId: 'profil-1',
        deviceId: 'appareil-1',
        occurredAt: at(5),
        corpusVersion: 'v1',
        generatorVersion: 'fake-1',
        bookId: 'Mark',
        threshold: 10,
      ),
      JournalEvent.encouragementShown(
        eventId: 'e6',
        profileId: 'profil-1',
        deviceId: 'appareil-1',
        occurredAt: at(6),
        corpusVersion: 'v1',
        generatorVersion: 'fake-1',
        messageId: 'm',
        trigger: EncouragementTrigger.questionCorrect,
      ),
    ];
    await journal.appendAll(evenements);
    expect(await journal.all(), evenements);
    expect(await journal.byBook('Mark'), hasLength(5));
  });

  test('les séries sont gardées entières (LUM-074)', () async {
    final series = DriftSeriesStore(db);
    final serie = (await const FakeSeriesGenerator().buildSeries(
      const SeriesRequest(
        seriesId: 's1',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 0,
      ),
    ))!;
    await series.save(serie);
    expect(await series.load('s1'), serie);
    await series.save(serie.copyWith(state: SeriesState.abandoned));
    expect((await series.load('s1'))!.state, SeriesState.abandoned);
    expect(await series.load('inconnue'), isNull);
  });

  test('purgeFinished efface les séries terminées (PERF-02)', () async {
    final series = DriftSeriesStore(db);
    final ouverte = (await const FakeSeriesGenerator().buildSeries(
      const SeriesRequest(
        seriesId: 'ouverte',
        profileId: 'profil-1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 0,
      ),
    ))!;
    final finie = ouverte.copyWith(
      id: 'finie',
      index: 1,
      state: SeriesState.passed,
    );
    await series.save(ouverte);
    await series.save(finie);
    expect(await series.purgeFinished(), 1);
    expect(await series.load('ouverte'), ouverte);
    expect(await series.load('finie'), isNull);
    await series.delete('ouverte');
    expect(await series.load('ouverte'), isNull);
  });

  test('le journal survit à la fermeture de l\'application', () async {
    final dossier = Directory.systemTemp.createTempSync('lumiere');
    addTearDown(() => dossier.deleteSync(recursive: true));
    final fichier = File(p.join(dossier.path, 'user.sqlite'));
    final premiere = UserDatabase(NativeDatabase(fichier));
    await DriftEventStore(premiere).append(reponse('a', 'Mark.1.1', 1));
    await premiere.close();
    final seconde = UserDatabase(NativeDatabase(fichier));
    addTearDown(seconde.close);
    expect((await DriftEventStore(seconde).all()).single.eventId, 'a');
  });

  group(
    'DriftSqlReader : une seule lecture, valeurs en paramètres (SQL-03)',
    () {
      void refuse(String sql, [List<Object?> arguments = const []]) => expect(
        () => checkReadOnlySql(sql, arguments),
        throwsArgumentError,
        reason: sql,
      );

      test('les lectures du dépôt passent', () {
        checkReadOnlySql('SELECT * FROM books ORDER BY rang', const []);
        checkReadOnlySql('SELECT * FROM books WHERE id = ?', const ['Mark']);
        checkReadOnlySql('select * from verses where id in (?, ?)', const [
          'a',
          'b',
        ]);
        checkReadOnlySql('WITH t AS (SELECT 1) SELECT * FROM t', const []);
      });

      test('une écriture est refusée', () {
        refuse('DELETE FROM verses');
        refuse('UPDATE meta SET value = ?', ['x']);
        refuse('PRAGMA query_only = OFF');
        refuse('ATTACH DATABASE ? AS autre', ['x']);
      });

      test('une seconde instruction est refusée', () {
        refuse('SELECT * FROM books; DROP TABLE verses');
      });

      test('une valeur collée dans le texte est refusée', () {
        // Ce que donnerait une saisie concaténée au lieu d'un paramètre.
        refuse("SELECT * FROM books WHERE id = 'Mark'");
        refuse("SELECT * FROM books WHERE id = '' OR 1=1 --'");
        refuse('SELECT * FROM books /* tout */');
      });

      test('autant de ? que de paramètres', () {
        refuse('SELECT * FROM books WHERE id = ?');
        refuse('SELECT * FROM books', ['Mark']);
      });

      test('le lecteur applique le contrôle avant d\'interroger la base', () {
        final lecteur = DriftSqlReader(db);
        expect(lecteur.select('DELETE FROM events'), throwsArgumentError);
      });
    },
  );
}
