// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leave_app.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sends the person to an address outside the app. In a browser this page
/// gives its place to it in the history (an earlier entry may still lead
/// here, such as a sign-in on the way); on a device it opens in the browser.

@ProviderFor(leaveApp)
final leaveAppProvider = LeaveAppProvider._();

/// Sends the person to an address outside the app. In a browser this page
/// gives its place to it in the history (an earlier entry may still lead
/// here, such as a sign-in on the way); on a device it opens in the browser.

final class LeaveAppProvider
    extends
        $FunctionalProvider<
          Future<void> Function(String address),
          Future<void> Function(String address),
          Future<void> Function(String address)
        >
    with $Provider<Future<void> Function(String address)> {
  /// Sends the person to an address outside the app. In a browser this page
  /// gives its place to it in the history (an earlier entry may still lead
  /// here, such as a sign-in on the way); on a device it opens in the browser.
  LeaveAppProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'leaveAppProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$leaveAppHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function(String address)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function(String address) create(Ref ref) {
    return leaveApp(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function(String address) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<void> Function(String address)>(value),
    );
  }
}

String _$leaveAppHash() => r'eeb518f476415425cbf7662b77fa173ba54c778c';
