// LUM-094 : les outils de test. L'horloge avancée fait arriver une révision
// à échéance ; la ligne de grille imposée change les patrons des séries.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/calcul/generateur_hors_fil.dart';
import 'package:lumiere/calcul/instantane_livre.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/providers/calcul.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/livre.dart';
import 'package:lumiere/providers/outils_test.dart';

import '../series/revision_support.dart';
import 'support.dart';

void main() {
  group('horloge de test', () {
    test('sans décalage : l\'heure réelle, en temps universel', () {
      final conteneur = ProviderContainer();
      addTearDown(conteneur.dispose);
      final maintenant = conteneur.read(horlogeProvider)();
      expect(maintenant.isUtc, isTrue);
      expect(
        maintenant.difference(DateTime.now().toUtc()).abs(),
        lessThan(const Duration(seconds: 5)),
      );
    });

    test('avancer d\'un jour, deux fois, puis revenir', () {
      final conteneur = ProviderContainer();
      addTearDown(conteneur.dispose);
      final decalage = conteneur.read(decalageHorlogeProvider.notifier)
        ..avancer(const Duration(days: 1))
        ..avancer(const Duration(days: 1));
      final ecart = conteneur
          .read(horlogeProvider)()
          .difference(DateTime.now().toUtc());
      expect(ecart.inHours, inInclusiveRange(47, 48));
      decalage.remettre();
      expect(conteneur.read(decalageHorlogeProvider), Duration.zero);
    });

    test('des versets manqués aujourd\'hui : pas de révision ; un jour plus '
        'tard sur l\'horloge de test : révision proposée', () async {
      final journal = InMemoryEventStore();
      final maintenant = DateTime.now().toUtc();
      for (final v in cinqVersets) {
        await journal.append(reponseFausse(v, maintenant));
      }
      final conteneur = ProviderContainer(
        overrides: [
          executeurProvider.overrideWithValue(const ExecuteurDirect()),
          coucheDonneesProvider.overrideWith(
            (ref) async => DataLayer(
              corpus: InMemoryCorpus.markSample(),
              events: journal,
              series: InMemorySeriesStore(),
              storage: 'mémoire',
              close: () async {},
            ),
          ),
        ],
      );
      addTearDown(conteneur.dispose);

      expect(await conteneur.read(revisionsProposeesProvider.future), isEmpty);
      expect(
        (await conteneur.read(etatDuLivreProvider('Mark').future))
            .revisionProposee,
        isFalse,
      );

      conteneur
          .read(decalageHorlogeProvider.notifier)
          .avancer(const Duration(days: 1, minutes: 1));
      final proposees = await conteneur.read(revisionsProposeesProvider.future);
      expect(proposees.single.livre.id, 'Mark');
      expect(proposees.single.versetsDus, 5);
      expect(
        (await conteneur.read(etatDuLivreProvider('Mark').future))
            .revisionProposee,
        isTrue,
      );
    });
  });

  group('ligne de grille imposée', () {
    test('l\'instantané porte la ligne imposée sur tous les niveaux, et '
        'rien d\'autre ne change', () async {
      final corpus = (await ouvrirDonnees()).corpus;
      final normal = await chargerInstantane(corpus, 'Mark');
      final force = await chargerInstantane(corpus, 'Mark', ligneDeGrille: 7);
      final niveaux = await force.levelAllocations('Mark');
      expect(niveaux, isNotEmpty);
      expect(niveaux.map((a) => a.gridRow).toSet(), {7});
      expect(
        [for (final a in niveaux) a.copyWith(gridRow: 0)],
        [
          for (final a in await normal.levelAllocations('Mark'))
            a.copyWith(gridRow: 0),
        ],
      );
      expect(
        await force.levelAnnotations('Mark', 1),
        await normal.levelAnnotations('Mark', 1),
      );
    });

    test(
      'le générateur suit la ligne choisie, et revient à celle du corpus',
      () async {
        final corpus = (await ouvrirDonnees()).corpus;
        int? ligne;
        final generateur = GenerateurHorsFil(
          corpus: () async => corpus,
          fabrique: vraiGenerateur,
          executeur: const ExecuteurDirect(),
          version: generatorVersion,
          ligneDeGrille: () => ligne,
        );
        Future<Set<PatternId>> patrons() async => {
          for (var i = 0; i < 4; i++)
            for (final q in (await generateur.buildSeries(
              decouverte(i),
            ))!.questions)
              q.patternId,
        };

        final normaux = await patrons();
        // Ligne 1 du corpus : pas de saisie libre.
        expect(normaux, isNot(contains(PatternId.fillBlankTyped)));

        ligne = 8;
        expect(await patrons(), contains(PatternId.fillBlankTyped));

        ligne = null;
        expect(await patrons(), normaux);
      },
    );

    test(
      'en imposant chaque ligne, les 7 patrons sortent sur le corpus '
      'embarqué (locuteurs et péricopes de Marc)',
      () async {
        final corpus = (await ouvrirDonnees()).corpus;
        final vus = <PatternId>{};
        for (var niveau = 1; niveau <= 10; niveau++) {
          final instantane = await chargerInstantane(
            corpus,
            'Mark',
            ligneDeGrille: niveau,
          );
          for (var i = 0; i < 6; i++) {
            final serie = await DiscoverySeriesGenerator(instantane)
                .buildSeries(decouverte(i, niveau: niveau));
            vus.addAll([
              for (final q in serie?.questions ?? const <Question>[])
                q.patternId,
            ]);
          }
        }
        expect(vus, {
          PatternId.fillBlankChoice,
          PatternId.fillBlankTyped,
          PatternId.who,
          PatternId.chapter,
          PatternId.episode,
          PatternId.order,
          PatternId.trueFalse,
        });
      },
    );

    test('Luc et la Genèse ne sont pas seulement des phrases à trou', () async {
      final corpus = (await ouvrirDonnees()).corpus;

      Future<Set<PatternId>> patrons(String livre, int ligne) async {
        final instantane = await chargerInstantane(
          corpus,
          livre,
          ligneDeGrille: ligne,
        );
        final vus = <PatternId>{};
        for (var i = 0; i < 3; i++) {
          final serie = await DiscoverySeriesGenerator(instantane).buildSeries(
            decouverte(i, niveau: ligne).copyWith(bookId: livre),
          );
          vus.addAll([
            for (final q in serie?.questions ?? const <Question>[]) q.patternId,
          ]);
        }
        return vus;
      }

      final luc = await patrons('Luke', 3);
      expect(luc, contains(PatternId.episode));
      expect(luc, isNot({PatternId.fillBlankChoice}));

      final genese = await patrons('Gen', 1);
      expect(
        genese,
        anyOf(contains(PatternId.who), contains(PatternId.chapter)),
      );
      expect(genese, isNot({PatternId.fillBlankChoice}));
    });
  });
}
