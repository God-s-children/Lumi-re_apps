/// Met à jour `test/golden/*.json` (LUM-052 / GEN-11).
///
/// N'écrit que si `generatorVersion` a changé par rapport aux fichiers
/// existants (ou s'ils sont absents). Usage :
/// `dart run tool/update_golden.dart`
library;

import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;

import '../test/golden/golden_support.dart';

Future<void> main(List<String> args) async {
  final dir = Directory(p.join('test', 'golden'));
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }

  var anyExisting = false;
  var allSameVersion = true;
  final patrons = PatternId.values.where((p) => !p.isPreparedBank);
  for (final pattern in patrons) {
    final file = File(p.join(dir.path, goldenFileName(pattern)));
    if (!file.existsSync()) {
      allSameVersion = false;
      continue;
    }
    anyExisting = true;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final stored = json['generatorVersion'] as String?;
    if (stored != generatorVersion) {
      allSameVersion = false;
    }
  }

  if (anyExisting && allSameVersion) {
    stderr.writeln(
      'Refus : generatorVersion est déjà « $generatorVersion » dans les '
      'goldens. Incrémentez generatorVersion avant de régénérer.',
    );
    exitCode = 1;
    return;
  }

  for (final pattern in patrons) {
    stderr.writeln('Génération ${pattern.name}…');
    final golden = await buildGolden(pattern);
    final file = File(p.join(dir.path, goldenFileName(pattern)));
    const encoder = JsonEncoder.withIndent('  ');
    file.writeAsStringSync('${encoder.convert(golden.toJson())}\n');
    stderr.writeln('  → ${file.path} (${golden.entries.length})');
  }
  stderr.writeln('OK (generatorVersion=$generatorVersion).');
}
