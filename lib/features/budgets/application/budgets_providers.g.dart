// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budgets_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [month]'s budgets of the signed-in person, with what the month's
/// expenses took of them: the budgets page and the dashboard read it.
/// Reset when the signed-in person changes, read again after any write
/// ([dataRevisionProvider]: an expense moves what was spent, a deleted
/// category takes its budgets along); empty signed out.

@ProviderFor(budgetMonth)
final budgetMonthProvider = BudgetMonthFamily._();

/// [month]'s budgets of the signed-in person, with what the month's
/// expenses took of them: the budgets page and the dashboard read it.
/// Reset when the signed-in person changes, read again after any write
/// ([dataRevisionProvider]: an expense moves what was spent, a deleted
/// category takes its budgets along); empty signed out.

final class BudgetMonthProvider
    extends
        $FunctionalProvider<
          AsyncValue<BudgetMonth>,
          BudgetMonth,
          FutureOr<BudgetMonth>
        >
    with $FutureModifier<BudgetMonth>, $FutureProvider<BudgetMonth> {
  /// [month]'s budgets of the signed-in person, with what the month's
  /// expenses took of them: the budgets page and the dashboard read it.
  /// Reset when the signed-in person changes, read again after any write
  /// ([dataRevisionProvider]: an expense moves what was spent, a deleted
  /// category takes its budgets along); empty signed out.
  BudgetMonthProvider._({
    required BudgetMonthFamily super.from,
    required YearMonth super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'budgetMonthProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$budgetMonthHash();

  @override
  String toString() {
    return r'budgetMonthProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<BudgetMonth> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BudgetMonth> create(Ref ref) {
    final argument = this.argument as YearMonth;
    return budgetMonth(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetMonthProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$budgetMonthHash() => r'11fcb9ed8f8bdccc21c7ad96ed362385693f61df';

/// [month]'s budgets of the signed-in person, with what the month's
/// expenses took of them: the budgets page and the dashboard read it.
/// Reset when the signed-in person changes, read again after any write
/// ([dataRevisionProvider]: an expense moves what was spent, a deleted
/// category takes its budgets along); empty signed out.

final class BudgetMonthFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<BudgetMonth>, YearMonth> {
  BudgetMonthFamily._()
    : super(
        retry: noProviderRetry,
        name: r'budgetMonthProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [month]'s budgets of the signed-in person, with what the month's
  /// expenses took of them: the budgets page and the dashboard read it.
  /// Reset when the signed-in person changes, read again after any write
  /// ([dataRevisionProvider]: an expense moves what was spent, a deleted
  /// category takes its budgets along); empty signed out.

  BudgetMonthProvider call(YearMonth month) =>
      BudgetMonthProvider._(argument: month, from: this);

  @override
  String toString() => r'budgetMonthProvider';
}

/// The budget writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) once the server answered, so the page and the
/// dashboard's section read again.

@ProviderFor(budgetWrites)
final budgetWritesProvider = BudgetWritesProvider._();

/// The budget writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) once the server answered, so the page and the
/// dashboard's section read again.

final class BudgetWritesProvider
    extends $FunctionalProvider<BudgetWrites, BudgetWrites, BudgetWrites>
    with $Provider<BudgetWrites> {
  /// The budget writes of the screens. Each one tells the readers
  /// ([dataRevisionProvider]) once the server answered, so the page and the
  /// dashboard's section read again.
  BudgetWritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetWritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetWritesHash();

  @$internal
  @override
  $ProviderElement<BudgetWrites> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BudgetWrites create(Ref ref) {
    return budgetWrites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetWrites value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetWrites>(value),
    );
  }
}

String _$budgetWritesHash() => r'546524de5f09897c64140908b363ba71314d321c';
