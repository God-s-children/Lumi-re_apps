// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'couche_donnees.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
/// usage et gardée pour toute la durée de l'application.
///
/// Sur le Web, elle attend que cet onglet soit l'onglet actif, et se ferme
/// s'il ne l'est plus (LUM-113).

@ProviderFor(coucheDonnees)
final coucheDonneesProvider = CoucheDonneesProvider._();

/// La couche de données (LUM-091, LUM-092), ouverte une fois au premier
/// usage et gardée pour toute la durée de l'application.
///
/// Sur le Web, elle attend que cet onglet soit l'onglet actif, et se ferme
/// s'il ne l'est plus (LUM-113).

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
  ///
  /// Sur le Web, elle attend que cet onglet soit l'onglet actif, et se ferme
  /// s'il ne l'est plus (LUM-113).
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

String _$coucheDonneesHash() => r'da5aa028efea237d8d6a32bba4178e156d6812e5';
