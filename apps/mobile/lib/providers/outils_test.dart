import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'outils_test.g.dart';

/// Vrai en mode debug, ou dans une version compilée avec
/// `--dart-define=LUMIERE_DIAGNOSTIC=true` (aperçus Web, LUM-103). Jamais
/// dans l'application publiée : les outils de test (LUM-094) n'y existent
/// pas.
const bool outilsDeTestActifs =
    kDebugMode || bool.fromEnvironment('LUMIERE_DIAGNOSTIC');

/// Avance de l'horloge de l'application sur l'heure réelle (LUM-094) : pour
/// voir, sans attendre, une révision arriver à échéance. Zéro hors des
/// tests. Elle n'est pas gardée : elle revient à zéro au redémarrage.
@Riverpod(keepAlive: true)
class DecalageHorloge extends _$DecalageHorloge {
  @override
  Duration build() => Duration.zero;

  void avancer(Duration duree) => state += duree;

  void remettre() => state = Duration.zero;
}

/// L'horloge de l'application, en temps universel : l'heure réelle, plus
/// le [DecalageHorloge]. Tout ce qui date un événement ou compte les
/// versets à revoir passe par elle.
@Riverpod(keepAlive: true)
DateTime Function() horloge(Ref ref) {
  final decalage = ref.watch(decalageHorlogeProvider);
  return () => DateTime.now().toUtc().add(decalage);
}

/// Ligne de grille imposée aux séries de découverte (1 à 10), ou `null`
/// pour celle du corpus (LUM-094) : pour faire apparaître les 7 patrons
/// sans jouer tous les niveaux.
@Riverpod(keepAlive: true)
class LigneDeGrilleForcee extends _$LigneDeGrilleForcee {
  @override
  int? build() => null;

  void choisir(int? ligne) => state = ligne;
}
