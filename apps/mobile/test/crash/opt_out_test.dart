// LUM-107 : l'interrupteur des rapports de plantage, respecté aussitôt.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/crash/rapports_plantage.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/providers/erreur_globale.dart';
import 'package:lumiere/ui/screens/ecran_parametres.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentry/sentry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'faux_envoi.dart';

Future<SharedPreferences> preferences(Map<String, Object> valeurs) async {
  SharedPreferences.setMockInitialValues(valeurs);
  return SharedPreferences.getInstance();
}

/// L'application, avec un envoi factice.
ProviderContainer conteneurAvec(
  FauxEnvoi envoi,
  SharedPreferences? prefs, {
  Future<DataLayer> Function()? ouvrir,
}) {
  final conteneur = ProviderContainer(
    observers: [SurveillanceDonnees()],
    retry: (_, _) => null,
    overrides: [
      preferencesProvider.overrideWithValue(prefs),
      if (ouvrir != null) ouvrirDonneesProvider.overrideWithValue(ouvrir),
      rapportsPlantageProvider.overrideWith(
        (ref) => RapportsPlantage(
          adresse: adresseDEssai,
          permis: () => ref.read(envoiRapportsProvider),
          transport: envoi,
        )..demarrer(),
      ),
    ],
  );
  addTearDown(conteneur.dispose);
  addTearDown(Sentry.close);
  return conteneur;
}

Future<void> laisserPartir() =>
    Future<void>.delayed(const Duration(milliseconds: 200));

