// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accounts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every account of the signed-in person, archived ones included, oldest
/// first, with balances up to the device's today. Reset when the
/// signed-in person changes, read again after a write
/// ([dataRevisionProvider]); empty signed out.

@ProviderFor(accounts)
final accountsProvider = AccountsProvider._();

/// Every account of the signed-in person, archived ones included, oldest
/// first, with balances up to the device's today. Reset when the
/// signed-in person changes, read again after a write
/// ([dataRevisionProvider]); empty signed out.

final class AccountsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Account>>,
          List<Account>,
          FutureOr<List<Account>>
        >
    with $FutureModifier<List<Account>>, $FutureProvider<List<Account>> {
  /// Every account of the signed-in person, archived ones included, oldest
  /// first, with balances up to the device's today. Reset when the
  /// signed-in person changes, read again after a write
  /// ([dataRevisionProvider]); empty signed out.
  AccountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: noProviderRetry,
        name: r'accountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountsHash();

  @$internal
  @override
  $FutureProviderElement<List<Account>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Account>> create(Ref ref) {
    return accounts(ref);
  }
}

String _$accountsHash() => r'98f9163d890b87dcb30ace17270c24e1ee9e7357';

/// The invoices of card [accountId] from [from] to [to], their statuses
/// as of the device's today. Reset with the signed-in person, read again
/// after a write; empty signed out.

@ProviderFor(invoices)
final invoicesProvider = InvoicesFamily._();

/// The invoices of card [accountId] from [from] to [to], their statuses
/// as of the device's today. Reset with the signed-in person, read again
/// after a write; empty signed out.

