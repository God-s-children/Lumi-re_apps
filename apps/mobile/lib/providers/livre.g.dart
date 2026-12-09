// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livre.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'état d'un livre pour son écran (LUM-096), relu dans le journal. À
/// invalider quand une série a changé le journal.

@ProviderFor(etatDuLivre)
final etatDuLivreProvider = EtatDuLivreFamily._();

/// L'état d'un livre pour son écran (LUM-096), relu dans le journal. À
/// invalider quand une série a changé le journal.

final class EtatDuLivreProvider
    extends
        $FunctionalProvider<
          AsyncValue<EtatLivre>,
          EtatLivre,
          FutureOr<EtatLivre>
        >
    with $FutureModifier<EtatLivre>, $FutureProvider<EtatLivre> {
  /// L'état d'un livre pour son écran (LUM-096), relu dans le journal. À
  /// invalider quand une série a changé le journal.
  EtatDuLivreProvider._({
    required EtatDuLivreFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'etatDuLivreProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$etatDuLivreHash();

  @override
  String toString() {
    return r'etatDuLivreProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<EtatLivre> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<EtatLivre> create(Ref ref) {
    final argument = this.argument as String;
    return etatDuLivre(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EtatDuLivreProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$etatDuLivreHash() => r'84fb31b7ccb9812df9c9f0263d6e34137304f7ec';

/// L'état d'un livre pour son écran (LUM-096), relu dans le journal. À
/// invalider quand une série a changé le journal.

final class EtatDuLivreFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<EtatLivre>, String> {
  EtatDuLivreFamily._()
    : super(
        retry: null,
        name: r'etatDuLivreProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// L'état d'un livre pour son écran (LUM-096), relu dans le journal. À
  /// invalider quand une série a changé le journal.

  EtatDuLivreProvider call(String idLivre) =>
      EtatDuLivreProvider._(argument: idLivre, from: this);

  @override
  String toString() => r'etatDuLivreProvider';
}

/// Les livres dont la révision peut commencer (5 versets dus au moins,
/// PROG-09), pour l'accueil (LUM-099). À invalider quand une série a
/// changé le journal.

@ProviderFor(revisionsProposees)
final revisionsProposeesProvider = RevisionsProposeesProvider._();

/// Les livres dont la révision peut commencer (5 versets dus au moins,
/// PROG-09), pour l'accueil (LUM-099). À invalider quand une série a
/// changé le journal.

final class RevisionsProposeesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RevisionProposee>>,
          List<RevisionProposee>,
          FutureOr<List<RevisionProposee>>
        >
    with
        $FutureModifier<List<RevisionProposee>>,
        $FutureProvider<List<RevisionProposee>> {
  /// Les livres dont la révision peut commencer (5 versets dus au moins,
  /// PROG-09), pour l'accueil (LUM-099). À invalider quand une série a
  /// changé le journal.
  RevisionsProposeesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'revisionsProposeesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$revisionsProposeesHash();

  @$internal
  @override
  $FutureProviderElement<List<RevisionProposee>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RevisionProposee>> create(Ref ref) {
    return revisionsProposees(ref);
  }
}

String _$revisionsProposeesHash() =>
    r'496d15fc54138ece300d934a52923b639dd4bcbf';
