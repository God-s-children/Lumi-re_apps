// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jeu.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le générateur de séries, hors du fil d'interface (LUM-093) : le livre
/// est lu une fois, puis la série est construite par l'[executeurProvider].
///
/// **Provisoire** : la fabrique donne le faux générateur de LUM-040 (sept
/// questions fixes sur Marc), comme le prévoit LUM-097 ; le vrai générateur
/// (Elie224, LUM-041 à 053) le remplace dans LUM-094, en changeant
/// [fabriqueGenerateur] et la version.

@ProviderFor(generateur)
final generateurProvider = GenerateurProvider._();

/// Le générateur de séries, hors du fil d'interface (LUM-093) : le livre
/// est lu une fois, puis la série est construite par l'[executeurProvider].
///
/// **Provisoire** : la fabrique donne le faux générateur de LUM-040 (sept
/// questions fixes sur Marc), comme le prévoit LUM-097 ; le vrai générateur
/// (Elie224, LUM-041 à 053) le remplace dans LUM-094, en changeant
/// [fabriqueGenerateur] et la version.

final class GenerateurProvider
    extends
        $FunctionalProvider<SeriesGenerator, SeriesGenerator, SeriesGenerator>
    with $Provider<SeriesGenerator> {
  /// Le générateur de séries, hors du fil d'interface (LUM-093) : le livre
  /// est lu une fois, puis la série est construite par l'[executeurProvider].
  ///
  /// **Provisoire** : la fabrique donne le faux générateur de LUM-040 (sept
  /// questions fixes sur Marc), comme le prévoit LUM-097 ; le vrai générateur
  /// (Elie224, LUM-041 à 053) le remplace dans LUM-094, en changeant
  /// [fabriqueGenerateur] et la version.
  GenerateurProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'generateurProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$generateurHash();

  @$internal
  @override
  $ProviderElement<SeriesGenerator> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SeriesGenerator create(Ref ref) {
    return generateur(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeriesGenerator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeriesGenerator>(value),
    );
  }
}

String _$generateurHash() => r'1a1c88f93892c9242c67b824d491fa4efe2b5dd1';

/// Le validateur des réponses (LUM-060 à 063), avec le lexique des noms
/// propres du corpus.

@ProviderFor(validateur)
final validateurProvider = ValidateurProvider._();

/// Le validateur des réponses (LUM-060 à 063), avec le lexique des noms
/// propres du corpus.

final class ValidateurProvider
    extends
        $FunctionalProvider<
          AsyncValue<AnswerValidator>,
          AnswerValidator,
          FutureOr<AnswerValidator>
        >
    with $FutureModifier<AnswerValidator>, $FutureProvider<AnswerValidator> {
  /// Le validateur des réponses (LUM-060 à 063), avec le lexique des noms
  /// propres du corpus.
  ValidateurProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'validateurProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$validateurHash();

  @$internal
  @override
  $FutureProviderElement<AnswerValidator> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AnswerValidator> create(Ref ref) {
    return validateur(ref);
  }
}

String _$validateurHash() => r'f0bbea729f1db7268ee0f4852a56aa96e67c38eb';

/// Les encouragements (LUM-083) : la banque publiée dans le corpus, qui ne
/// contient que des messages relus. Tant qu'elle est vide, aucun message
/// n'est affiché.

@ProviderFor(encouragements)
final encouragementsProvider = EncouragementsProvider._();

/// Les encouragements (LUM-083) : la banque publiée dans le corpus, qui ne
/// contient que des messages relus. Tant qu'elle est vide, aucun message
/// n'est affiché.

final class EncouragementsProvider
    extends
        $FunctionalProvider<
          AsyncValue<BankEncouragementEngine>,
          BankEncouragementEngine,
          FutureOr<BankEncouragementEngine>
        >
    with
        $FutureModifier<BankEncouragementEngine>,
        $FutureProvider<BankEncouragementEngine> {
  /// Les encouragements (LUM-083) : la banque publiée dans le corpus, qui ne
  /// contient que des messages relus. Tant qu'elle est vide, aucun message
  /// n'est affiché.
  EncouragementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'encouragementsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$encouragementsHash();

  @$internal
  @override
  $FutureProviderElement<BankEncouragementEngine> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BankEncouragementEngine> create(Ref ref) {
    return encouragements(ref);
  }
}

String _$encouragementsHash() => r'3e13af0c44888ad85d35716dcb154f999819532c';
