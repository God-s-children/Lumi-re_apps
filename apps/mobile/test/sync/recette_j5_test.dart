// LUM-149 : la recette de J5 sans appareil, pour la CI et les postes.
//
// Même scénario que sur l'émulateur (integration_test/j5_recette_test.dart).
// Il faut l'API d'essai : voir sync_bout_en_bout_test.dart.
import 'dart:io';

import '../../integration_test/j5_recette_test.dart';

void main() => recetteJ5(Platform.environment['API_ESSAI'] ?? '');
