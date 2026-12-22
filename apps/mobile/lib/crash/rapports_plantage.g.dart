// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rapports_plantage.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'adresse d'envoi des rapports, donnée à la compilation par
/// `--dart-define=SENTRY_DSN=…` (docs/runbooks/rapports_plantage.md). Vide,
/// comme sur un poste de développement : aucun rapport, aucun réglage.

@ProviderFor(adresseRapports)
final adresseRapportsProvider = AdresseRapportsProvider._();

/// L'adresse d'envoi des rapports, donnée à la compilation par
/// `--dart-define=SENTRY_DSN=…` (docs/runbooks/rapports_plantage.md). Vide,
/// comme sur un poste de développement : aucun rapport, aucun réglage.

final class AdresseRapportsProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// L'adresse d'envoi des rapports, donnée à la compilation par
  /// `--dart-define=SENTRY_DSN=…` (docs/runbooks/rapports_plantage.md). Vide,
  /// comme sur un poste de développement : aucun rapport, aucun réglage.
  AdresseRapportsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adresseRapportsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adresseRapportsHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return adresseRapports(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$adresseRapportsHash() => r'c96f9599b0340b50b2613aa9a9a7de1a20956a29';

/// « Envoyer les rapports de plantage », dans les paramètres : activé par
/// défaut (Q1), gardé d'une ouverture à l'autre.
///
/// Sans préférences, on ne sait pas si la personne a refusé : rien ne part.

@ProviderFor(EnvoiRapports)
final envoiRapportsProvider = EnvoiRapportsProvider._();

/// « Envoyer les rapports de plantage », dans les paramètres : activé par
/// défaut (Q1), gardé d'une ouverture à l'autre.
///
/// Sans préférences, on ne sait pas si la personne a refusé : rien ne part.
final class EnvoiRapportsProvider
    extends $NotifierProvider<EnvoiRapports, bool> {
  /// « Envoyer les rapports de plantage », dans les paramètres : activé par
  /// défaut (Q1), gardé d'une ouverture à l'autre.
  ///
  /// Sans préférences, on ne sait pas si la personne a refusé : rien ne part.
  EnvoiRapportsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'envoiRapportsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$envoiRapportsHash();

  @$internal
  @override
  EnvoiRapports create() => EnvoiRapports();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$envoiRapportsHash() => r'bfda9e8dfe71668d6450124e78708b4f80404511';

/// « Envoyer les rapports de plantage », dans les paramètres : activé par
/// défaut (Q1), gardé d'une ouverture à l'autre.
///
/// Sans préférences, on ne sait pas si la personne a refusé : rien ne part.

abstract class _$EnvoiRapports extends $Notifier<bool> {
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

@ProviderFor(rapportsPlantage)
final rapportsPlantageProvider = RapportsPlantageProvider._();

final class RapportsPlantageProvider
    extends
        $FunctionalProvider<
          RapportsPlantage,
          RapportsPlantage,
          RapportsPlantage
        >
    with $Provider<RapportsPlantage> {
  RapportsPlantageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rapportsPlantageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rapportsPlantageHash();

  @$internal
  @override
  $ProviderElement<RapportsPlantage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RapportsPlantage create(Ref ref) {
    return rapportsPlantage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RapportsPlantage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RapportsPlantage>(value),
    );
  }
}

String _$rapportsPlantageHash() => r'dcec849d891f29e0d89da7631ca0888ff777fba0';
