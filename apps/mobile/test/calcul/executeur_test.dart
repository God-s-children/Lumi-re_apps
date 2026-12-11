// LUM-093 : l'exécuteur des calculs lourds et l'état de chargement.
import 'dart:async';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/providers/calcul.dart';

int carre(int n) => n * n;

Never echec(String message) => throw StateError(message);

/// Le nom de l'isolat où tourne le calcul.
String isolat(void _) => Isolate.current.debugName ?? '';

Future<int> lent(int n) async {
  await Future<void>.delayed(const Duration(milliseconds: 50));
  return n;
}

/// Un exécuteur dont le test décide quand le calcul se termine.
class ExecuteurTenu implements Executeur {
  final Completer<void> porte = Completer();

  @override
  Future<R> executer<Q, R>(Calcul<Q, R> calcul, Q argument) async {
    await porte.future;
    return calcul(argument);
  }

  @override
  bool get partageLeFil => false;
}

void main() {
  group('exécuteur de la plateforme (VM : comme Android)', () {
    final executeur = executeurDeLaPlateforme();

    test('rend le résultat du calcul', () async {
      expect(await executeur.executer(carre, 12), 144);
      expect(await executeur.executer(lent, 7), 7);
    });

    test('le calcul tourne dans un autre isolat', () async {
      expect(executeur.partageLeFil, isFalse);
      expect(
        await executeur.executer(isolat, null),
        isNot(Isolate.current.debugName),
      );
    });

    test('une erreur du calcul revient à l\'appelant', () async {
      await expectLater(
        executeur.executer(echec, 'cassé'),
        throwsA(isA<StateError>().having((e) => e.message, 'message', 'cassé')),
      );
    });

    test('le fil d\'interface reste libre pendant le calcul', () async {
      // Pendant un calcul de 50 ms dans l'autre isolat, les minuteries de
      // ce fil continuent de sonner.
      var tours = 0;
      final minuterie = Timer.periodic(
        const Duration(milliseconds: 5),
        (_) => tours++,
      );
      await executeur.executer(lent, 1);
      minuterie.cancel();
      expect(tours, greaterThanOrEqualTo(3));
    });
  });

  group('ExecuteurDirect', () {
    test('calcule sur place', () async {
      const executeur = ExecuteurDirect();
      expect(await executeur.executer(carre, 5), 25);
      expect(
        await executeur.executer(isolat, null),
        Isolate.current.debugName ?? '',
      );
    });
  });

  group('ExecuteurSuivi', () {
    test('prévient au début et à la fin', () async {
      final journal = <String>[];
      final executeur = ExecuteurSuivi(
        const ExecuteurDirect(),
        debut: () => journal.add('début'),
        fin: () => journal.add('fin'),
      );
      expect(await executeur.executer(carre, 3), 9);
      expect(journal, ['début', 'fin']);
    });

    test('prévient de la fin même si le calcul échoue', () async {
      var enCours = 0;
      final executeur = ExecuteurSuivi(
        const ExecuteurDirect(),
        debut: () => enCours++,
        fin: () => enCours--,
      );
      await expectLater(executeur.executer(echec, 'x'), throwsStateError);
      expect(enCours, 0);
    });
  });

  group('état de chargement (calculEnCoursProvider)', () {
    test('vrai pendant le calcul, faux avant et après', () async {
      final conteneur = ProviderContainer();
      addTearDown(conteneur.dispose);
      expect(conteneur.read(calculEnCoursProvider), isFalse);

      final calcul = conteneur.read(executeurProvider).executer(lent, 1);
      expect(conteneur.read(calculEnCoursProvider), isTrue);
      await calcul;
      expect(conteneur.read(calculEnCoursProvider), isFalse);
    });

    test('deux calculs : vrai jusqu\'à la fin du dernier', () async {
      final tenu = ExecuteurTenu();
      final conteneur = ProviderContainer();
      addTearDown(conteneur.dispose);
      final suivi = conteneur.read(calculsEnCoursProvider.notifier);
      final executeur = ExecuteurSuivi(
        tenu,
        debut: suivi.debut,
        fin: suivi.fin,
      );
      final rapide = const ExecuteurSuivi(
        ExecuteurDirect(),
        debut: _rien,
        fin: _rien,
      );
      expect(await rapide.executer(carre, 2), 4);

      final a = executeur.executer(carre, 2);
      final b = executeur.executer(carre, 3);
      expect(conteneur.read(calculsEnCoursProvider), 2);
      tenu.porte.complete();
      expect(await Future.wait([a, b]), [4, 9]);
      expect(conteneur.read(calculEnCoursProvider), isFalse);
    });

    test('après une erreur, l\'état revient à faux', () async {
      final conteneur = ProviderContainer();
      addTearDown(conteneur.dispose);
      await expectLater(
        conteneur.read(executeurProvider).executer(echec, 'x'),
        throwsStateError,
      );
      expect(conteneur.read(calculEnCoursProvider), isFalse);
    });
  });
}

void _rien() {}
