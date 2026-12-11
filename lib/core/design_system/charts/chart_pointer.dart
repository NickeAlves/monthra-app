import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Which point (a month, say) of a chart the pointer or the finger is on,
/// for the charts that draw their own tooltip: anywhere over the chart
/// counts, so the preview follows a mouse, a drag or a long press from
/// point to point (user decision of 2026-12-11).
///
/// A mouse keeps the preview until it leaves the chart. A finger keeps it
/// for [linger] after lifting, so a tap can be read; a vertical swipe that
/// turns into a scroll clears it at once.
mixin ChartPointer<T extends StatefulWidget> on State<T> {
  /// How long a preview stays after the finger lifts.
  static const linger = Duration(milliseconds: 1500);

  /// The point under the pointer, or null.
  int? get focused => _focused;
  int? _focused;

  Timer? _linger;
  bool _mouse = false;

  /// Feeds an fl_chart touch event, with the point it is over ([index]).
  void onPointer(FlTouchEvent event, int? index) {
    switch (event) {
      case FlPointerHoverEvent():
        _mouse = true;
        _show(index);
      case FlPointerExitEvent():
        _clear();
      case FlTapDownEvent(:final details):
        _mouse = details.kind == PointerDeviceKind.mouse;
        _show(index);
      case FlPanDownEvent() ||
          FlPanStartEvent() ||
          FlPanUpdateEvent() ||
          FlLongPressStart() ||
          FlLongPressMoveUpdate():
        _show(index);
      case FlPanCancelEvent() || FlTapCancelEvent():
        if (!_mouse) _clear();
      case FlPanEndEvent() || FlTapUpEvent() || FlLongPressEnd():
        if (!_mouse) {
          _linger?.cancel();
          _linger = Timer(linger, _clear);
        }
      default:
        break;
    }
  }

  void _show(int? index) {
    _linger?.cancel();
    if (index == null || index == _focused) return;
    setState(() => _focused = index);
  }

  void _clear() {
    _linger?.cancel();
    if (_focused == null || !mounted) return;
    setState(() => _focused = null);
  }

  @override
  void dispose() {
    _linger?.cancel();
    super.dispose();
  }
}
