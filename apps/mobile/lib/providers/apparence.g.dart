// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apparence.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les préférences légères (SharedPreferences, feuille de route : « pour les
/// préférences légères »), lues une fois au démarrage dans `main`.
///
/// `null` quand elles manquent (un test qui ne les fournit pas, un
/// navigateur qui les refuse) : les choix restent alors en mémoire jusqu'à
/// la fermeture.

@ProviderFor(preferences)
final preferencesProvider = PreferencesProvider._();

/// Les préférences légères (SharedPreferences, feuille de route : « pour les
/// préférences légères »), lues une fois au démarrage dans `main`.
///
/// `null` quand elles manquent (un test qui ne les fournit pas, un
/// navigateur qui les refuse) : les choix restent alors en mémoire jusqu'à
/// la fermeture.

final class PreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences?,
          SharedPreferences?,
          SharedPreferences?
        >
    with $Provider<SharedPreferences?> {
  /// Les préférences légères (SharedPreferences, feuille de route : « pour les
  /// préférences légères »), lues une fois au démarrage dans `main`.
  ///
  /// `null` quand elles manquent (un test qui ne les fournit pas, un
  /// navigateur qui les refuse) : les choix restent alors en mémoire jusqu'à
  /// la fermeture.
  PreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences? create(Ref ref) {
    return preferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences?>(value),
    );
  }
}

String _$preferencesHash() => r'0c2945491e1661d22ab0b339a0c6987ef4445a7d';

/// Le thème choisi dans les paramètres (LUM-102) : comme l'appareil, jour
/// ou nuit. Gardé d'une ouverture à l'autre.

@ProviderFor(ChoixTheme)
final choixThemeProvider = ChoixThemeProvider._();

/// Le thème choisi dans les paramètres (LUM-102) : comme l'appareil, jour
/// ou nuit. Gardé d'une ouverture à l'autre.
final class ChoixThemeProvider
    extends $NotifierProvider<ChoixTheme, ThemeMode> {
  /// Le thème choisi dans les paramètres (LUM-102) : comme l'appareil, jour
  /// ou nuit. Gardé d'une ouverture à l'autre.
  ChoixThemeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'choixThemeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$choixThemeHash();

  @$internal
  @override
  ChoixTheme create() => ChoixTheme();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$choixThemeHash() => r'cc1509f9033fc562a1139198c4c4db21c0d77468';

/// Le thème choisi dans les paramètres (LUM-102) : comme l'appareil, jour
/// ou nuit. Gardé d'une ouverture à l'autre.

abstract class _$ChoixTheme extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Vrai dans l'application lancée par `main` : la lumière de l'accueil
/// bouge sans fin. Faux ailleurs, en particulier dans les tests, qui
/// attendent que l'écran ne bouge plus : la scène y reste une image fixe.

@ProviderFor(mouvementContinu)
final mouvementContinuProvider = MouvementContinuProvider._();

/// Vrai dans l'application lancée par `main` : la lumière de l'accueil
/// bouge sans fin. Faux ailleurs, en particulier dans les tests, qui
/// attendent que l'écran ne bouge plus : la scène y reste une image fixe.

final class MouvementContinuProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Vrai dans l'application lancée par `main` : la lumière de l'accueil
  /// bouge sans fin. Faux ailleurs, en particulier dans les tests, qui
  /// attendent que l'écran ne bouge plus : la scène y reste une image fixe.
  MouvementContinuProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mouvementContinuProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mouvementContinuHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return mouvementContinu(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$mouvementContinuHash() => r'a3c51ed5bb5a200560eb9d840a04b7fb38d4dfda';

/// La [TailleTexte] choisie, gardée d'une ouverture à l'autre.

@ProviderFor(ChoixTaille)
final choixTailleProvider = ChoixTailleProvider._();

/// La [TailleTexte] choisie, gardée d'une ouverture à l'autre.
final class ChoixTailleProvider
    extends $NotifierProvider<ChoixTaille, TailleTexte> {
  /// La [TailleTexte] choisie, gardée d'une ouverture à l'autre.
  ChoixTailleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'choixTailleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$choixTailleHash();

  @$internal
  @override
  ChoixTaille create() => ChoixTaille();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TailleTexte value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TailleTexte>(value),
    );
  }
}

String _$choixTailleHash() => r'76fdafae9f2c9969ca81f66783ffb8e98fd6c7cb';

/// La [TailleTexte] choisie, gardée d'une ouverture à l'autre.

abstract class _$ChoixTaille extends $Notifier<TailleTexte> {
  TailleTexte build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TailleTexte, TailleTexte>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TailleTexte, TailleTexte>,
              TailleTexte,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Vrai une fois l'introduction vue (LUM-102). Sans préférences, elle ne
/// pourrait pas être retenue et reviendrait à chaque ouverture : on la passe.

@ProviderFor(IntroVue)
final introVueProvider = IntroVueProvider._();

/// Vrai une fois l'introduction vue (LUM-102). Sans préférences, elle ne
/// pourrait pas être retenue et reviendrait à chaque ouverture : on la passe.
final class IntroVueProvider extends $NotifierProvider<IntroVue, bool> {
  /// Vrai une fois l'introduction vue (LUM-102). Sans préférences, elle ne
  /// pourrait pas être retenue et reviendrait à chaque ouverture : on la passe.
  IntroVueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'introVueProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$introVueHash();

  @$internal
  @override
  IntroVue create() => IntroVue();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$introVueHash() => r'7ed3eaecd793d8be853fa1d0e9708431c4568921';

/// Vrai une fois l'introduction vue (LUM-102). Sans préférences, elle ne
/// pourrait pas être retenue et reviendrait à chaque ouverture : on la passe.

abstract class _$IntroVue extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