final class InvoicesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Invoice>>,
          List<Invoice>,
          FutureOr<List<Invoice>>
        >
    with $FutureModifier<List<Invoice>>, $FutureProvider<List<Invoice>> {
  /// The invoices of card [accountId] from [from] to [to], their statuses
  /// as of the device's today. Reset with the signed-in person, read again
  /// after a write; empty signed out.
  InvoicesProvider._({
    required InvoicesFamily super.from,
    required (String, YearMonth, YearMonth) super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'invoicesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$invoicesHash();

  @override
  String toString() {
    return r'invoicesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<Invoice>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Invoice>> create(Ref ref) {
    final argument = this.argument as (String, YearMonth, YearMonth);
    return invoices(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is InvoicesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$invoicesHash() => r'e8a5f52545680e574a30576a9437cf024712c4a1';

/// The invoices of card [accountId] from [from] to [to], their statuses
/// as of the device's today. Reset with the signed-in person, read again
/// after a write; empty signed out.

final class InvoicesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<Invoice>>,
          (String, YearMonth, YearMonth)
        > {
  InvoicesFamily._()
    : super(
        retry: noProviderRetry,
        name: r'invoicesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The invoices of card [accountId] from [from] to [to], their statuses
  /// as of the device's today. Reset with the signed-in person, read again
  /// after a write; empty signed out.

  InvoicesProvider call(String accountId, YearMonth from, YearMonth to) =>
      InvoicesProvider._(argument: (accountId, from, to), from: this);

  @override
  String toString() => r'invoicesProvider';
}

/// What the server has for the edges of [accountId]'s statement of
/// [month]: its balance at the end of the month before (`opening`) and of
/// the month (`closing`), future days included, without what the
/// recurrences will still record. Apart from [statementBalances], so a
/// recurrence that changes reads no balance again. Reset with the
/// signed-in person, read again after a write.

@ProviderFor(recordedBalances)
final recordedBalancesProvider = RecordedBalancesFamily._();

/// What the server has for the edges of [accountId]'s statement of
/// [month]: its balance at the end of the month before (`opening`) and of
/// the month (`closing`), future days included, without what the
/// recurrences will still record. Apart from [statementBalances], so a
/// recurrence that changes reads no balance again. Reset with the
/// signed-in person, read again after a write.

final class RecordedBalancesProvider
    extends
        $FunctionalProvider<
          AsyncValue<({int closing, int opening})>,
          ({int closing, int opening}),
          FutureOr<({int closing, int opening})>
        >
    with
        $FutureModifier<({int closing, int opening})>,
        $FutureProvider<({int closing, int opening})> {
  /// What the server has for the edges of [accountId]'s statement of
  /// [month]: its balance at the end of the month before (`opening`) and of
  /// the month (`closing`), future days included, without what the
  /// recurrences will still record. Apart from [statementBalances], so a
  /// recurrence that changes reads no balance again. Reset with the
  /// signed-in person, read again after a write.
  RecordedBalancesProvider._({
    required RecordedBalancesFamily super.from,
    required (String, YearMonth) super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'recordedBalancesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recordedBalancesHash();

  @override
  String toString() {
    return r'recordedBalancesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<({int closing, int opening})> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<({int closing, int opening})> create(Ref ref) {
    final argument = this.argument as (String, YearMonth);
    return recordedBalances(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RecordedBalancesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recordedBalancesHash() => r'bd1dd75bd4a25d62202692bfd433331af1678f49';

/// What the server has for the edges of [accountId]'s statement of
/// [month]: its balance at the end of the month before (`opening`) and of
/// the month (`closing`), future days included, without what the
/// recurrences will still record. Apart from [statementBalances], so a
/// recurrence that changes reads no balance again. Reset with the
/// signed-in person, read again after a write.

final class RecordedBalancesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<({int closing, int opening})>,
          (String, YearMonth)
        > {
  RecordedBalancesFamily._()
    : super(
        retry: noProviderRetry,
        name: r'recordedBalancesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the server has for the edges of [accountId]'s statement of
  /// [month]: its balance at the end of the month before (`opening`) and of
  /// the month (`closing`), future days included, without what the
  /// recurrences will still record. Apart from [statementBalances], so a
  /// recurrence that changes reads no balance again. Reset with the
  /// signed-in person, read again after a write.

  RecordedBalancesProvider call(String accountId, YearMonth month) =>
      RecordedBalancesProvider._(argument: (accountId, month), from: this);

  @override
  String toString() => r'recordedBalancesProvider';
}

/// Account [accountId]'s balance at the end of the month before [month]
/// (`opening`) and at the end of [month] (`closing`): the edges of its
/// statement. Each is the server's balance on that day
/// ([recordedBalances]) plus what the recurrences will still move there
/// by then ([scheduledMoves], as far as the projected rows reach: today +
/// [RecurrenceLimits.maxUpcomingDays]), so the statement adds up with its
/// projected rows.

@ProviderFor(statementBalances)
final statementBalancesProvider = StatementBalancesFamily._();

/// Account [accountId]'s balance at the end of the month before [month]
/// (`opening`) and at the end of [month] (`closing`): the edges of its
/// statement. Each is the server's balance on that day
/// ([recordedBalances]) plus what the recurrences will still move there
/// by then ([scheduledMoves], as far as the projected rows reach: today +
/// [RecurrenceLimits.maxUpcomingDays]), so the statement adds up with its
/// projected rows.

final class StatementBalancesProvider
    extends
        $FunctionalProvider<
          AsyncValue<({int closing, int opening})>,
          ({int closing, int opening}),
          FutureOr<({int closing, int opening})>
        >
    with
        $FutureModifier<({int closing, int opening})>,
        $FutureProvider<({int closing, int opening})> {
  /// Account [accountId]'s balance at the end of the month before [month]
  /// (`opening`) and at the end of [month] (`closing`): the edges of its
  /// statement. Each is the server's balance on that day
  /// ([recordedBalances]) plus what the recurrences will still move there
  /// by then ([scheduledMoves], as far as the projected rows reach: today +
  /// [RecurrenceLimits.maxUpcomingDays]), so the statement adds up with its
  /// projected rows.
  StatementBalancesProvider._({
    required StatementBalancesFamily super.from,
    required (String, YearMonth) super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'statementBalancesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$statementBalancesHash();

  @override
  String toString() {
    return r'statementBalancesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<({int closing, int opening})> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<({int closing, int opening})> create(Ref ref) {
    final argument = this.argument as (String, YearMonth);
    return statementBalances(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is StatementBalancesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$statementBalancesHash() => r'049cf451c5dbe831549175f7582a227cae760c29';

/// Account [accountId]'s balance at the end of the month before [month]
/// (`opening`) and at the end of [month] (`closing`): the edges of its
/// statement. Each is the server's balance on that day
/// ([recordedBalances]) plus what the recurrences will still move there
/// by then ([scheduledMoves], as far as the projected rows reach: today +
/// [RecurrenceLimits.maxUpcomingDays]), so the statement adds up with its
/// projected rows.

final class StatementBalancesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<({int closing, int opening})>,
          (String, YearMonth)
        > {
  StatementBalancesFamily._()
    : super(
        retry: noProviderRetry,
        name: r'statementBalancesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Account [accountId]'s balance at the end of the month before [month]
  /// (`opening`) and at the end of [month] (`closing`): the edges of its
  /// statement. Each is the server's balance on that day
  /// ([recordedBalances]) plus what the recurrences will still move there
  /// by then ([scheduledMoves], as far as the projected rows reach: today +
  /// [RecurrenceLimits.maxUpcomingDays]), so the statement adds up with its
  /// projected rows.

  StatementBalancesProvider call(String accountId, YearMonth month) =>
      StatementBalancesProvider._(argument: (accountId, month), from: this);

  @override
  String toString() => r'statementBalancesProvider';
}

/// The account writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered.

@ProviderFor(accountWrites)
final accountWritesProvider = AccountWritesProvider._();

/// The account writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered.

final class AccountWritesProvider
    extends $FunctionalProvider<AccountWrites, AccountWrites, AccountWrites>
    with $Provider<AccountWrites> {
  /// The account writes of the screens. Each one tells the readers
  /// ([dataRevisionProvider]) what it changed once the server answered.
  AccountWritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountWritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountWritesHash();

  @$internal
  @override
  $ProviderElement<AccountWrites> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccountWrites create(Ref ref) {
    return accountWrites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountWrites value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountWrites>(value),
    );
  }
}

String _$accountWritesHash() => r'4a96c2e7ac6589b73f503166180c8b019de9629c';
