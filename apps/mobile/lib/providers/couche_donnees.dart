import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_layer.dart';
import '../data/open_data_layer.dart';

part 'couche_donnees.g.dart';

/// Vrai là où les pages attendent les données derrière un écran de
/// chargement : sur le Web, qui télécharge le corpus au premier démarrage.
final attendreDonneesProvider = Provider<bool>((ref) => kIsWeb);

/// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
/// usage et gardée pour toute la durée de l'application.
@Riverpod(keepAlive: true)
Future<DataLayer> coucheDonnees(Ref ref) async {
  final donnees = await openDataLayer();
  ref.onDispose(donnees.close);
  return donnees;
}
