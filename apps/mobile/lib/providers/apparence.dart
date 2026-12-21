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
