// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routeur.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le routeur de l'application, gardé en vie pour toute sa durée.

@ProviderFor(routeur)
final routeurProvider = RouteurProvider._();

/// Le routeur de l'application, gardé en vie pour toute sa durée.

final class RouteurProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Le routeur de l'application, gardé en vie pour toute sa durée.
  RouteurProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routeurProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routeurHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return routeur(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routeurHash() => r'b46e040ecc300faa1b93fbac3da8df6a30f8df50';