void main() {
  test('activé par défaut ; désactivé, plus aucun envoi ; réactivé, les '
      'envois reprennent', () async {
    final envoi = FauxEnvoi();
    final prefs = await preferences({});
    final conteneur = conteneurAvec(envoi, prefs);
    final rapports = conteneur.read(rapportsPlantageProvider);
    final choix = conteneur.read(envoiRapportsProvider.notifier);

    await rapports.envoyer(StateError('1'), StackTrace.current);
    expect(envoi.enveloppes, hasLength(1));

    await choix.choisir(envoyer: false);
    await rapports.envoyer(ArgumentError('2'), StackTrace.current);
    expect(envoi.enveloppes, hasLength(1));
    expect(prefs.getBool(EnvoiRapports.cle), isFalse);

    await choix.choisir(envoyer: true);
    await rapports.envoyer(RangeError('3'), StackTrace.current);
    expect(envoi.enveloppes, hasLength(2));
  });

  test(
    'désactivé pendant la préparation du rapport : il ne part pas',
    () async {
      final envoi = FauxEnvoi();
      final conteneur = conteneurAvec(envoi, await preferences({}));
      final depart = conteneur
          .read(rapportsPlantageProvider)
          .envoyer(StateError('x'), StackTrace.current);
      await conteneur
          .read(envoiRapportsProvider.notifier)
          .choisir(envoyer: false);
      await depart;
      expect(envoi.enveloppes, isEmpty);
    },
  );

  test('un refus gardé vaut dès l\'ouverture ; sans préférences lisibles, '
      'rien ne part', () async {
    for (final prefs in [
      await preferences({EnvoiRapports.cle: false}),
      null,
    ]) {
      final envoi = FauxEnvoi();
      final conteneur = conteneurAvec(envoi, prefs);
      await conteneur
          .read(rapportsPlantageProvider)
          .envoyer(StateError('x'), StackTrace.current);
      expect(envoi.enveloppes, isEmpty);
    }
  });

  test('sans adresse d\'envoi, Sentry ne démarre pas', () async {
    final envoi = FauxEnvoi();
    final rapports = RapportsPlantage(
      adresse: '',
      permis: () => true,
      transport: envoi,
    )..demarrer();
    await rapports.envoyer(StateError('x'), StackTrace.current);
    expect(Sentry.isEnabled, isFalse);
    expect(envoi.enveloppes, isEmpty);
  });

  test('une erreur qui se répète s\'arrête à la limite', () async {
    final envoi = FauxEnvoi();
    final conteneur = conteneurAvec(envoi, await preferences({}));
    for (var i = 0; i < 30; i++) {
      await conteneur
          .read(rapportsPlantageProvider)
          .envoyer(StateError('$i'), StackTrace.current);
    }
    expect(envoi.enveloppes, hasLength(RapportsPlantage.maximumParOuverture));
  });

  test('la limite vaut aussi pour ce que Sentry capte lui-même', () async {
    final envoi = FauxEnvoi();
    final conteneur = conteneurAvec(envoi, await preferences({}));
    await conteneur
        .read(rapportsPlantageProvider)
        .envoyer(StateError('première'), StackTrace.current);
    for (var i = 0; i < 30; i++) {
      await Sentry.captureException(StateError('$i'));
    }
    expect(envoi.enveloppes, hasLength(RapportsPlantage.maximumParOuverture));
  });

  test('les erreurs non rattrapées partent, les silencieuses non', () async {
    final avant = FlutterError.onError;
    final relaisAvant = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = avant;
      PlatformDispatcher.instance.onError = relaisAvant;
    });
    FlutterError.onError = (_) {}; // pas d'échec du test pour l'erreur voulue
    final envoi = FauxEnvoi();
    final conteneur = conteneurAvec(envoi, await preferences({}));
    installerGestionErreurs(conteneur);

    FlutterError.onError!(
      FlutterErrorDetails(exception: StateError('image'), silent: true),
    );
    await laisserPartir();
    expect(envoi.enveloppes, isEmpty);

    FlutterError.onError!(
      FlutterErrorDetails(
        exception: StateError('affichage'),
        stack: StackTrace.current,
      ),
    );
    PlatformDispatcher.instance.onError!(
      ArgumentError('tâche'),
      StackTrace.current,
    );
    await laisserPartir();
    expect(envoi.enveloppes, hasLength(2));
    expect(envoi.enveloppes.last, contains('opt_out_test.dart'));
  });

  test('des données qui ne s\'ouvrent pas : un seul rapport', () async {
    final envoi = FauxEnvoi();
    final conteneur = conteneurAvec(
      envoi,
      await preferences({}),
      ouvrir: () => Future.error(StateError('corpus illisible')),
    );
    for (var i = 0; i < 2; i++) {
      conteneur.invalidate(coucheDonneesProvider);
      await expectLater(
        conteneur.read(coucheDonneesProvider.future),
        throwsStateError,
      );
    }
    await laisserPartir();
    expect(envoi.enveloppes, hasLength(1));
  });

  group('dans les paramètres', () {
    Future<void> monter(
      WidgetTester tester,
      SharedPreferences prefs,
      String adresse,
    ) async {
      tester.view
        ..physicalSize = const Size(420, 4000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesProvider.overrideWithValue(prefs),
            adresseRapportsProvider.overrideWithValue(adresse),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: EcranParametres(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final interrupteur = find.widgetWithText(
      SwitchListTile,
      'Envoyer les rapports de plantage',
    );

    testWidgets('l\'interrupteur est allumé, et se garde éteint', (
      tester,
    ) async {
      final prefs = await preferences({});
      await monter(tester, prefs, adresseDEssai);
      expect(tester.widget<SwitchListTile>(interrupteur).value, isTrue);
      await tester.tap(interrupteur);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(interrupteur).value, isFalse);
      expect(prefs.getBool(EnvoiRapports.cle), isFalse);
    });

    testWidgets('sans adresse d\'envoi, il n\'est pas proposé', (tester) async {
      await monter(tester, await preferences({}), '');
      expect(interrupteur, findsNothing);
    });

    testWidgets('« Provoquer une erreur » lève une erreur non rattrapée', (
      tester,
    ) async {
      await monter(tester, await preferences({}), '');
      await tester.tap(find.text('Provoquer une erreur'));
      expect(tester.takeException(), isStateError);
    });
  });
}
