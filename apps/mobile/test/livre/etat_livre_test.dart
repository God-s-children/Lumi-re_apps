// LUM-096, critère : l'écran livre est conforme aux règles de LUM-072.
// L'état affiché vient du journal : niveaux, série en cours, dernière
// série, séries validées, versets à revoir.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/livre/etat_livre.dart';

/// Un livre de 3 niveaux de 20 versets (`Mark.<niveau>.<n>`), ligne de
/// grille = niveau (seuil de 60 %).
final BookFacts faits = BookFacts(
  bookId: 'Mark',
  levelCount: 3,
  gridRowByLevel: const {1: 1, 2: 2, 3: 3},
  eligibleVerseIdsByLevel: {
    for (var l = 1; l <= 3; l++)
      l: [for (var v = 1; v <= 20; v++) 'Mark.$l.$v'],
  },
);

final DateTime jour0 = DateTime.utc(2027);

class Journal {
  final List<JournalEvent> evenements = [];
  int _n = 0;

  String _id() => 'evt-${(_n++).toString().padLeft(5, '0')}';

  void serie(
    String id,
    SeriesEventType type, {
    int niveau = 1,
    int rang = 0,
    int? questions,
    int jour = 0,
  }) => evenements.add(
    JournalEvent.series(
      eventId: _id(),
      profileId: 'p',
      deviceId: 'a',
      occurredAt: jour0.add(Duration(days: jour, minutes: _n)),
      corpusVersion: 'test',
      generatorVersion: 'test',
      seriesId: id,
      seriesEventType: type,
      bookId: 'Mark',
      level: niveau,
      seriesKind: SeriesKind.discovery,
      seriesIndex: rang,
      seed: type == SeriesEventType.started ? 1 : null,
      questionCount: questions,
    ),
  );

  void reponse(
    String id,
    String verset, {
    bool juste = true,
    int niveau = 1,
    int jour = 0,
  }) => evenements.add(
    JournalEvent.answer(
      eventId: _id(),
      profileId: 'p',
      deviceId: 'a',
      occurredAt: jour0.add(Duration(days: jour, minutes: _n)),
      corpusVersion: 'test',
      generatorVersion: 'test',
      seriesId: id,
      seriesKind: SeriesKind.discovery,
      bookId: 'Mark',
      level: niveau,
      fingerprint: 'f-$verset',
      patternId: PatternId.fillBlankChoice,
      supportVerseIds: [verset],
      status: juste ? AnswerStatus.correct : AnswerStatus.incorrect,
    ),
  );

  /// Une série de 10 questions sur `Mark.<niveau>.<de…>`, [justes] justes ;
  /// [repondues] réponses données ; terminée si toutes le sont.
  void jouer(
    String id, {
    required int justes,
    int niveau = 1,
    int rang = 0,
    int de = 1,
    int repondues = 10,
    SeriesEventType? fin,
  }) {
    serie(
      id,
      SeriesEventType.started,
      niveau: niveau,
      rang: rang,
      questions: 10,
    );
    for (var q = 0; q < repondues; q++) {
      reponse(id, 'Mark.$niveau.${de + q}', juste: q < justes, niveau: niveau);
    }
    final issue = fin ?? (repondues == 10 ? SeriesEventType.completed : null);
    if (issue != null) serie(id, issue, niveau: niveau, rang: rang);
  }
}

EtatLivre calculer(Journal j, {int jours = 0}) => etatLivre(
  faits: faits,
  journal: j.evenements,
  maintenant: jour0.add(Duration(days: jours, hours: 12)),
);

