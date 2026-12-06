import 'package:flutter/widgets.dart';

/// Reads the next page of a list as its end comes into view: when
/// [controller]'s scroll gets within [loadAhead] pixels of the end, and
/// after a frame that left a short list unfilled ([fill]). [onLoadMore]
/// must ignore a call while a page is on its way or the last one is in
/// (as `TransactionsFeed.loadMore` does).
final class FeedPager {
  new(this.controller, this.onLoadMore) {
    controller.addListener(check);
  }

  /// How close to the end of the list (in pixels) the next page is read.
  static const double loadAhead = 480;

  final ScrollController controller;
  final VoidCallback onLoadMore;

  /// A check for a list too short to scroll is waiting for the frame.
  bool _fillScheduled = false;
  bool _disposed = false;

  /// Reads the next page when the end is near.
  void check() {
    if (_disposed || !controller.hasClients) return;
    if (controller.position.extentAfter < loadAhead) onLoadMore();
  }

  /// After a page comes in, a list that still does not reach [loadAhead]
  /// past the screen reads the next one.
  void fill() {
    if (_fillScheduled || _disposed) return;
    _fillScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fillScheduled = false;
      check();
    });
  }

  void dispose() {
    _disposed = true;
    controller.removeListener(check);
  }
}
