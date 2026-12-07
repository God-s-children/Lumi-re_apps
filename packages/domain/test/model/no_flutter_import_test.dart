// LUM-040 (principe PR-4) : le paquet domain n'importe ni Flutter ni Drift.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('aucun import de package:flutter ni de package:drift dans lib/', () {
    // `dart test` s'exécute depuis packages/domain.
    final fichiers = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(fichiers, isNotEmpty);
    final interdit = RegExp(
      r'''^\s*(import|export)\s+['"]package:(flutter|drift)[/_]''',
      multiLine: true,
    );
    final fautifs = [
      for (final f in fichiers)
        if (interdit.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(fautifs, isEmpty);
  });

  test('pubspec.yaml ne dépend ni de Flutter ni de Drift', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('flutter')));
    expect(pubspec, isNot(contains('drift')));
  });
}
