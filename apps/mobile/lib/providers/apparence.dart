import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'apparence.g.dart';

/// Les préférences légères (SharedPreferences, feuille de route : « pour les
/// préférences légères »), lues une fois au démarrage dans `main`.
///
/// `null` quand elles manquent (un test qui ne les fournit pas, un
/// navigateur qui les refuse) : les choix restent alors en mémoire jusqu'à
/// la fermeture.
@Riverpod(keepAlive: true)
SharedPreferences? preferences(Ref ref) => null;

/// Le thème choisi dans les paramètres (LUM-102) : comme l'appareil, jour
/// ou nuit. Gardé d'une ouverture à l'autre.
@Riverpod(keepAlive: true)
class ChoixTheme extends _$ChoixTheme {
  static const cle = 'theme';

  @override
  ThemeMode build() {
    final valeur = ref.watch(preferencesProvider)?.getString(cle);
    return ThemeMode.values.asNameMap()[valeur] ?? ThemeMode.system;
  }

  Future<void> choisir(ThemeMode mode) async {
    state = mode;
    await ref.read(preferencesProvider)?.setString(cle, mode.name);
  }
}

/// Vrai dans l'application lancée par `main` : la lumière de l'accueil
/// bouge sans fin. Faux ailleurs, en particulier dans les tests, qui
/// attendent que l'écran ne bouge plus : la scène y reste une image fixe.
@Riverpod(keepAlive: true)
bool mouvementContinu(Ref ref) => false;

/// La taille du texte choisie dans les paramètres (LUM-102). Elle s'ajoute
/// au réglage de l'appareil.
enum TailleTexte {
  normale(1),
  grande(1.3),
  tresGrande(1.6);

  const TailleTexte(this.facteur);

  final double facteur;

  /// Au-delà du double, les écrans ne sont plus prévus pour. Un appareil
  /// réglé plus grand encore garde son réglage.
  static const double maximum = 2;

  /// L'échelle à appliquer, d'après celle de l'appareil.
  TextScaler appliquer(TextScaler appareil) {
    if (this == normale) return appareil;
    // Android agrandit moins les grands caractères que les petits : on part
    // de l'agrandissement du texte courant.
    final reglage = appareil.scale(16) / 16;
    return TextScaler.linear(
      math.max(reglage, math.min(reglage * facteur, maximum)),
    );
  }
}

/// La [TailleTexte] choisie, gardée d'une ouverture à l'autre.
@Riverpod(keepAlive: true)
class ChoixTaille extends _$ChoixTaille {
  static const cle = 'tailleTexte';

  @override
  TailleTexte build() {
    final valeur = ref.watch(preferencesProvider)?.getString(cle);
    return TailleTexte.values.asNameMap()[valeur] ?? TailleTexte.normale;
  }

  Future<void> choisir(TailleTexte taille) async {
    state = taille;
    await ref.read(preferencesProvider)?.setString(cle, taille.name);
  }
}

/// Vrai une fois l'introduction vue (LUM-102). Sans préférences, elle ne
/// pourrait pas être retenue et reviendrait à chaque ouverture : on la passe.
@Riverpod(keepAlive: true)
class IntroVue extends _$IntroVue {
  static const cle = 'introVue';

  @override
  bool build() {
    final preferences = ref.watch(preferencesProvider);
    return preferences == null || (preferences.getBool(cle) ?? false);
  }

  Future<void> marquer() async {
    state = true;
    await ref.read(preferencesProvider)?.setBool(cle, true);
  }
}
