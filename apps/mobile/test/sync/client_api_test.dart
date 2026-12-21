import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/sync/client_api.dart';
import 'package:lumiere/sync/service_sync.dart';

void main() {
  test('un envoi refusé (401) demande un rafraîchissement', () {
    expect(() => lireEnvoi(401, ''), throwsA(isA<SyncNonAutorise>()));
  });

  test('une page d\'événements est lue', () {
    final page = lirePage(
      200,
      '{"evenements":[{"event_id":"a"}],"prochainSeq":3,"encore":false}',
    );
    expect(page.prochainSeq, 3);
    expect(page.encore, isFalse);
    expect(page.evenements.single['event_id'], 'a');
  });
}
