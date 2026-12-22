// LUM-113 : sur le Web, Lumière ne s'utilise que dans un onglet à la fois,
// et un stockage effacé pendant l'usage le dit.
import 'dart:async';

import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/erreur_globale.dart';
import 'package:lumiere/providers/onglet.dart';
import 'package:lumiere/ui/screens/ecran_erreur.dart';

/// Un navigateur simulé : le test accorde ou retire la place.
class FauxPort extends PortOnglet {
  late void Function(bool actif) change;
  var prises = 0;
  var rechargements = 0;

  @override
  bool get plusieursPossibles => true;

  @override
  void demander(void Function(bool actif) change) => this.change = change;

  @override
  void prendre(void Function(bool actif) change) {
    prises++;
    change(true);
  }

  @override
  void recharger() => rechargements++;
}

const _message = 'Lumière est ouverte dans un autre onglet';

DataLayer _donnees({Future<void> Function()? close}) => DataLayer(
  corpus: InMemoryCorpus.markSample(),
  events: InMemoryEventStore(),
  series: InMemorySeriesStore(),
  storage: 'mémoire',
  close: close ?? () async {},
);

Future<ProviderContainer> ouvrir(WidgetTester tester, FauxPort port) async {
  final conteneur = ProviderContainer(
    overrides: [
      portOngletProvider.overrideWithValue(port),
      ouvrirDonneesProvider.overrideWithValue(() async => _donnees()),
    ],
  );
  addTearDown(conteneur.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: conteneur, child: const LumiereApp()),
  );
  return conteneur;
}

void main() {
  testWidgets('un autre onglet est ouvert : le message, puis « Continuer '
      'ici »', (tester) async {
    final port = FauxPort();
    await ouvrir(tester, port);
    port.change(false);
    await tester.pumpAndSettle();
    expect(find.text(_message), findsOneWidget);
    expect(find.text('Choisir un livre'), findsNothing);

    await tester.tap(find.text('Continuer ici'));
    await tester.pumpAndSettle();
    expect(port.prises, 1);
    expect(find.text(_message), findsNothing);
    expect(find.text('Choisir un livre'), findsOneWidget);
  });

  testWidgets('la place est prise ailleurs, puis rendue : une erreur '
      'survenue entre-temps ne reste pas', (tester) async {
    final port = FauxPort();
    final conteneur = await ouvrir(tester, port);
    port.change(true);
    await tester.pumpAndSettle();
    expect(find.text('Choisir un livre'), findsOneWidget);

    port.change(false);
    conteneur
        .read(erreurGlobaleProvider.notifier)
        .signaler(StateError('base fermée'));
    await tester.pumpAndSettle();
    expect(find.text(_message), findsOneWidget);
    expect(find.text('Un problème est survenu'), findsNothing);

    port.change(true);
    await tester.pumpAndSettle();
    expect(find.text('Choisir un livre'), findsOneWidget);
  });

  test('les données ne s\'ouvrent pas tant que l\'onglet n\'est pas actif, '
      'et se ferment quand il ne l\'est plus', () async {
    final port = FauxPort();
    var ouvertures = 0;
    var fermetures = 0;
    final conteneur = ProviderContainer(
      overrides: [
        portOngletProvider.overrideWithValue(port),
        ouvrirDonneesProvider.overrideWithValue(() async {
          ouvertures++;
          return _donnees(close: () async => fermetures++);
        }),
      ],
    );
    addTearDown(conteneur.dispose);
    conteneur.listen(coucheDonneesProvider, (_, _) {});
    await pumpEventQueue();
    expect(ouvertures, 0);

    port.change(true);
    final premiere = await conteneur.read(coucheDonneesProvider.future);
    expect((ouvertures, fermetures), (1, 0));

    port.change(false);
    await pumpEventQueue();
    expect((ouvertures, fermetures), (1, 1));

    port.change(true);
    final seconde = await conteneur.read(coucheDonneesProvider.future);
    expect((ouvertures, fermetures), (2, 1));
    expect(seconde, isNot(same(premiere)));
  });

  test('place perdue pendant l\'ouverture : la couche ouverte trop tard se '
      'referme', () async {
    final port = FauxPort();
    final ouverture = Completer<DataLayer>();
    var fermetures = 0;
    final conteneur = ProviderContainer(
      overrides: [
        portOngletProvider.overrideWithValue(port),
        ouvrirDonneesProvider.overrideWithValue(() => ouverture.future),
      ],
    );
    addTearDown(conteneur.dispose);
    conteneur.listen(coucheDonneesProvider, (_, _) {});
    port.change(true);
    await pumpEventQueue();
    port.change(false);
    await pumpEventQueue();
    ouverture.complete(_donnees(close: () async => fermetures++));
    await pumpEventQueue();
    expect(fermetures, 1);
  });

  testWidgets('stockage effacé pendant l\'usage : on propose de recharger', (
    tester,
  ) async {
    final port = FauxPort();
    final conteneur = await ouvrir(tester, port);
    port.change(true);
    await tester.pumpAndSettle();
    conteneur
        .read(erreurGlobaleProvider.notifier)
        .signaler(Exception('SqliteException(3850): disk I/O error'));
    await tester.pumpAndSettle();
    expect(find.textContaining('peut-être été effacées'), findsOneWidget);
    // Revenir à l'accueil ne rendrait pas la base.
    expect(find.text("Revenir à l'accueil"), findsNothing);
    await tester.tap(find.text('Recharger la page'));
    expect(port.rechargements, 1);
  });

  test('stockagePerdu reconnaît une base inutilisable, pas les autres '
      'erreurs', () {
    for (final code in [10, 3850, 11, 14, 26]) {
      expect(
        stockagePerdu(Exception('SqliteException($code): …')),
        isTrue,
        reason: '$code',
      );
    }
    // 19 : contrainte ; 1 : erreur de requête.
    for (final code in [1, 19, 2067]) {
      expect(stockagePerdu(Exception('SqliteException($code): …')), isFalse);
    }
    expect(stockagePerdu(StateError('autre')), isFalse);
  });
}
