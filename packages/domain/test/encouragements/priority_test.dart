// LUM-083 : plusieurs événements ensemble, 2 messages au plus, dans l'ordre
// palier, niveau ouvert, série, niveau terminé (section 4.6 a).
import 'package:domain/domain.dart';
import 'package:test/test.dart';

EncouragementMessage generique(EncouragementTrigger t) => EncouragementMessage(
  id: '${t.name}_01',
  trigger: t,
  text: 'Message ${t.name}.',
  reviewedBy: 'Relecteur',
  reviewedOn: '2026-12-07',
  active: true,
);

EncouragementContext contexte(EncouragementTrigger t) =>
    EncouragementContext(trigger: t, eventId: 'fin-de-serie');

void main() {
  final moteur = BankEncouragementEngine([
    for (final t in EncouragementTrigger.values) generique(t),
  ]);

  test('fin de série + palier + niveau ouvert : palier et niveau ouvert', () {
    final messages = moteur.selectForEvents([
      contexte(EncouragementTrigger.seriesPassed),
      contexte(EncouragementTrigger.levelUnlocked),
      contexte(EncouragementTrigger.coverageMilestone),
    ], const []);
    expect(messages.map((m) => m.trigger), [
      EncouragementTrigger.coverageMilestone,
      EncouragementTrigger.levelUnlocked,
    ]);
  });

  test('série et niveau terminé : la série passe avant', () {
    final messages = moteur.selectForEvents([
      contexte(EncouragementTrigger.levelCompleted),
      contexte(EncouragementTrigger.seriesFailed),
    ], const []);
    expect(messages.map((m) => m.trigger), [
      EncouragementTrigger.seriesFailed,
      EncouragementTrigger.levelCompleted,
    ]);
  });

  test('jamais plus de 2 messages', () {
    final messages = moteur.selectForEvents([
      for (final t in EncouragementTrigger.values) contexte(t),
    ], const []);
    expect(messages, hasLength(maxEncouragementsAtOnce));
  });

  test('un seul événement : un seul message', () {
    expect(
      moteur.selectForEvents([
        contexte(EncouragementTrigger.seriesPassed),
      ], const []),
      hasLength(1),
    );
  });

  test('l\'ordre de priorité couvre tous les déclencheurs', () {
    expect(triggerPriority.toSet(), EncouragementTrigger.values.toSet());
  });
}
