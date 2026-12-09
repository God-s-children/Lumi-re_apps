import 'dart:io';

import 'package:path/path.dart' as p;

/// Lecture d'un golden versionné (VM).
String? readGoldenFile(String patternName) {
  final file = File(p.join('test', 'golden', '$patternName.json'));
  if (!file.existsSync()) return null;
  return file.readAsStringSync();
}
