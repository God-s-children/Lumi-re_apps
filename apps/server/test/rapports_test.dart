// LUM-143 : un rapport d'erreur de l'API ne cite aucune donnée d'un joueur.
import 'dart:convert';

import 'package:sentry/sentry.dart';
import 'package:serveur/rapports.dart';
import 'package:test/test.dart';

/// Le message d'une erreur PostgreSQL recopie la valeur refusée.
class ErreurAvecAdresse implements Exception {
  @override
  String toString() => 'Key (email)=(marie@exemple.fr) already exists.';
}

/// Garde les octets qui seraient envoyés, pour ne rien laisser passer.
class FauxEnvoi implements Transport {
  final List<String> enveloppes = [];

  @override
  Future<SentryId?> send(SentryEnvelope envelope) async {
    final octets = await envelope
        .envelopeStream(SentryOptions())
        .expand((morceau) => morceau)
        .toList();
    enveloppes.add(utf8.decode(octets));
    return envelope.header.eventId;
  }
}

void main() {
  tearDown(Sentry.close);

  test(
    'le message de l\'erreur ne part pas, son type et sa pile oui',
    () async {
      final envoi = FauxEnvoi();
      await Sentry.init((o) {
        reglerSentry(o, 'https://cle@exemple.invalid/1');
        o.transport = envoi;
      });

      await Sentry.captureException(ErreurAvecAdresse());

      final texte = envoi.enveloppes.single;
      expect(texte, isNot(contains('marie')));
      expect(texte, isNot(contains('already exists')));
      expect(texte, contains('ErreurAvecAdresse'));
      expect(texte, contains('rapports_test.dart'));
    },
  );

  test('aucun autre champ ne passe', () {
    final texte = jsonEncode(
      filtrerRapport(
        SentryEvent(
          serverName: 'machine-lumiere',
          message: SentryMessage('marie@exemple.fr'),
          user: SentryUser(id: 'compte-42', ipAddress: '203.0.113.7'),
          breadcrumbs: [Breadcrumb(message: 'marie@exemple.fr')],
          tags: {'compte': 'compte-42'},
          request: SentryRequest(url: 'https://exemple.invalid/compte-42'),
          exceptions: [
            SentryException(
              type: 'ServerException',
              value: 'marie@exemple.fr',
              stackTrace: SentryStackTrace(
                frames: [
                  SentryStackFrame(
                    function: 'creer',
                    contextLine: 'marie@exemple.fr',
                    vars: {'email': 'marie@exemple.fr'},
                  ),
                ],
              ),
            ),
          ],
        ),
      ).toJson(),
    );
    for (final interdit in ['marie', 'compte-42', '203.0.113.7', 'machine']) {
      expect(texte, isNot(contains(interdit)));
    }
    expect(texte, contains('ServerException'));
    expect(texte, contains('creer'));
  });
}
