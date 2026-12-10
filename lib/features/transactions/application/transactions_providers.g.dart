// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transactions_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The transactions [query] selects, a page (50) at a time: the first on
/// build, the next ones through [loadMore]. Reset when the signed-in
/// person changes and read again from the first page after any write
/// ([dataRevisionProvider]), so balances, invoices and lists agree.

@ProviderFor(TransactionsFeed)
final transactionsFeedProvider = TransactionsFeedFamily._();

/// The transactions [query] selects, a page (50) at a time: the first on
/// build, the next ones through [loadMore]. Reset when the signed-in
/// person changes and read again from the first page after any write
/// ([dataRevisionProvider]), so balances, invoices and lists agree.
final class TransactionsFeedProvider
    extends $AsyncNotifierProvider<TransactionsFeed, TransactionsFeedState> {
  /// The transactions [query] selects, a page (50) at a time: the first on
  /// build, the next ones through [loadMore]. Reset when the signed-in
  /// person changes and read again from the first page after any write
  /// ([dataRevisionProvider]), so balances, invoices and lists agree.
  TransactionsFeedProvider._({
    required TransactionsFeedFamily super.from,
    required TransactionsQuery super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'transactionsFeedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$transactionsFeedHash();

  @override
  String toString() {
    return r'transactionsFeedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TransactionsFeed create() => TransactionsFeed();

  @override
  bool operator ==(Object other) {
    return other is TransactionsFeedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionsFeedHash() => r'653aa68fd9fb9120c591f7d5106a5b2a98a4be5e';

/// The transactions [query] selects, a page (50) at a time: the first on
/// build, the next ones through [loadMore]. Reset when the signed-in
/// person changes and read again from the first page after any write
/// ([dataRevisionProvider]), so balances, invoices and lists agree.

final class TransactionsFeedFamily extends $Family
    with
        $ClassFamilyOverride<
          TransactionsFeed,
          AsyncValue<TransactionsFeedState>,
          TransactionsFeedState,
          FutureOr<TransactionsFeedState>,
          TransactionsQuery
        > {
  TransactionsFeedFamily._()
    : super(
        retry: noProviderRetry,
        name: r'transactionsFeedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The transactions [query] selects, a page (50) at a time: the first on
  /// build, the next ones through [loadMore]. Reset when the signed-in
  /// person changes and read again from the first page after any write
  /// ([dataRevisionProvider]), so balances, invoices and lists agree.

  TransactionsFeedProvider call(TransactionsQuery query) =>
      TransactionsFeedProvider._(argument: query, from: this);

  @override
  String toString() => r'transactionsFeedProvider';
}

/// The transactions [query] selects, a page (50) at a time: the first on
/// build, the next ones through [loadMore]. Reset when the signed-in
/// person changes and read again from the first page after any write
/// ([dataRevisionProvider]), so balances, invoices and lists agree.

abstract class _$TransactionsFeed
    extends $AsyncNotifier<TransactionsFeedState> {
  late final _$args = ref.$arg as TransactionsQuery;
  TransactionsQuery get query => _$args;

  FutureOr<TransactionsFeedState> build(TransactionsQuery query);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<TransactionsFeedState>, TransactionsFeedState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<TransactionsFeedState>,
                TransactionsFeedState
              >,
              AsyncValue<TransactionsFeedState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The occurrences the recurrences will still record that [query] would
/// list, as transactions (newest first, like the feed; shown as
/// projected): the days of [TransactionsQuery.scheduledWindow], kept by
/// [TransactionsQuery.matches]. The filters apply here, so a new search
/// asks the server nothing. Empty, with no request, when none of the
/// query's days comes after today.

@ProviderFor(scheduledEntries)
final scheduledEntriesProvider = ScheduledEntriesFamily._();

/// The occurrences the recurrences will still record that [query] would
/// list, as transactions (newest first, like the feed; shown as
/// projected): the days of [TransactionsQuery.scheduledWindow], kept by
/// [TransactionsQuery.matches]. The filters apply here, so a new search
/// asks the server nothing. Empty, with no request, when none of the
/// query's days comes after today.

final class ScheduledEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Transaction>>,
          List<Transaction>,
          FutureOr<List<Transaction>>
        >
    with
        $FutureModifier<List<Transaction>>,
        $FutureProvider<List<Transaction>> {
  /// The occurrences the recurrences will still record that [query] would
  /// list, as transactions (newest first, like the feed; shown as
  /// projected): the days of [TransactionsQuery.scheduledWindow], kept by
  /// [TransactionsQuery.matches]. The filters apply here, so a new search
  /// asks the server nothing. Empty, with no request, when none of the
  /// query's days comes after today.
  ScheduledEntriesProvider._({
    required ScheduledEntriesFamily super.from,
    required TransactionsQuery super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'scheduledEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$scheduledEntriesHash();

  @override
  String toString() {
    return r'scheduledEntriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Transaction>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Transaction>> create(Ref ref) {
    final argument = this.argument as TransactionsQuery;
    return scheduledEntries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ScheduledEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$scheduledEntriesHash() => r'fff8f70a2ae5e02b49ba865daab1026470718bc5';

/// The occurrences the recurrences will still record that [query] would
/// list, as transactions (newest first, like the feed; shown as
/// projected): the days of [TransactionsQuery.scheduledWindow], kept by
/// [TransactionsQuery.matches]. The filters apply here, so a new search
/// asks the server nothing. Empty, with no request, when none of the
/// query's days comes after today.

final class ScheduledEntriesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<Transaction>>,
          TransactionsQuery
        > {
  ScheduledEntriesFamily._()
    : super(
        retry: noProviderRetry,
        name: r'scheduledEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The occurrences the recurrences will still record that [query] would
  /// list, as transactions (newest first, like the feed; shown as
  /// projected): the days of [TransactionsQuery.scheduledWindow], kept by
  /// [TransactionsQuery.matches]. The filters apply here, so a new search
  /// asks the server nothing. Empty, with no request, when none of the
  /// query's days comes after today.

  ScheduledEntriesProvider call(TransactionsQuery query) =>
      ScheduledEntriesProvider._(argument: query, from: this);

  @override
  String toString() => r'scheduledEntriesProvider';
}

/// The signed-in person's tags, most used first: the form's suggestions
/// and the filter's choices. Read again after a write; empty signed out.

@ProviderFor(transactionTags)
final transactionTagsProvider = TransactionTagsProvider._();

/// The signed-in person's tags, most used first: the form's suggestions
/// and the filter's choices. Read again after a write; empty signed out.

final class TransactionTagsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TagUse>>,
          List<TagUse>,
          FutureOr<List<TagUse>>
        >
    with $FutureModifier<List<TagUse>>, $FutureProvider<List<TagUse>> {
  /// The signed-in person's tags, most used first: the form's suggestions
  /// and the filter's choices. Read again after a write; empty signed out.
  TransactionTagsProvider._()
    : super(
        from: null,
        argument: null,
        retry: noProviderRetry,
        name: r'transactionTagsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionTagsHash();

  @$internal
  @override
  $FutureProviderElement<List<TagUse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<TagUse>> create(Ref ref) {
    return transactionTags(ref);
  }
}

String _$transactionTagsHash() => r'beaf1696cda5ca717ef62d84df6c4aac874df324';

/// The account of the last transaction written in this session: the
/// form's default for the next one. Forgotten with the signed-in person.

@ProviderFor(LastTransactionAccount)
final lastTransactionAccountProvider = LastTransactionAccountProvider._();

/// The account of the last transaction written in this session: the
/// form's default for the next one. Forgotten with the signed-in person.
final class LastTransactionAccountProvider
    extends $NotifierProvider<LastTransactionAccount, String?> {
  /// The account of the last transaction written in this session: the
  /// form's default for the next one. Forgotten with the signed-in person.
  LastTransactionAccountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastTransactionAccountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastTransactionAccountHash();

  @$internal
  @override
  LastTransactionAccount create() => LastTransactionAccount();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$lastTransactionAccountHash() =>
    r'759010a9c7d0a5a068270f6dada3b6a71e76bb8d';

/// The account of the last transaction written in this session: the
/// form's default for the next one. Forgotten with the signed-in person.

abstract class _$LastTransactionAccount extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The transaction writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) once the server answered: the lists, the
/// balances, the invoices and the dashboard read again.

@ProviderFor(transactionWrites)
final transactionWritesProvider = TransactionWritesProvider._();

/// The transaction writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) once the server answered: the lists, the
/// balances, the invoices and the dashboard read again.

final class TransactionWritesProvider
    extends
        $FunctionalProvider<
          TransactionWrites,
          TransactionWrites,
          TransactionWrites
        >
    with $Provider<TransactionWrites> {
  /// The transaction writes of the screens. Each one tells the readers
  /// ([dataRevisionProvider]) once the server answered: the lists, the
  /// balances, the invoices and the dashboard read again.
  TransactionWritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionWritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionWritesHash();

  @$internal
  @override
  $ProviderElement<TransactionWrites> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TransactionWrites create(Ref ref) {
    return transactionWrites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionWrites value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionWrites>(value),
    );
  }
}

String _$transactionWritesHash() => r'0fda2b73d118f42011c931654ecdfa877aee1c2b';
