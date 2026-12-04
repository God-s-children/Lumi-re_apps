import 'package:corpus_tools/corpus_tools.dart';
import 'package:test/test.dart';

void main() {
  test("l'aide de la ligne de commande se charge", () {
    expect(usage, contains('corpus_tools'));
  });
}
