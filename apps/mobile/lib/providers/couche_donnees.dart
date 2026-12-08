import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_layer.dart';
import '../data/open_data_layer.dart';

part 'couche_donnees.g.dart';

/// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
/// usage et gardée pour toute la durée de l'application.
@Riverpod(keepAlive: true)
Future<DataLayer> coucheDonnees(Ref ref) async {
  final donnees = await openDataLayer();
  ref.onDispose(donnees.close);
  return donnees;
}
