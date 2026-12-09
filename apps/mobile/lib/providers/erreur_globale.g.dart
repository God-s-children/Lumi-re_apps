// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'erreur_globale.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Dernière erreur non rattrapée, ou `null` si tout va bien (LUM-090).
///
/// Tant qu'elle n'est pas `null`, l'application affiche l'écran
/// « Un problème est survenu » à la place de la page courante.

@ProviderFor(ErreurGlobale)
final erreurGlobaleProvider = ErreurGlobaleProvider._();

/// Dernière erreur non rattrapée, ou `null` si tout va bien (LUM-090).
///
/// Tant qu'elle n'est pas `null`, l'application affiche l'écran
/// « Un problème est survenu » à la place de la page courante.
final class ErreurGlobaleProvider
    extends $NotifierProvider<ErreurGlobale, Object?> {
  /// Dernière erreur non rattrapée, ou `null` si tout va bien (LUM-090).
  ///
  /// Tant qu'elle n'est pas `null`, l'application affiche l'écran
  /// « Un problème est survenu » à la place de la page courante.
  ErreurGlobaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'erreurGlobaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$erreurGlobaleHash();

  @$internal
  @override
  ErreurGlobale create() => ErreurGlobale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Object? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Object?>(value),
    );
  }
}

String _$erreurGlobaleHash() => r'e521b2150c4a9a429a0213483684e2a95c387866';

/// Dernière erreur non rattrapée, ou `null` si tout va bien (LUM-090).
///
/// Tant qu'elle n'est pas `null`, l'application affiche l'écran
/// « Un problème est survenu » à la place de la page courante.

abstract class _$ErreurGlobale extends $Notifier<Object?> {
  Object? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Object?, Object?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Object?, Object?>,
              Object?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
