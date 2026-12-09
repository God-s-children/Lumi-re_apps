// LUM-071 : propriétés de la projection, sur des journaux aléatoires (graines
// fixes, comme les autres tests de propriétés du dépôt) :
// - l'ordre d'arrivée ne change rien ;
// - l'incrémental égale le complet, même avec des événements en retard ;
// - le pourcentage ne diminue jamais sans remise à zéro.
import 'dart:math';

import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/journal_builder.dart';

/// Un journal aléatoire de [n] événements sur deux livres.
List<JournalEvent> journalAleatoire(Random r, int n, {bool resets = true}) {
  final marc = JournalBuilder();
  final gen = JournalBuilder(bookId: 'Gen');
  return [
    for (var i = 0; i < n; i++)
      () {
        final b = r.nextBool() ? marc : gen;
        final when = at(r.nextInt(30), r.nextInt(1440));
        final tirage = r.nextInt(100);
        if (resets && tirage < 3) return b.reset(when: when);
        if (tirage < 8) {
          return b.milestone([10, 25, 50, 75, 100][r.nextInt(5)], when: when);
        }
        if (tirage < 14) {
          return b.series(SeriesEventType.started, when: when);
        }
        return b.answer(
          [
            for (var k = 0; k <= r.nextInt(3); k++)
              '${b.bookId}.${1 + r.nextInt(2)}.${1 + r.nextInt(40)}',
          ],
          when: when,
          correct: r.nextBool(),
          level: 1 + r.nextInt(2),
        );
      }(),
  ];
}

void main() {
  final livres = {
    'Mark': facts(levels: 2, perLevel: 40),
    'Gen': facts(levels: 2, perLevel: 40, bookId: 'Gen'),
  };

  test('l\'ordre d\'arrivée ne change rien', () {
    for (var graine = 0; graine < 200; graine++) {
      final r = Random(graine);
      final journal = journalAleatoire(r, 60);
      final reference = projectJournal(journal);
      final melange = [...journal]..shuffle(r);
      expect(projectJournal(melange), reference, reason: 'graine $graine');
      // Les doublons (import d'une sauvegarde) ne changent rien non plus.
      expect(
        projectJournal([...melange, ...journal.take(10)]),
        reference,
        reason: 'graine $graine',
      );
    }
  });

  test('l\'incrémental égale le complet, dans n\'importe quel ordre', () {
    for (var graine = 0; graine < 200; graine++) {
      final r = Random(graine);
      final journal = journalAleatoire(r, 60);
      final melange = [...journal]..shuffle(r);
      expect(
        melange.fold(const UserState(), applyEvent),
        projectJournal(journal),
        reason: 'graine $graine',
      );
    }
  });

  test('le pourcentage ne diminue jamais sans remise à zéro', () {
    for (var graine = 0; graine < 200; graine++) {
      final r = Random(graine);
      final journal = journalAleatoire(r, 80, resets: false)
        ..sort(compareJournalEvents);
      var etat = const UserState();
      final avant = {for (final id in livres.keys) id: 0.0};
      for (final e in journal) {
        etat = applyEvent(etat, e);
        for (final MapEntry(key: id, value: f) in livres.entries) {
          final p = exactPercentage(etat.book(id), f);
          expect(p, greaterThanOrEqualTo(avant[id]!), reason: 'graine $graine');
          avant[id] = p;
        }
      }
    }
  });
}
