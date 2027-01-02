import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/network/csrf_cookie.dart';

void main() {
  test('finds the token among the other cookies', () {
    expect(
      csrfTokenIn('a=1; monthra_csrf=no-nce_1.mac; b=x=y', secure: false),
      'no-nce_1.mac',
    );
  });

  test('over TLS only the __Host- name counts', () {
    const planted = 'monthra_csrf=evil.mac';
    expect(csrfTokenIn(planted, secure: true), isNull);
    expect(
      csrfTokenIn('$planted; __Host-monthra_csrf=n.m', secure: true),
      'n.m',
    );
    expect(csrfTokenIn('__Host-monthra_csrf=n.m', secure: false), isNull);
  });

  test('anything else is no token', () {
    for (final cookies in [
      '',
      'monthra_csrf',
      'monthra_csrf=',
      'monthra_csrf=no-separator',
      'monthra_csrf=a.b.c',
      'monthra_csrf=a.b c',
      'xmonthra_csrf=n.m',
    ]) {
      expect(csrfTokenIn(cookies, secure: false), isNull, reason: cookies);
    }
  });
}
