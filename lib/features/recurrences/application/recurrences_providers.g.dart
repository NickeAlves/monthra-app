// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurrences_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every recurrence of the signed-in person (at most 200), ended ones
/// included: the page and the detail read it (an id not in it is gone).
/// Reset when the signed-in person changes, read again after a write
/// ([dataRevisionProvider]); empty signed out.

@ProviderFor(recurrences)
final recurrencesProvider = RecurrencesProvider._();

/// Every recurrence of the signed-in person (at most 200), ended ones
/// included: the page and the detail read it (an id not in it is gone).
/// Reset when the signed-in person changes, read again after a write
/// ([dataRevisionProvider]); empty signed out.

final class RecurrencesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Recurrence>>,
          List<Recurrence>,
          FutureOr<List<Recurrence>>
        >
    with $FutureModifier<List<Recurrence>>, $FutureProvider<List<Recurrence>> {
  /// Every recurrence of the signed-in person (at most 200), ended ones
  /// included: the page and the detail read it (an id not in it is gone).
  /// Reset when the signed-in person changes, read again after a write
  /// ([dataRevisionProvider]); empty signed out.
  RecurrencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noProviderRetry,
        name: r'recurrencesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurrencesHash();

  @$internal
  @override
  $FutureProviderElement<List<Recurrence>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Recurrence>> create(Ref ref) {
    return recurrences(ref);
  }
}

String _$recurrencesHash() => r'2270bc839d9a226a0d356d5c6d03d45b273a3366';

/// The occurrences the signed-in person's recurrences will create in the
/// next [days] days (after today), the earliest first. Reset with the
/// signed-in person, read again after a write; empty signed out.

@ProviderFor(upcomingOccurrences)
final upcomingOccurrencesProvider = UpcomingOccurrencesFamily._();

/// The occurrences the signed-in person's recurrences will create in the
/// next [days] days (after today), the earliest first. Reset with the
/// signed-in person, read again after a write; empty signed out.

final class UpcomingOccurrencesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<UpcomingOccurrence>>,
          List<UpcomingOccurrence>,
          FutureOr<List<UpcomingOccurrence>>
        >
    with
        $FutureModifier<List<UpcomingOccurrence>>,
        $FutureProvider<List<UpcomingOccurrence>> {
  /// The occurrences the signed-in person's recurrences will create in the
  /// next [days] days (after today), the earliest first. Reset with the
  /// signed-in person, read again after a write; empty signed out.
  UpcomingOccurrencesProvider._({
    required UpcomingOccurrencesFamily super.from,
    required int super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'upcomingOccurrencesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$upcomingOccurrencesHash();

  @override
  String toString() {
    return r'upcomingOccurrencesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<UpcomingOccurrence>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<UpcomingOccurrence>> create(Ref ref) {
    final argument = this.argument as int;
    return upcomingOccurrences(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UpcomingOccurrencesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$upcomingOccurrencesHash() =>
    r'5533729844648e825ef3961f078f617de8711da2';

/// The occurrences the signed-in person's recurrences will create in the
/// next [days] days (after today), the earliest first. Reset with the
/// signed-in person, read again after a write; empty signed out.

final class UpcomingOccurrencesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<UpcomingOccurrence>>, int> {
  UpcomingOccurrencesFamily._()
    : super(
        retry: noProviderRetry,
        name: r'upcomingOccurrencesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The occurrences the signed-in person's recurrences will create in the
  /// next [days] days (after today), the earliest first. Reset with the
  /// signed-in person, read again after a write; empty signed out.

  UpcomingOccurrencesProvider call(int days) =>
      UpcomingOccurrencesProvider._(argument: days, from: this);

  @override
  String toString() => r'upcomingOccurrencesProvider';
}

/// The occurrences the signed-in person's recurrences will create from
/// [from] through [to] (civil days; only those after today exist), the
/// earliest first: one request per stretch, which the lists then filter.
/// Reset with the signed-in person, read again after a write; empty
/// signed out.

@ProviderFor(upcomingBetween)
final upcomingBetweenProvider = UpcomingBetweenFamily._();

/// The occurrences the signed-in person's recurrences will create from
/// [from] through [to] (civil days; only those after today exist), the
/// earliest first: one request per stretch, which the lists then filter.
/// Reset with the signed-in person, read again after a write; empty
/// signed out.

final class UpcomingBetweenProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<UpcomingOccurrence>>,
          List<UpcomingOccurrence>,
          FutureOr<List<UpcomingOccurrence>>
        >
    with
        $FutureModifier<List<UpcomingOccurrence>>,
        $FutureProvider<List<UpcomingOccurrence>> {
  /// The occurrences the signed-in person's recurrences will create from
  /// [from] through [to] (civil days; only those after today exist), the
  /// earliest first: one request per stretch, which the lists then filter.
  /// Reset with the signed-in person, read again after a write; empty
  /// signed out.
  UpcomingBetweenProvider._({
    required UpcomingBetweenFamily super.from,
    required (DateTime, DateTime) super.argument,
  }) : super(
         retry: noProviderRetry,
         name: r'upcomingBetweenProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$upcomingBetweenHash();

  @override
  String toString() {
    return r'upcomingBetweenProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<UpcomingOccurrence>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<UpcomingOccurrence>> create(Ref ref) {
    final argument = this.argument as (DateTime, DateTime);
    return upcomingBetween(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is UpcomingBetweenProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$upcomingBetweenHash() => r'5c5ef99c8b156901c51da87568ad24bf7e94d56c';

/// The occurrences the signed-in person's recurrences will create from
/// [from] through [to] (civil days; only those after today exist), the
/// earliest first: one request per stretch, which the lists then filter.
/// Reset with the signed-in person, read again after a write; empty
/// signed out.

final class UpcomingBetweenFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<UpcomingOccurrence>>,
          (DateTime, DateTime)
        > {
  UpcomingBetweenFamily._()
    : super(
        retry: noProviderRetry,
        name: r'upcomingBetweenProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The occurrences the signed-in person's recurrences will create from
  /// [from] through [to] (civil days; only those after today exist), the
  /// earliest first: one request per stretch, which the lists then filter.
  /// Reset with the signed-in person, read again after a write; empty
  /// signed out.

  UpcomingBetweenProvider call(DateTime from, DateTime to) =>
      UpcomingBetweenProvider._(argument: (from, to), from: this);

  @override
  String toString() => r'upcomingBetweenProvider';
}

/// The recurrence writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: a
/// write may record occurrences, which move the whole ledger.

@ProviderFor(recurrenceWrites)
final recurrenceWritesProvider = RecurrenceWritesProvider._();

/// The recurrence writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: a
/// write may record occurrences, which move the whole ledger.

final class RecurrenceWritesProvider
    extends
        $FunctionalProvider<
          RecurrenceWrites,
          RecurrenceWrites,
          RecurrenceWrites
        >
    with $Provider<RecurrenceWrites> {
  /// The recurrence writes of the screens. Each one tells the readers
  /// ([dataRevisionProvider]) what it changed once the server answered: a
  /// write may record occurrences, which move the whole ledger.
  RecurrenceWritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recurrenceWritesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurrenceWritesHash();

  @$internal
  @override
  $ProviderElement<RecurrenceWrites> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecurrenceWrites create(Ref ref) {
    return recurrenceWrites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecurrenceWrites value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecurrenceWrites>(value),
    );
  }
}

String _$recurrenceWritesHash() => r'4044a98710867153a3ab298a4163cd892c61ae96';
