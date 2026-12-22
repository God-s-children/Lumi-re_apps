import 'dart:convert';

import 'package:sentry/sentry.dart';

/// Garde ce qui serait envoyé à Sentry, tel quel : les octets de
/// l'enveloppe, pas les objets, pour ne rien laisser passer.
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

  /// Le rapport lui-même : la troisième ligne de l'enveloppe.
  Map<String, Object?> rapport(int i) =>
      jsonDecode(enveloppes[i].split('\n')[2]) as Map<String, Object?>;
}

const adresseDEssai = 'https://cle@exemple.invalid/1';
