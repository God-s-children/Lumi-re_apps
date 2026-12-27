// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outils_test.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Avance de l'horloge de l'application sur l'heure réelle (LUM-094) : pour
/// voir, sans attendre, une révision arriver à échéance. Zéro hors des
/// tests. Elle n'est pas gardée : elle revient à zéro au redémarrage.

@ProviderFor(DecalageHorloge)
final decalageHorlogeProvider = DecalageHorlogeProvider._();

/// Avance de l'horloge de l'application sur l'heure réelle (LUM-094) : pour
/// voir, sans attendre, une révision arriver à échéance. Zéro hors des
/// tests. Elle n'est pas gardée : elle revient à zéro au redémarrage.
final class DecalageHorlogeProvider
    extends $NotifierProvider<DecalageHorloge, Duration> {
  /// Avance de l'horloge de l'application sur l'heure réelle (LUM-094) : pour
  /// voir, sans attendre, une révision arriver à échéance. Zéro hors des
  /// tests. Elle n'est pas gardée : elle revient à zéro au redémarrage.
  DecalageHorlogeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'decalageHorlogeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$decalageHorlogeHash();

  @$internal
  @override
  DecalageHorloge create() => DecalageHorloge();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$decalageHorlogeHash() => r'8638eff9fd0bd6ce6b9f0513f9b50d7e86b70f7f';

/// Avance de l'horloge de l'application sur l'heure réelle (LUM-094) : pour
/// voir, sans attendre, une révision arriver à échéance. Zéro hors des
/// tests. Elle n'est pas gardée : elle revient à zéro au redémarrage.

abstract class _$DecalageHorloge extends $Notifier<Duration> {
  Duration build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Duration, Duration>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Duration, Duration>,
              Duration,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// L'horloge de l'application, en temps universel : l'heure réelle, plus
/// le [DecalageHorloge]. Tout ce qui date un événement ou compte les
/// versets à revoir passe par elle.

@ProviderFor(horloge)
final horlogeProvider = HorlogeProvider._();

/// L'horloge de l'application, en temps universel : l'heure réelle, plus
/// le [DecalageHorloge]. Tout ce qui date un événement ou compte les
/// versets à revoir passe par elle.

final class HorlogeProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// L'horloge de l'application, en temps universel : l'heure réelle, plus
  /// le [DecalageHorloge]. Tout ce qui date un événement ou compte les
  /// versets à revoir passe par elle.
  HorlogeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'horlogeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$horlogeHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return horloge(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$horlogeHash() => r'998481875f50a64802abd6186176ab470a7a70aa';

/// Ligne de grille imposée aux séries de découverte (1 à 10), ou `null`
/// pour celle du corpus (LUM-094) : pour faire apparaître les 9 patrons
/// sans jouer tous les niveaux.

@ProviderFor(LigneDeGrilleForcee)
final ligneDeGrilleForceeProvider = LigneDeGrilleForceeProvider._();

/// Ligne de grille imposée aux séries de découverte (1 à 10), ou `null`
/// pour celle du corpus (LUM-094) : pour faire apparaître les 9 patrons
/// sans jouer tous les niveaux.
final class LigneDeGrilleForceeProvider
    extends $NotifierProvider<LigneDeGrilleForcee, int?> {
  /// Ligne de grille imposée aux séries de découverte (1 à 10), ou `null`
  /// pour celle du corpus (LUM-094) : pour faire apparaître les 9 patrons
  /// sans jouer tous les niveaux.
  LigneDeGrilleForceeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ligneDeGrilleForceeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ligneDeGrilleForceeHash();

  @$internal
  @override
  LigneDeGrilleForcee create() => LigneDeGrilleForcee();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$ligneDeGrilleForceeHash() =>
    r'd407d63ef339752768ba745096641c4966142ce1';

/// Ligne de grille imposée aux séries de découverte (1 à 10), ou `null`
/// pour celle du corpus (LUM-094) : pour faire apparaître les 9 patrons
/// sans jouer tous les niveaux.

abstract class _$LigneDeGrilleForcee extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
