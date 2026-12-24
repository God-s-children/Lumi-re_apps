// LUM-146 : l'écran Compte branché sur la connexion, contre une API en mémoire.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/sync/connexion_compte.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:lumiere/ui/screens/ecran_compte_branche.dart';
import 'package:material_ui/material_ui.dart';

import '../sync/faux_serveur.dart';

JournalEvent _reponse(int n) => JournalEvent.answer(
  eventId: 'reponse-$n',
  profileId: 'profil',
  deviceId: 'appareil',
  occurredAt: DateTime.utc(2026, 12, 1, 8, n),
  corpusVersion: '0.2.1',
  generatorVersion: '4',
  seriesId: 'serie',
  seriesKind: SeriesKind.discovery,
  bookId: 'Mark',
  level: 1,
  fingerprint: 'fp-$n',
  patternId: PatternId.fillBlankChoice,
  supportVerseIds: ['Mark.1.$n'],
  status: AnswerStatus.correct,
);

void main() {
  late FauxServeur serveur;
  late DataLayer donnees;
  late ProviderContainer app;
  late String? compte;
  late int effacements;

  Future<void> monter(WidgetTester tester, {bool google = true}) async {
    serveur = FauxServeur();
    compte = 'alice';
    effacements = 0;
    donnees = DataLayer(
      corpus: InMemoryCorpus.markSample(),
      events: InMemoryEventStore(),
      series: InMemorySeriesStore(),
      eraseProgress: () async => effacements++,
      storage: 'mémoire',
      close: () async {},
    );
    app = ProviderContainer(
      overrides: [
        coucheDonneesProvider.overrideWith((ref) async => donnees),
        adresseApiProvider.overrideWithValue('https://api.exemple'),
        clientHttpProvider.overrideWithValue(serveur.client),
        if (google) jetonGoogleProvider.overrideWithValue(() async => compte),
      ],
    );
    addTearDown(app.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const EcranCompteBranche(),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    await tester.tap(find.text(texte));
    await tester.pumpAndSettle();
  }

  const connexion = 'Se connecter avec Google';
  const oublier = 'Oublier la progression de cet appareil';

  testWidgets('se connecter annonce les réponses ajoutées', (tester) async {
    await monter(tester);
    await donnees.events.append(_reponse(1));
    await toucher(tester, connexion);
    expect(
      find.text('1 réponse de cet appareil a été ajoutée à votre compte.'),
      findsOneWidget,
    );
    expect(find.text('Synchronisé'), findsOneWidget);
    expect(find.text(connexion), findsNothing);
  });

  testWidgets('sans projet Google, le bouton l\'explique', (tester) async {
    await monter(tester, google: false);
    await toucher(tester, connexion);
    expect(find.textContaining('continuer sans compte'), findsOneWidget);
    expect(serveur.requetes, isEmpty);
  });

  testWidgets('réseau coupé : un message, et rien d\'autre ne change', (
    tester,
  ) async {
    await monter(tester);
    serveur.enPanne = true;
    await toucher(tester, connexion);
    expect(find.textContaining('n\'a pas abouti'), findsOneWidget);
    expect(find.text(connexion), findsOneWidget);
  });

  testWidgets('autre compte : annuler ne touche à rien, confirmer deux fois '
      'efface et connecte', (tester) async {
    await monter(tester);
    await toucher(tester, connexion);
    await toucher(tester, 'Se déconnecter');
    await toucher(tester, 'Garder la progression');
    expect(effacements, 0);

    compte = 'bruno';
    await toucher(tester, connexion);
    expect(find.textContaining('La fusion est refusée'), findsOneWidget);
    await toucher(tester, 'Annuler');
    expect(find.text(connexion), findsOneWidget);
    expect(effacements, 0);

    await toucher(tester, connexion);
    await toucher(
      tester,
      'Effacer les données de cet appareil puis se connecter',
    );
    await toucher(tester, 'Continuer');
    expect(find.textContaining('sans retour possible'), findsOneWidget);
    expect(effacements, 0);
    await toucher(tester, 'Continuer');
    expect(effacements, 1);
    expect(app.read(sessionCompteProvider).compteId, 'id-bruno');
  });

  testWidgets('oublier prévient des réponses qui seraient perdues', (
    tester,
  ) async {
    await monter(tester);
    await toucher(tester, connexion);
    await donnees.events.append(_reponse(1));
    await donnees.events.append(_reponse(2));
    serveur.enPanne = true;

    await toucher(tester, 'Se déconnecter');
    await toucher(tester, oublier);
    expect(find.textContaining('2 réponses de cet appareil'), findsOneWidget);
    await toucher(tester, 'Annuler');
    expect(effacements, 0);
    expect(app.read(sessionCompteProvider).connecte, isTrue);

    await toucher(tester, 'Se déconnecter');
    await toucher(tester, oublier);
    await toucher(tester, 'Continuer');
    expect(effacements, 1);
    expect(app.read(sessionCompteProvider).connecte, isFalse);
  });
}
