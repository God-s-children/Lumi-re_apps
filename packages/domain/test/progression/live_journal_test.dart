import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

import '../support/journal_builder.dart';

void main() {
  late JournalBuilder j;

  setUp(() => j = JournalBuilder());

  test(
    'open charge une fois ; append met à jour sans relire le magasin',
    () async {
      final store = InMemoryEventStore([
        j.answer(['Mark.1.1'], when: at(0)),
      ]);
      final live = await LiveJournal.open(store);
      expect(live.state.book('Mark').seen.keys, {'Mark.1.1'});

      await live.append(j.answer(['Mark.1.2'], when: at(1)));
      expect(live.state.book('Mark').seen.keys, {'Mark.1.1', 'Mark.1.2'});
      expect(
        live.state,
        projectJournal(await store.all()),
        reason: 'identique à une reprojection complète',
      );
    },
  );

  test('append d’un eventId déjà connu ne change rien', () async {
    final e = j.answer(['Mark.1.1'], when: at(0));
    final live = await LiveJournal.open(InMemoryEventStore([e]));
    final avant = live.state;
    expect(await live.append(e), isFalse);
    expect(live.state, avant);
  });

  test('appendAll (import) reprojette une fois si ajout', () async {
    final premier = j.answer(['Mark.1.1'], when: at(0));
    final live = await LiveJournal.open(InMemoryEventStore([premier]));
    expect(
      await live.appendAll([
        premier,
        j.answer(['Mark.1.2'], when: at(1)),
      ]),
      1,
    );
    expect(live.state.book('Mark').seen.keys, {'Mark.1.1', 'Mark.1.2'});
  });
}
