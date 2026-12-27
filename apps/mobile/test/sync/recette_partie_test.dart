// LUM-152 : une partie entière à quatre, pour la CI et les postes.
//
// Même scénario que sur l'émulateur (integration_test/partie_recette_test.dart).
// Il faut l'API d'essai : voir sync_bout_en_bout_test.dart.
import 'dart:io';

import '../../integration_test/partie_recette_test.dart';

void main() => recettePartie(Platform.environment['API_ESSAI'] ?? '');
