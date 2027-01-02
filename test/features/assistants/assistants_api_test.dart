import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/features/assistants/data/assistants_api.dart';

void main() {
  test('goes back to https, or http on this computer only', () {
    for (final (address, allowed) in [
      ('https://claude.ai/api/mcp/auth_callback?code=a&state=b', true),
      ('http://localhost:3118/callback?code=a', true),
      ('http://127.0.0.1:50000/callback', true),
      ('http://[::1]:50000/callback', true),
      ('http://claude.ai/callback', false),
      ('http://localhost.evil.com/callback', false),
      ('https://claude.ai@evil.com/callback', false),
      ('javascript:alert(1)', false),
      ('data:text/html,x', false),
      ('claude://callback', false),
      ('//evil.com', false),
      ('/dashboard', false),
      ('', false),
    ]) {
      expect(isReturnAddress(address), allowed, reason: address);
    }
  });
}
