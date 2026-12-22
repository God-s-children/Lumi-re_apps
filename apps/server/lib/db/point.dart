import 'package:postgres/postgres.dart';

/// Point PostgreSQL lu dans `DATABASE_URL`.
///
/// Le nom d'utilisateur et le mot de passe sont décodés : une URL de
/// production peut contenir `%40` ou d'autres caractères encodés.
Endpoint pointDepuisUrl(String url) {
  final uri = Uri.parse(url);
  final identifiants = uri.userInfo.split(':');
  return Endpoint(
    host: uri.host,
    port: uri.hasPort ? uri.port : 5432,
    database: uri.pathSegments.isEmpty ? 'lumiere' : uri.pathSegments.first,
    username: Uri.decodeComponent(identifiants.first),
    password: Uri.decodeComponent(identifiants.skip(1).join(':')),
  );
}
