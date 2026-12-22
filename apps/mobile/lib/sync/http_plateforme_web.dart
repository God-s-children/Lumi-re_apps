import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

/// Sur le Web, le jeton de rafraîchissement est dans un cookie que
/// l'application ne peut pas lire : le navigateur doit le joindre.
http.Client clientHttpPlateforme() => BrowserClient()..withCredentials = true;
