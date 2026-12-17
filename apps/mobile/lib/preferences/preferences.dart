import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Réglages locaux (LUM-102) : taille du texte, thème, rapports de
/// plantage, et le fait que l'introduction a déjà été vue.
class Preferences {
  const Preferences({
    required this.echelleTexte,
    required this.theme,
    required this.rapports,
    required this.introVue,
  });

  static const defaut = Preferences(
    echelleTexte: 1,
    theme: ThemeMode.system,
    rapports: true,
    introVue: false,
  );

  /// 1, 1,5 ou 2 (200 %).
  final double echelleTexte;
  final ThemeMode theme;

  /// « Envoyer les rapports de plantage », activé par défaut (LUM-107).
  final bool rapports;
  final bool introVue;

  Preferences copyWith({
    double? echelleTexte,
    ThemeMode? theme,
    bool? rapports,
    bool? introVue,
  }) => Preferences(
    echelleTexte: echelleTexte ?? this.echelleTexte,
    theme: theme ?? this.theme,
    rapports: rapports ?? this.rapports,
    introVue: introVue ?? this.introVue,
  );
}

/// `null` tant que les réglages ne sont pas lus.
class PreferencesNotifier extends Notifier<Preferences?> {
  static const _texte = 'echelle_texte';
  static const _theme = 'theme';
  static const _rapports = 'rapports';
  static const _intro = 'intro_vue';

  SharedPreferences? _prefs;

  @override
  Preferences? build() {
    _charger();
    return null;
  }

  Future<void> _charger() async {
    final SharedPreferences prefs;
    try {
      // Dans un test, le canal ne répond pas : on n'attend pas indéfiniment,
      // sinon l'écran de chargement ne se stabilise jamais.
      prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
    } on Object {
      // Hors d'une application (tests) : pas d'introduction forcée.
      state = Preferences.defaut.copyWith(introVue: true);
      return;
    }
    _prefs = prefs;
    final echelle = prefs.getDouble(_texte) ?? 1;
    state = Preferences(
      echelleTexte: _echelle(echelle),
      theme: _themeDe(prefs.getString(_theme)),
      rapports: prefs.getBool(_rapports) ?? true,
      introVue: prefs.getBool(_intro) ?? false,
    );
  }

  Future<void> _ecrire(Preferences suivantes) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    state = suivantes;
    await prefs.setDouble(_texte, suivantes.echelleTexte);
    await prefs.setString(_theme, suivantes.theme.name);
    await prefs.setBool(_rapports, suivantes.rapports);
    await prefs.setBool(_intro, suivantes.introVue);
  }

  Future<void> echelleTexte(double valeur) => _ecrire(
    (state ?? Preferences.defaut).copyWith(echelleTexte: _echelle(valeur)),
  );

  Future<void> theme(ThemeMode mode) =>
      _ecrire((state ?? Preferences.defaut).copyWith(theme: mode));

  Future<void> rapports(bool valeur) =>
      _ecrire((state ?? Preferences.defaut).copyWith(rapports: valeur));

  Future<void> introVue() =>
      _ecrire((state ?? Preferences.defaut).copyWith(introVue: true));
}

final preferencesProvider = NotifierProvider<PreferencesNotifier, Preferences?>(
  PreferencesNotifier.new,
);

double _echelle(double valeur) {
  if (valeur >= 1.75) return 2;
  if (valeur >= 1.25) return 1.5;
  return 1;
}

ThemeMode _themeDe(String? nom) => switch (nom) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

/// Où envoyer quelqu'un qui ouvre l'application pour la première fois.
///
/// `null` si rien ne change. L'introduction ne s'affiche qu'une fois
/// (LUM-102).
String? redirectionIntro({
  required bool charge,
  required bool introVue,
  required String chemin,
}) {
  if (!charge || introVue || chemin == '/intro') return null;
  return '/intro';
}