void main() {
  late Journal j;
  setUp(() => j = Journal());

  test('livre jamais ouvert : niveau 1 ouvert, les autres verrouillés', () {
    final e = calculer(j);
    expect(e.pourcentage, 0);
    expect(e.versetsVus, 0);
    expect(e.versetsEligibles, 60);
    expect(
      [for (final n in e.niveaux) n.etat],
      [LevelState.open, LevelState.locked, LevelState.locked],
    );
    expect(e.niveaux[0].peutCommencer, isTrue);
    expect(e.niveaux[1].peutCommencer, isFalse);
    expect(e.niveaux[0].enCours, isNull);
    expect(e.niveaux[0].derniere, isNull);
    expect(e.revisionProposee, isFalse);
  });

  test('série commencée : en cours, à continuer, pas de nouvelle série', () {
    j.jouer('a', justes: 3, repondues: 3);
    final n = calculer(j).niveaux[0];
    expect(n.etat, LevelState.inProgress);
    expect(n.enCours?.repondues, 3);
    expect(n.enCours?.total, 10);
    // PROG-06 : une seule série de découverte à la fois par niveau.
    expect(n.peutCommencer, isFalse);
  });

  test('une série validée ouvre le niveau suivant', () {
    j.jouer('a', justes: 8);
    final e = calculer(j);
    final n = e.niveaux[0];
    expect(n.derniere?.score, 8);
    expect(n.derniere?.total, 10);
    expect(n.derniere?.etat, SeriesState.passed);
    expect(n.seriesValidees, 1);
    expect(n.peutCommencer, isTrue);
    expect(e.niveaux[1].etat, LevelState.open);
    expect(e.niveaux[1].peutCommencer, isTrue);
    expect(e.pourcentage, 16); // 10 versets sur 60
  });

  test('deux séries validées ouvrent le niveau 2 (PROG-05)', () {
    j
      ..jouer('a', justes: 8)
      ..jouer('b', justes: 6, rang: 1, de: 11);
    final e = calculer(j);
    expect(e.niveaux[0].seriesValidees, 2);
    expect(e.niveaux[1].etat, LevelState.open);
    expect(e.niveaux[1].peutCommencer, isTrue);
    expect(e.niveaux[2].etat, LevelState.locked);
  });

  test('série sous le seuil : non validée, ne compte pas', () {
    j.jouer('a', justes: 5);
    final n = calculer(j).niveaux[0];
    expect(n.derniere?.etat, SeriesState.failed);
    expect(n.seriesValidees, 0);
  });

  test('série abandonnée : abandonnée, une nouvelle peut commencer', () {
    j.jouer('a', justes: 4, repondues: 4, fin: SeriesEventType.abandoned);
    final n = calculer(j).niveaux[0];
    expect(n.derniere?.etat, SeriesState.abandoned);
    expect(n.enCours, isNull);
    expect(n.peutCommencer, isTrue);
  });

  test('la dernière série est celle de plus grand rang', () {
    j
      ..jouer('a', justes: 9)
      ..jouer('b', justes: 2, rang: 1, de: 11);
    expect(calculer(j).niveaux[0].derniere?.score, 2);
  });

  test('tous les versets vus : niveau terminé, plus de nouvelle série', () {
    // Deux séries non validées épuisent quand même le niveau (PROG-07) :
    // le suivant s'ouvre.
    j
      ..jouer('a', justes: 1)
      ..jouer('b', justes: 1, rang: 1, de: 11);
    final e = calculer(j);
    expect(e.niveaux[0].etat, LevelState.completed);
    expect(e.niveaux[0].peutCommencer, isFalse);
    expect(e.niveaux[1].etat, LevelState.open);
  });

  group('révision (PROG-09)', () {
    test('4 versets dus : pas encore proposée', () {
      j.jouer('a', justes: 6); // 4 réponses fausses
      final e = calculer(j, jours: 2);
      expect(e.versetsDus, 4);
      expect(e.revisionProposee, isFalse);
    });

    test('5 versets dus : proposée', () {
      j.jouer('a', justes: 5);
      final e = calculer(j, jours: 2);
      expect(e.versetsDus, 5);
      expect(e.revisionProposee, isTrue);
    });

    test('le jour même, rien n\'est encore dû', () {
      j.jouer('a', justes: 0);
      expect(calculer(j).versetsDus, 0);
    });
  });

  test('chargerEtatLivre lit le corpus et le journal de la couche de '
      'données', () async {
    final donnees = DataLayer(
      corpus: InMemoryCorpus.markSample(),
      events: InMemoryEventStore(),
      series: InMemorySeriesStore(),
      storage: 'mémoire',
      close: () async {},
    );
    final e = await chargerEtatLivre(donnees, 'Mark', maintenant: jour0);
    expect(e.idLivre, 'Mark');
    expect(e.niveaux, hasLength(10));
    expect(e.versetsEligibles, greaterThan(0));
    expect(e.pourcentage, 0);
    // L'extrait a moins de 10 versets par niveau : trop peu pour une série
    // de découverte, le niveau est donc épuisé d'emblée (PROG-07).
    expect(e.niveaux.first.etat, LevelState.completed);
    expect(e.niveaux.first.peutCommencer, isFalse);
  });
}
