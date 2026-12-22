import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_layer.dart';
import '../data/open_data_layer.dart';
import 'onglet.dart';

part 'couche_donnees.g.dart';

/// Comment ouvrir la couche de données ; remplacé dans les tests.
final ouvrirDonneesProvider = Provider<Future<DataLayer> Function()>(
  (ref) => openDataLayer,
);

/// Vrai là où les pages attendent les données derrière un écran de
/// chargement : sur le Web, qui télécharge le corpus au premier démarrage.
final attendreDonneesProvider = Provider<bool>((ref) => kIsWeb);

/// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
/// usage et gardée pour toute la durée de l'application.
///
/// Sur le Web, elle attend que cet onglet soit l'onglet actif, et se ferme
/// s'il ne l'est plus (LUM-113).
@Riverpod(keepAlive: true)
Future<DataLayer> coucheDonnees(Ref ref) async {
  if (ref.watch(ongletActifProvider) != true) {
    return Completer<DataLayer>().future;
  }
  final donnees = await ref.read(ouvrirDonneesProvider)();
  // La place a été prise pendant l'ouverture : personne ne la fermerait.
  if (!ref.mounted) {
    await donnees.close();
    return donnees;
  }
  ref.onDispose(donnees.close);
  return donnees;
}
