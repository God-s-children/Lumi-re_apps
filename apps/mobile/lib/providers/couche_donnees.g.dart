// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'couche_donnees.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
/// usage et gardée pour toute la durée de l'application.

@ProviderFor(coucheDonnees)
final coucheDonneesProvider = CoucheDonneesProvider._();

/// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
/// usage et gardée pour toute la durée de l'application.

final class CoucheDonneesProvider
    extends
        $FunctionalProvider<
          AsyncValue<DataLayer>,
          DataLayer,
          FutureOr<DataLayer>
        >
    with $FutureModifier<DataLayer>, $FutureProvider<DataLayer> {
  /// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
  /// usage et gardée pour toute la durée de l'application.
  CoucheDonneesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'coucheDonneesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$coucheDonneesHash();

  @$internal
  @override
  $FutureProviderElement<DataLayer> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DataLayer> create(Ref ref) {
    return coucheDonnees(ref);
  }
}

String _$coucheDonneesHash() => r'82de50d181afbbead6613603c6d24ff4567cd4a2';
