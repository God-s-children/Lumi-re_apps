// ENC-01 : le mot de bienvenue sur l'accueil après 7 jours sans jouer.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/jeu.dart';
import 'package:lumiere/providers/livre.dart';
import 'package:lumiere/providers/outils_test.dart';
import 'package:lumiere/ui/screens/ecran_accueil.dart';
import 'package:material_ui/material_ui.dart';

import '../series/revision_support.dart';

const _retour = EncouragementTrigger.returnAfterAbsence;
final _depart = DateTime.utc(2026, 12, 1, 20);

EncouragementMessage _message(String id, String texte, {int? dus}) =>
    EncouragementMessage(
      id: id,
      trigger: _retour,
      text: texte,
      conditions: EncouragementConditions(revisionsMin: dus),
      active: true,
    );

final _banque = [
  _message('a', 'Heureux de vous revoir.'),
  _message('b', 'Bon retour.'),
];

void main() {
  late InMemoryEventStore journal;
  late DateTime maintenant;
  late ProviderContainer conteneur;

  Future<void> ouvrir(
    WidgetTester tester, {
    List<EncouragementMessage>? banque,
    int manques = 1,
  }) async {
    journal = InMemoryEventStore();
    await journal.appendAll([
      for (final v in cinqVersets.take(manques)) reponseFausse(v, _depart),
    ]);
    conteneur = ProviderContainer(
      overrides: [
        horlogeProvider.overrideWithValue(() => maintenant),
        encouragementsProvider.overrideWith(
          (ref) async => BankEncouragementEngine.published(banque ?? _banque),
        ),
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
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: conteneur,
        child: MaterialApp(
          theme: themeClair,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const EcranAccueil(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> recalculer(WidgetTester tester) async {
    conteneur.invalidate(revisionsProposeesProvider);
    await tester.pumpAndSettle();
  }

  Future<List<EncouragementShownEvent>> montres() async =>
      (await journal.all()).whereType<EncouragementShownEvent>().toList();

  String? affiche() => [
    for (final m in _banque)
      if (find.text(m.text).evaluate().isNotEmpty) m.id,
  ].singleOrNull;

  testWidgets('rien avant 7 jours', (tester) async {
    maintenant = _depart.add(const Duration(days: 6, hours: 23));
    await ouvrir(tester);
    expect(affiche(), isNull);
    expect(await montres(), isEmpty);
  });

  testWidgets('rien pour une personne qui n\'a jamais joué', (tester) async {
    maintenant = _depart.add(const Duration(days: 30));
    await ouvrir(tester, manques: 0);
    expect(affiche(), isNull);
  });

  testWidgets('rien tant que la banque n\'a pas de message relu', (
    tester,
  ) async {
    maintenant = _depart.add(const Duration(days: 30));
    await ouvrir(tester, banque: const []);
    expect(affiche(), isNull);
    expect(await montres(), isEmpty);
  });

  testWidgets('après 7 jours : un message, inscrit une seule fois, le même '
      'pendant toute la visite', (tester) async {
    maintenant = _depart.add(const Duration(days: 7));
    await ouvrir(tester);
    final premier = affiche();
    expect(premier, isNotNull);
    expect((await montres()).single.messageId, premier);

    // Une synchronisation recalcule l'accueil : rien ne bouge.
    maintenant = maintenant.add(const Duration(minutes: 5));
    await recalculer(tester);
    expect(affiche(), premier);
    expect(await montres(), hasLength(1));

    // Le lendemain, sans avoir joué : pas une deuxième fois.
    maintenant = maintenant.add(const Duration(days: 1));
    await recalculer(tester);
    expect(affiche(), isNull);
    expect(await montres(), hasLength(1));
  });

  testWidgets('disparaît dès qu\'on joue ; une nouvelle absence donne un '
      'autre message', (tester) async {
    maintenant = _depart.add(const Duration(days: 7));
    await ouvrir(tester);
    final premier = affiche();

    maintenant = maintenant.add(const Duration(minutes: 5));
    final donnees = await conteneur.read(coucheDonneesProvider.future);
    await donnees.events.append(reponseFausse('Mark.1.3', maintenant));
    await recalculer(tester);
    expect(affiche(), isNull);

    maintenant = maintenant.add(const Duration(days: 8));
    await recalculer(tester);
    expect(affiche(), isNotNull);
    expect(affiche(), isNot(premier));
    expect(await montres(), hasLength(2));
  });

  testWidgets('n\'annonce des révisions que si l\'accueil les propose', (
    tester,
  ) async {
    final banque = [
      _message('r', 'Versets à réviser : {revisionsDues}.', dus: 1),
    ];
    maintenant = _depart.add(const Duration(days: 7));
    // 4 versets dus : la révision ne peut pas commencer.
    await ouvrir(tester, banque: banque, manques: 4);
    expect(find.textContaining('Versets à réviser'), findsNothing);
    expect(await montres(), isEmpty);
    await tester.pumpWidget(const SizedBox());
    await ouvrir(tester, banque: banque, manques: 5);
    expect(find.textContaining('Versets à réviser'), findsOneWidget);
  });
}
