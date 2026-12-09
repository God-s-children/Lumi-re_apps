import 'dart:math';

/// Format d'un UUID v4 en minuscules.
final RegExp uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

final Random _random = Random.secure();

/// Un nouvel identifiant d'événement : UUID v4 aléatoire (LUM-070).
///
/// Aléatoire et non dérivé du contenu : deux réponses identiques sont deux
/// événements distincts. [random] sert seulement aux tests.
String newEventId({Random? random}) {
  final r = random ?? _random;
  final bytes = [for (var i = 0; i < 16; i++) r.nextInt(256)];
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // variante RFC 4122
  final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')]
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
