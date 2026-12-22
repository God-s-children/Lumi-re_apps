import 'package:serveur/db/point.dart';
import 'package:test/test.dart';

void main() {
  test('DATABASE_URL décode l\'utilisateur et le mot de passe', () {
    final point = pointDepuisUrl(
      'postgres://lumi%40ere:p%40ss%3Aword@localhost:54329/lumiere',
    );
    expect(point.username, 'lumi@ere');
    expect(point.password, 'p@ss:word');
    expect(point.host, 'localhost');
    expect(point.port, 54329);
    expect(point.database, 'lumiere');
  });
}
