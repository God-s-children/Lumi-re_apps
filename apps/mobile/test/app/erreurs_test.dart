// LUM-090 : gestion d'erreurs globale et bouton « Signaler ».
import 'dart:async';
import 'dart:ui' show SemanticsAction, SemanticsActionEvent;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/app.dart';
import 'package:lumiere/providers/erreur_globale.dart';
import 'package:lumiere/ui/screens/ecran_erreur.dart';

void main() {
  testWidgets("une erreur affiche l'écran « Un problème est survenu »", (
    tester,
  ) async {
    final conteneur = ProviderContainer();
    addTearDown(conteneur.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: conteneur,
        child: const LumiereApp(),
      ),
    );
    await tester.pumpAndSettle();

    conteneur.read(erreurGlobaleProvider.notifier).signaler(StateError('x'));
    await tester.pumpAndSettle();
    expect(find.text('Un problème est survenu'), findsOneWidget);
    expect(find.text('Signaler'), findsOneWidget);

    await tester.tap(find.text("Revenir à l'accueil"));
    await tester.pumpAndSettle();
    expect(conteneur.read(erreurGlobaleProvider), isNull);
    expect(find.text('Choisir un livre'), findsOneWidget);
  });

  test('installerGestionErreurs relaie les erreurs de Flutter', () async {
    final avant = FlutterError.onError;
    addTearDown(() => FlutterError.onError = avant);
    FlutterError.onError = (_) {}; // pas d'échec du test pour l'erreur voulue
    final conteneur = ProviderContainer();
    addTearDown(conteneur.dispose);

    installerGestionErreurs(conteneur);
    final erreur = StateError('pendant la construction');
    FlutterError.onError!(FlutterErrorDetails(exception: erreur));
    expect(conteneur.read(erreurGlobaleProvider), isNull, reason: 'différé');
    await Future<void>.delayed(Duration.zero);
    expect(conteneur.read(erreurGlobaleProvider), same(erreur));
  });

  test(
    "une erreur silencieuse de Flutter n'affiche pas l'écran d'erreur",
    () async {
      final avant = FlutterError.onError;
      addTearDown(() => FlutterError.onError = avant);
      FlutterError.onError = (_) {};
      final conteneur = ProviderContainer();
      addTearDown(conteneur.dispose);

      installerGestionErreurs(conteneur);
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('image'), silent: true),
      );
      await Future<void>.delayed(Duration.zero);
      expect(conteneur.read(erreurGlobaleProvider), isNull);
    },
  );

  test('sur le Web, une erreur asynchrone non rattrapée affiche l\'écran '
      'd\'erreur (LUM-113)', () async {
    final avant = FlutterError.onError;
    final relaisAvant = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = avant;
      PlatformDispatcher.instance.onError = relaisAvant;
    });
    final conteneur = ProviderContainer();
    addTearDown(conteneur.dispose);
    final erreur = StateError('réponse non enregistrée');

    lancerAvecGarde(web: true, () async {
      installerGestionErreurs(conteneur);
      // Comme un bouton dont l'action échoue : personne ne l'attend.
      unawaited(Future<void>.delayed(Duration.zero, () => throw erreur));
    });
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(conteneur.read(erreurGlobaleProvider), same(erreur));
  });

  test('sur le Web, l\'erreur d\'un bouton touché au lecteur d\'écran affiche '
      'l\'écran d\'erreur (LUM-107)', () async {
    final repartiteur = PlatformDispatcher.instance;
    final avant = FlutterError.onError;
    final relaisAvant = repartiteur.onError;
    final actionAvant = repartiteur.onSemanticsActionEvent;
    addTearDown(() {
      FlutterError.onError = avant;
      repartiteur
        ..onError = relaisAvant
        ..onSemanticsActionEvent = actionAvant;
    });
    final conteneur = ProviderContainer();
    addTearDown(conteneur.dispose);
    final erreur = StateError('bouton');
    repartiteur.onSemanticsActionEvent = (_) => throw erreur;

    lancerAvecGarde(web: true, () async {
      installerGestionErreurs(conteneur, web: true);
      // Comme le moteur Web : appelé directement, déjà dans notre zone.
      repartiteur.onSemanticsActionEvent!(
        const SemanticsActionEvent(
          type: SemanticsAction.tap,
          viewId: 0,
          nodeId: 0,
        ),
      );
    });
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(conteneur.read(erreurGlobaleProvider), same(erreur));
  });

  test('le lien « Signaler » code les espaces en %20, pas en +', () {
    final lien = lienSignalement(sujet: 'un problème', corps: 'a b\nc');
    expect(lien.scheme, 'mailto');
    expect(lien.toString(), contains('subject=un%20probl%C3%A8me'));
    expect(lien.toString(), contains('body=a%20b%0Ac'));
    expect(lien.toString(), isNot(contains('+')));
  });
}
