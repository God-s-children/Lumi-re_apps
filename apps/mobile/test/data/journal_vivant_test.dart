// PERF-01 et PERF-02 (audit d'Elie224, #195) : l'état de l'utilisateur est
// tenu à jour en mémoire, le journal n'est lu qu'une fois ; une série finie
// ou abandonnée n'est plus gardée entière.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/livre/etat_livre.dart';
import 'package:lumiere/series/session_serie.dart';

import '../series/reponses.dart';

/// Un magasin qui compte ses lectures.
class MagasinCompte implements EventStore {
  final InMemoryEventStore _magasin = InMemoryEventStore();
  int lecturesCompletes = 0;
  int lecturesParLivre = 0;

  @override
  Future<List<JournalEvent>> all() {
    lecturesCompletes++;
    return _magasin.all();
  }

  @override
  Future<List<JournalEvent>> byBook(String bookId) {
    lecturesParLivre++;
    return _magasin.byBook(bookId);
  }

  @override
  Future<bool> append(JournalEvent event) => _magasin.append(event);

  @override
  Future<int> appendAll(Iterable<JournalEvent> events) =>
      _magasin.appendAll(events);
}

JournalEvent montre(String id, DateTime quand) =>
    JournalEvent.encouragementShown(
      eventId: id,
      profileId: 'local',
      deviceId: 'appareil',
      occurredAt: quand,
      corpusVersion: '0',
      generatorVersion: '0',
      messageId: 'message-$id',
      trigger: EncouragementTrigger.questionCorrect,
    );

