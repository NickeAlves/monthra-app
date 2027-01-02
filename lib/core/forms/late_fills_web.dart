import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// Calls [onFill] with the `autocomplete` name and the text of every input
/// of Flutter's text editing host that changes, until the answer is called.
VoidCallback listenForFills(void Function(String name, String text) onFill) {
  void onEvent(web.Event event) {
    final target = event.target;
    if (target == null || !target.isA<web.HTMLInputElement>()) return;
    final input = target as web.HTMLInputElement;
    if (input.closest('flt-text-editing-host') == null) return;
    onFill(input.autocomplete, input.value);
  }

  // One function for both calls: removing needs the same reference.
  final listener = onEvent.toJS;
  // `change` too: some managers only send that one.
  for (final type in const ['input', 'change']) {
    web.document.addEventListener(type, listener);
  }
  return () {
    for (final type in const ['input', 'change']) {
      web.document.removeEventListener(type, listener);
    }
  };
}
