import 'package:web/web.dart' as web;

Future<void> leaveApp(String address) async =>
    web.window.location.replace(address);
