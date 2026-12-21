// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le plan de la Bible (livres, chapitres, versets par chapitre), lu une
/// fois dans le corpus et gardé : la table des livres, la tranche dorée et
/// la navigation s'en servent à chaque page.

@ProviderFor(planBible)
final planBibleProvider = PlanBibleProvider._();

/// Le plan de la Bible (livres, chapitres, versets par chapitre), lu une
/// fois dans le corpus et gardé : la table des livres, la tranche dorée et
/// la navigation s'en servent à chaque page.

final class PlanBibleProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlanBible>,
          PlanBible,
          FutureOr<PlanBible>
        >
    with $FutureModifier<PlanBible>, $FutureProvider<PlanBible> {
  /// Le plan de la Bible (livres, chapitres, versets par chapitre), lu une
  /// fois dans le corpus et gardé : la table des livres, la tranche dorée et
  /// la navigation s'en servent à chaque page.
  PlanBibleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planBibleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planBibleHash();

  @$internal
  @override
  $FutureProviderElement<PlanBible> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PlanBible> create(Ref ref) {
    return planBible(ref);
  }
}

String _$planBibleHash() => r'48c8fc8738d59afb540f2d53bb3973df95165cd4';

/// Les versets d'un chapitre, tels quels dans le corpus (Segond 1910).
///
/// L'écran de lecture surveille aussi le chapitre précédent et le suivant :
/// ils sont prêts quand la page se tourne.

@ProviderFor(chapitreBible)
final chapitreBibleProvider = ChapitreBibleFamily._();

/// Les versets d'un chapitre, tels quels dans le corpus (Segond 1910).
///
/// L'écran de lecture surveille aussi le chapitre précédent et le suivant :
/// ils sont prêts quand la page se tourne.

final class ChapitreBibleProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Verse>>,
          List<Verse>,
          FutureOr<List<Verse>>
        >
    with $FutureModifier<List<Verse>>, $FutureProvider<List<Verse>> {
  /// Les versets d'un chapitre, tels quels dans le corpus (Segond 1910).
  ///
  /// L'écran de lecture surveille aussi le chapitre précédent et le suivant :
  /// ils sont prêts quand la page se tourne.
  ChapitreBibleProvider._({
    required ChapitreBibleFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'chapitreBibleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chapitreBibleHash();

  @override
  String toString() {
    return r'chapitreBibleProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<Verse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Verse>> create(Ref ref) {
    final argument = this.argument as (String, int);
    return chapitreBible(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapitreBibleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chapitreBibleHash() => r'd8072f9d214e92296a7c205501274a1afae91468';

/// Les versets d'un chapitre, tels quels dans le corpus (Segond 1910).
///
/// L'écran de lecture surveille aussi le chapitre précédent et le suivant :
/// ils sont prêts quand la page se tourne.

final class ChapitreBibleFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Verse>>, (String, int)> {
  ChapitreBibleFamily._()
    : super(
        retry: null,
        name: r'chapitreBibleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Les versets d'un chapitre, tels quels dans le corpus (Segond 1910).
  ///
  /// L'écran de lecture surveille aussi le chapitre précédent et le suivant :
  /// ils sont prêts quand la page se tourne.

  ChapitreBibleProvider call(String idLivre, int chapitre) =>
      ChapitreBibleProvider._(argument: (idLivre, chapitre), from: this);

  @override
  String toString() => r'chapitreBibleProvider';
}

/// Le dernier chapitre lu, gardé d'une ouverture à l'autre : la table des
/// livres propose de le reprendre.

@ProviderFor(DerniereLecture)
final derniereLectureProvider = DerniereLectureProvider._();

/// Le dernier chapitre lu, gardé d'une ouverture à l'autre : la table des
/// livres propose de le reprendre.
final class DerniereLectureProvider
    extends $NotifierProvider<DerniereLecture, Lieu?> {
  /// Le dernier chapitre lu, gardé d'une ouverture à l'autre : la table des
  /// livres propose de le reprendre.
  DerniereLectureProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'derniereLectureProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$derniereLectureHash();

  @$internal
  @override
  DerniereLecture create() => DerniereLecture();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Lieu? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Lieu?>(value),
    );
  }
}

String _$derniereLectureHash() => r'3711f07ba30acf31a8e382c497bf3a1127de7d10';

/// Le dernier chapitre lu, gardé d'une ouverture à l'autre : la table des
/// livres propose de le reprendre.

abstract class _$DerniereLecture extends $Notifier<Lieu?> {
  Lieu? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Lieu?, Lieu?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Lieu?, Lieu?>,
              Lieu?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
