// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calcul.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Nombre de calculs lourds en cours (construction d'une série, projection
/// du journal). Tenu à jour par l'[executeurProvider].

@ProviderFor(CalculsEnCours)
final calculsEnCoursProvider = CalculsEnCoursProvider._();

/// Nombre de calculs lourds en cours (construction d'une série, projection
/// du journal). Tenu à jour par l'[executeurProvider].
final class CalculsEnCoursProvider
    extends $NotifierProvider<CalculsEnCours, int> {
  /// Nombre de calculs lourds en cours (construction d'une série, projection
  /// du journal). Tenu à jour par l'[executeurProvider].
  CalculsEnCoursProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calculsEnCoursProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calculsEnCoursHash();

  @$internal
  @override
  CalculsEnCours create() => CalculsEnCours();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$calculsEnCoursHash() => r'415c392d0d93d9faa227fe5d05f520d4860ba8aa';

/// Nombre de calculs lourds en cours (construction d'une série, projection
/// du journal). Tenu à jour par l'[executeurProvider].

abstract class _$CalculsEnCours extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Vrai pendant un calcul lourd : l'interface montre alors qu'elle
/// travaille (LUM-093).

@ProviderFor(calculEnCours)
final calculEnCoursProvider = CalculEnCoursProvider._();

/// Vrai pendant un calcul lourd : l'interface montre alors qu'elle
/// travaille (LUM-093).

final class CalculEnCoursProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Vrai pendant un calcul lourd : l'interface montre alors qu'elle
  /// travaille (LUM-093).
  CalculEnCoursProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calculEnCoursProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calculEnCoursHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return calculEnCours(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$calculEnCoursHash() => r'de1d8b9fb35bbc2220abf497cef79c5a0654004e';

/// L'exécuteur des calculs lourds (LUM-093, CLI-04) : un autre isolat sur
/// Android, par étapes sur le Web. Chaque calcul est compté dans
/// [calculsEnCoursProvider].

@ProviderFor(executeur)
final executeurProvider = ExecuteurProvider._();

/// L'exécuteur des calculs lourds (LUM-093, CLI-04) : un autre isolat sur
/// Android, par étapes sur le Web. Chaque calcul est compté dans
/// [calculsEnCoursProvider].

final class ExecuteurProvider
    extends $FunctionalProvider<Executeur, Executeur, Executeur>
    with $Provider<Executeur> {
  /// L'exécuteur des calculs lourds (LUM-093, CLI-04) : un autre isolat sur
  /// Android, par étapes sur le Web. Chaque calcul est compté dans
  /// [calculsEnCoursProvider].
  ExecuteurProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'executeurProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$executeurHash();

  @$internal
  @override
  $ProviderElement<Executeur> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Executeur create(Ref ref) {
    return executeur(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Executeur value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Executeur>(value),
    );
  }
}

String _$executeurHash() => r'f1eb3306fd697d21b0b6e3e211d8bb40b0ddb5e5';
