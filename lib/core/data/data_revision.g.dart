// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_revision.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Counts the writes that changed each [DataSet]. A screen that writes
/// calls [DataRevision.bump] with what the write can change once the
/// server answered; a provider watches its own set (`select((r) =>
/// r[DataSet.accounts])`) and reads again. Writers and readers never
/// import each other (the dashboard reads the accounts feature, which
/// writes), and a read that no screen holds anymore is simply dropped.
///
/// A write names every set whose answer it can change on the server, and
/// the wider choice when in doubt: a read too many costs a request, one
/// missing shows a stale total. `test/features/data_effects_test.dart`
/// lists the effects of every write.

@ProviderFor(DataRevision)
final dataRevisionProvider = DataRevisionProvider._();

/// Counts the writes that changed each [DataSet]. A screen that writes
/// calls [DataRevision.bump] with what the write can change once the
/// server answered; a provider watches its own set (`select((r) =>
/// r[DataSet.accounts])`) and reads again. Writers and readers never
/// import each other (the dashboard reads the accounts feature, which
/// writes), and a read that no screen holds anymore is simply dropped.
///
/// A write names every set whose answer it can change on the server, and
/// the wider choice when in doubt: a read too many costs a request, one
/// missing shows a stale total. `test/features/data_effects_test.dart`
/// lists the effects of every write.
final class DataRevisionProvider
    extends $NotifierProvider<DataRevision, Map<DataSet, int>> {
  /// Counts the writes that changed each [DataSet]. A screen that writes
  /// calls [DataRevision.bump] with what the write can change once the
  /// server answered; a provider watches its own set (`select((r) =>
  /// r[DataSet.accounts])`) and reads again. Writers and readers never
  /// import each other (the dashboard reads the accounts feature, which
  /// writes), and a read that no screen holds anymore is simply dropped.
  ///
  /// A write names every set whose answer it can change on the server, and
  /// the wider choice when in doubt: a read too many costs a request, one
  /// missing shows a stale total. `test/features/data_effects_test.dart`
  /// lists the effects of every write.
  DataRevisionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataRevisionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataRevisionHash();

  @$internal
  @override
  DataRevision create() => DataRevision();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<DataSet, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<DataSet, int>>(value),
    );
  }
}

String _$dataRevisionHash() => r'4f4d59fb71ffd6a4bd0a4e8e445d3fc832f29c25';

/// Counts the writes that changed each [DataSet]. A screen that writes
/// calls [DataRevision.bump] with what the write can change once the
/// server answered; a provider watches its own set (`select((r) =>
/// r[DataSet.accounts])`) and reads again. Writers and readers never
/// import each other (the dashboard reads the accounts feature, which
/// writes), and a read that no screen holds anymore is simply dropped.
///
/// A write names every set whose answer it can change on the server, and
/// the wider choice when in doubt: a read too many costs a request, one
/// missing shows a stale total. `test/features/data_effects_test.dart`
/// lists the effects of every write.

abstract class _$DataRevision extends $Notifier<Map<DataSet, int>> {
  Map<DataSet, int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<DataSet, int>, Map<DataSet, int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<DataSet, int>, Map<DataSet, int>>,
              Map<DataSet, int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
