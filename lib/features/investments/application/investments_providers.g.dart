// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'investments_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in person's portfolio: the investments page, an
/// investment's page (an id not in it is "not found") and, later, the
/// dashboard read it. Reset when the signed-in person changes, read again
/// after a write that changes it ([dataRevisionProvider]); empty signed out.

@ProviderFor(portfolio)
final portfolioProvider = PortfolioProvider._();

/// The signed-in person's portfolio: the investments page, an
/// investment's page (an id not in it is "not found") and, later, the
/// dashboard read it. Reset when the signed-in person changes, read again
/// after a write that changes it ([dataRevisionProvider]); empty signed out.

final class PortfolioProvider
    extends
        $FunctionalProvider<
          AsyncValue<Portfolio>,
          Portfolio,
          FutureOr<Portfolio>
        >
    with $FutureModifier<Portfolio>, $FutureProvider<Portfolio> {
  /// The signed-in person's portfolio: the investments page, an
  /// investment's page (an id not in it is "not found") and, later, the
  /// dashboard read it. Reset when the signed-in person changes, read again
  /// after a write that changes it ([dataRevisionProvider]); empty signed out.
  PortfolioProvider._()
    : super(
        from: null,
        argument: null,
        retry: noProviderRetry,
        name: r'portfolioProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$portfolioHash();

  @$internal
  @override
  $FutureProviderElement<Portfolio> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Portfolio> create(Ref ref) {
    return portfolio(ref);
  }
}

String _$portfolioHash() => r'42f8460086b22941e14676a5a8b0bac6a4f7d5ad';

/// Investment [investmentId]'s movements (only [type]'s when given),
/// newest first, a page at a time: the first on build, the next through
/// [loadMore]. Read again from the first page after a write to the
/// investments.

@ProviderFor(MovementsFeed)
final movementsFeedProvider = MovementsFeedFamily._();

/// Investment [investmentId]'s movements (only [type]'s when given),
/// newest first, a page at a time: the first on build, the next through
/// [loadMore]. Read again from the first page after a write to the
/// investments.
final class MovementsFeedProvider
    extends $AsyncNotifierProvider<MovementsFeed, MovementsFeedState> {
  /// Investment [investmentId]'s movements (only [type]'s when given),
  /// newest first, a page at a time: the first on build, the next through
  /// [loadMore]. Read again from the first page after a write to the
  /// investments.
  MovementsFeedProvider._({
    required MovementsFeedFamily super.from,
    required (String, MovementType?) super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'movementsFeedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$movementsFeedHash();

  @override
  String toString() {
    return r'movementsFeedProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  MovementsFeed create() => MovementsFeed();

  @override
  bool operator ==(Object other) {
    return other is MovementsFeedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$movementsFeedHash() => r'ecd49d4576dc46033135dd1d4d99d900119746af';

/// Investment [investmentId]'s movements (only [type]'s when given),
/// newest first, a page at a time: the first on build, the next through
/// [loadMore]. Read again from the first page after a write to the
/// investments.

final class MovementsFeedFamily extends $Family
    with
        $ClassFamilyOverride<
          MovementsFeed,
          AsyncValue<MovementsFeedState>,
          MovementsFeedState,
          FutureOr<MovementsFeedState>,
          (String, MovementType?)
        > {
  MovementsFeedFamily._()
    : super(
        retry: noProviderRetry,
        name: r'movementsFeedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Investment [investmentId]'s movements (only [type]'s when given),
  /// newest first, a page at a time: the first on build, the next through
  /// [loadMore]. Read again from the first page after a write to the
  /// investments.

  MovementsFeedProvider call(String investmentId, MovementType? type) =>
      MovementsFeedProvider._(argument: (investmentId, type), from: this);

  @override
  String toString() => r'movementsFeedProvider';
}

/// Investment [investmentId]'s movements (only [type]'s when given),
/// newest first, a page at a time: the first on build, the next through
/// [loadMore]. Read again from the first page after a write to the
/// investments.

abstract class _$MovementsFeed extends $AsyncNotifier<MovementsFeedState> {
  late final _$args = ref.$arg as (String, MovementType?);
  String get investmentId => _$args.$1;
  MovementType? get type => _$args.$2;

  FutureOr<MovementsFeedState> build(String investmentId, MovementType? type);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<MovementsFeedState>, MovementsFeedState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<MovementsFeedState>, MovementsFeedState>,
              AsyncValue<MovementsFeedState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

/// The investment writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: the
/// portfolio and its movements, and the dashboard when a payout is
/// involved.

@ProviderFor(investmentWrites)
final investmentWritesProvider = InvestmentWritesProvider._();

/// The investment writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: the
/// portfolio and its movements, and the dashboard when a payout is
/// involved.

final class InvestmentWritesProvider
    extends
        $FunctionalProvider<
          InvestmentWrites,
          InvestmentWrites,
          InvestmentWrites
        >
    with $Provider<InvestmentWrites> {
  /// The investment writes of the screens. Each one tells the readers
  /// ([dataRevisionProvider]) what it changed once the server answered: the
  /// portfolio and its movements, and the dashboard when a payout is
  /// involved.
  InvestmentWritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'investmentWritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$investmentWritesHash();

  @$internal
  @override
  $ProviderElement<InvestmentWrites> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InvestmentWrites create(Ref ref) {
    return investmentWrites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InvestmentWrites value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InvestmentWrites>(value),
    );
  }
}

String _$investmentWritesHash() => r'aa41c2299dde0ec901f8a663c1c9221f7d7967d3';
