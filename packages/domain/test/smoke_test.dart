import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('le paquet domain se charge', () {
    expect(domainVersion, isNotEmpty);
  });
}