void main() {
  late MagasinCompte magasin;
  late InMemorySeriesStore series;
  late InMemoryCorpus corpus;
  late AnswerValidator validateur;
  var n = 0;
  var horloge = DateTime.utc(2026, 12, 10, 9);

  DataLayer ouvrirDonnees() => DataLayer(
    corpus: corpus,
    events: magasin,
    series: series,
    storage: 'mémoire',
    close: () async {},
  );

  Future<SessionSerie?> ouvrir(DataLayer donnees) => SessionSerie.ouvrir(
    donnees: donnees,
    generateur: const FakeSeriesGenerator(),
    validateur: validateur,
    idLivre: 'Mark',
    niveau: 1,
    nouvelId: () => 'id-${(n++).toString().padLeft(5, '0')}',
    maintenant: () => horloge = horloge.add(const Duration(minutes: 1)),
  );

  Future<void> finir(SessionSerie s) async {
    while (!s.toutesRepondues) {
      await s.valider(bonneReponse(s.question));
      await s.suivante();
    }
  }

  /// L'état du livre d'après le journal relu et rejoué en entier.
  Future<EtatLivre> parProjection(DateTime quand) async => etatLivre(
    faits: await loadBookFacts(corpus, 'Mark'),
    journal: await InMemoryEventStoreVue(magasin).tout(),
    maintenant: quand,
  );

  void attendreEgal(EtatLivre a, EtatLivre b) {
    expect(a.versetsVus, b.versetsVus);
    expect(a.versetsEligibles, b.versetsEligibles);
    expect(a.pourcentage, b.pourcentage);
    expect(a.versetsDus, b.versetsDus);
    expect(a.revisionProposee, b.revisionProposee);
    expect(
      [
        for (final x in a.niveaux)
          (
            x.etat,
            x.seriesValidees,
            x.peutCommencer,
            x.enCours?.repondues,
            x.derniere?.score,
            x.derniere?.etat,
          ),
      ],
      [
        for (final x in b.niveaux)
          (
            x.etat,
            x.seriesValidees,
            x.peutCommencer,
            x.enCours?.repondues,
            x.derniere?.score,
            x.derniere?.etat,
          ),
      ],
    );
  }

  setUp(() async {
    magasin = MagasinCompte();
    series = InMemorySeriesStore();
    corpus = InMemoryCorpus.markSample();
    validateur = LexicalAnswerValidator(
      ProperNameLexicon(await corpus.properNames()),
    );
    n = 0;
    horloge = DateTime.utc(2026, 12, 10, 9);
  });

  group('PERF-01 : état en mémoire', () {
    test('une série, une reprise, l\'écran du livre, le bilan : le journal '
        'n\'est lu qu\'une fois', () async {
      final donnees = ouvrirDonnees();
      final s = (await ouvrir(donnees))!;
      await s.valider(bonneReponse(s.question));
      await chargerEtatLivre(donnees, 'Mark');
      final reprise = (await ouvrir(donnees))!;
      expect(reprise.index, 1);
      await reprise.suivante();
      await finir(reprise);
      expect(reprise.bilan, isNotNull);
      await chargerEtatLivre(donnees, 'Mark');
      // Le niveau du corpus de test n'a qu'une série : rien à ouvrir.
      await ouvrir(donnees);
      expect(magasin.lecturesCompletes, 1);
      expect(magasin.lecturesParLivre, 0);
    });

    test('l\'état en mémoire est celui du journal rejoué en entier, à chaque '
        'étape', () async {
      final donnees = ouvrirDonnees();
      final quand = DateTime.utc(2026, 12, 12);
      final s = (await ouvrir(donnees))!;
      attendreEgal(
        await chargerEtatLivre(donnees, 'Mark', maintenant: quand),
        await parProjection(quand),
      );
      await s.valider(bonneReponse(s.question));
      attendreEgal(
        await chargerEtatLivre(donnees, 'Mark', maintenant: quand),
        await parProjection(quand),
      );
      await s.suivante();
      await finir(s);
      final apres = await chargerEtatLivre(donnees, 'Mark', maintenant: quand);
      attendreEgal(apres, await parProjection(quand));
      expect(apres.versetsVus, greaterThan(0));
      expect(apres.niveaux.first.derniere, isNotNull);
    });

    test('un événement daté d\'avant les autres (horloge reculée) donne le '
        'même état que le journal rejoué', () async {
      final donnees = ouvrirDonnees();
      final s = (await ouvrir(donnees))!;
      await s.valider(bonneReponse(s.question));
      await s.suivante();
      // L'horloge recule d'un jour, comme après « Revenir à l'heure réelle ».
      horloge = horloge.subtract(const Duration(days: 1));
      await s.valider(bonneReponse(s.question));
      final quand = DateTime.utc(2026, 12, 12);
      attendreEgal(
        await chargerEtatLivre(donnees, 'Mark', maintenant: quand),
        await parProjection(quand),
      );
    });

    test('après un redémarrage, l\'état revient du journal', () async {
      final avant = ouvrirDonnees();
      final s = (await ouvrir(avant))!;
      await s.valider(bonneReponse(s.question));
      await s.suivante();
      await s.valider(bonneReponse(s.question));

      final apres = ouvrirDonnees();
      final reprise = (await ouvrir(apres))!;
      expect(reprise.serie.id, s.serie.id);
      expect(reprise.index, 2);
      expect(reprise.justes, 2);
      expect(magasin.lecturesCompletes, 2);
    });

    test('les encouragements montrés sont gardés en mémoire, dans l\'ordre '
        'du journal', () async {
      final donnees = ouvrirDonnees();
      await donnees.events.append(montre('b', DateTime.utc(2026, 12, 10, 10)));
      expect(await donnees.events.encouragementsMontres(), hasLength(1));
      await donnees.events.append(montre('a', DateTime.utc(2026, 12, 10, 8)));
      // Le même identifiant n'est pas ajouté deux fois.
      await donnees.events.append(montre('a', DateTime.utc(2026, 12, 10, 8)));
      await donnees.events.appendAll([
        montre('c', DateTime.utc(2026, 12, 10, 12)),
      ]);
      expect(
        [
          for (final e in await donnees.events.encouragementsMontres())
            e.eventId,
        ],
        ['a', 'b', 'c'],
      );
      expect(magasin.lecturesCompletes, 2, reason: 'ouverture, puis appendAll');
      // Et ils sont retrouvés après un redémarrage.
      expect(
        [
          for (final e in await ouvrirDonnees().events.encouragementsMontres())
            e.eventId,
        ],
        ['a', 'b', 'c'],
      );
    });
  });

  group('PERF-02 : les séries finies ne sont plus gardées', () {
    test('en cours : la série est gardée entière', () async {
      final donnees = ouvrirDonnees();
      final s = (await ouvrir(donnees))!;
      await s.valider(bonneReponse(s.question));
      expect(await series.load(s.serie.id), s.serie);
    });

    test('terminée : elle est retirée, et le bilan est là', () async {
      final donnees = ouvrirDonnees();
      final s = (await ouvrir(donnees))!;
      await finir(s);
      expect(s.bilan, isNotNull);
      expect(await series.load(s.serie.id), isNull);
    });

    test('abandonnée : elle est retirée', () async {
      final donnees = ouvrirDonnees();
      final s = (await ouvrir(donnees))!;
      await s.valider(bonneReponse(s.question));
      await s.abandonner();
      expect(await series.load(s.serie.id), isNull);
    });

    test('arrêt entre la fin inscrite au journal et la suppression : la série '
        'restée est retirée à l\'ouverture suivante', () async {
      final donnees = ouvrirDonnees();
      final s = (await ouvrir(donnees))!;
      await finir(s);
      // Comme si l'application s'était arrêtée avant la suppression.
      await series.save(s.serie);

      // (Le niveau du corpus de test n'a qu'une série : rien ne s'ouvre.)
      await ouvrir(ouvrirDonnees());
      expect(await series.load(s.serie.id), isNull);
    });
  });
}

/// Lit tout le magasin sans passer par le compteur.
class InMemoryEventStoreVue {
  InMemoryEventStoreVue(this._magasin);

  final MagasinCompte _magasin;

  Future<List<JournalEvent>> tout() => _magasin._magasin.all();
}
