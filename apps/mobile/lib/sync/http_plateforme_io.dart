import 'package:http/http.dart' as http;

/// Le client HTTP de l'application, hors du navigateur.
http.Client clientHttpPlateforme() => http.Client();
