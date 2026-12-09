import 'dart:io';

import 'package:domain/domain.dart';

/// Régénère `test/determinisme/prng_reference.dart` (LUM-042).
void main() {
  final g = Prng(0xC0FFEE);
  final vals = [for (var i = 0; i < 10000; i++) g.nextUint32()];
  final out = File('test/determinisme/prng_reference.dart');
  out.parent.createSync(recursive: true);
  final buf = StringBuffer()
    ..writeln(
      '// Généré par tool/gen_prng_reference.dart — ne pas éditer à la main.',
    )
    ..writeln(
      '// Suite Mulberry32, graine 0xC0FFEE, 10 000 nextUint32 (LUM-042).',
    )
    ..writeln('const List<int> prngReferenceUint32 = [');
  for (var i = 0; i < vals.length; i += 8) {
    final chunk = vals.sublist(i, (i + 8).clamp(0, vals.length));
    buf.writeln('  ${chunk.join(', ')},');
  }
  buf.writeln('];');
  out.writeAsStringSync(buf.toString());
  stdout.writeln('Écrit ${out.path} (${vals.length} valeurs).');
  stdout.writeln('Premiers: ${vals.take(8).toList()}');
  stdout.writeln(
    'seriesSeed='
    '${seriesSeed(profileId: 'p1', bookId: 'Mark', level: 1, kind: SeriesKind.discovery, index: 0)}',
  );
}
