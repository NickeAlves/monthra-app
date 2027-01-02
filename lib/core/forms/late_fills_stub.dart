import 'package:flutter/foundation.dart';

/// Devices fill fields through the platform: nothing to listen to.
VoidCallback listenForFills(void Function(String name, String text) onFill) =>
    () {};
