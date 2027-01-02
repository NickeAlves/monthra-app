import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> leaveApp(String address) async {
  try {
    await launchUrl(Uri.parse(address), mode: LaunchMode.externalApplication);
  } on PlatformException {
    // Nothing opened: the page that asked stays, with its button.
  }
}
