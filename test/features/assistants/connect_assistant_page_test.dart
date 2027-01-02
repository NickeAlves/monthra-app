import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/auth/presentation/login_page.dart';

import '../../helpers/app.dart';
import '../../helpers/auth_fixtures.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/profile_server.dart';
import '../settings/security_test_helpers.dart';
import 'assistants_test_helpers.dart';

const _request = '/api/v1/assistants/requests/$testAssistantRequestId';
const _title = 'Conectar Claude ao Monthra?';
const _gone = 'Este pedido não vale mais';

ProfileServer _server({bool mfa = false, String theme = 'light'}) =>
    ProfileServer(
      me: meJson(mfa: mfa, theme: theme),
      assistants: [],
    );

Finder get _password => field('Senha');

void main() {
  testWidgets('shows who asks, for what, and the account', (tester) async {
    final server = _server();
    await pumpConnect(tester, server: server);

    expect(find.text(_title), findsOneWidget);
    expect(find.text('Domínio verificado: claude.ai'), findsOneWidget);
    expect(find.text('Conta: ana@example.com'), findsOneWidget);
    expect(find.textContaining('Ver suas finanças'), findsOneWidget);
    expect(find.textContaining('é enviado à empresa'), findsOneWidget);
    // No keyboard over it on a phone.
    expect(tester.testTextInput.isVisible, isFalse);
    expect(
      tester.appLocation.toString(),
      '/connect-assistant?request=$testAssistantRequestId',
    );
  });

  testWidgets('the password connects it and leads back', (tester) async {
    final server = _server();
    final left = await pumpConnect(tester, server: server);
    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Conectar'));

    expect(server.adapter.sent.last.path, '$_request/approve');
    expect(server.adapter.sent.last.data, {'password': testPassword});
    expect(server.assistants, hasLength(1));
    expect(left, ['$assistantReturn?code=secret']);
    expect(find.text('Claude está conectado'), findsOneWidget);
    // The browser did not go: the button tries again, with no new answer.
    await tapAndSettle(tester, button('Voltar para Claude'));
    expect(left, hasLength(2));
    expect(server.adapter.count('POST', '$_request/approve'), 1);
  });

  testWidgets('signed out, the same request comes back after the sign-in', (
    tester,
  ) async {
    final server = _server();
    await pumpConnect(tester, server: server, signedIn: false);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(server.adapter.count('GET', _request), 0);

    await tester.enterText(field('E-mail'), 'ana@example.com');
    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Entrar'));
    expect(find.text(_title), findsOneWidget);
    expect(server.adapter.count('GET', _request), 1);
  });

  testWidgets('and after a sign-in in two steps', (tester) async {
    final server = _server(mfa: true)
      ..fail('/api/v1/auth/login', Reply.json(challengeJson()))
      ..fail('/api/v1/auth/mfa/verify', Reply.json(sessionJson()));
    await pumpConnect(tester, server: server, signedIn: false);
    await tester.enterText(field('E-mail'), 'ana@example.com');
    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Entrar'));
    expect(tester.appLocation.path, AppRoutes.mfa);
    // The sixth digit sends it.
    await tester.enterText(field('Código'), testTotp);
    await tester.pumpAndSettle();
    expect(find.text(_title), findsOneWidget);
    expect(
      tester.appLocation.queryParameters['request'],
      testAssistantRequestId,
    );
  });

  testWidgets('a wrong password stays on the page', (tester) async {
    final server = _server();
    final left = await pumpConnect(tester, server: server);
    await tester.enterText(_password, 'not the password');
    await tapAndSettle(tester, button('Conectar'));
    expect(find.text('Essa não é a sua senha atual.'), findsOneWidget);
    expect(left, isEmpty);

    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Conectar'));
    expect(left, hasLength(1));
  });

  testWidgets('asks for the code with two-step verification', (tester) async {
    final server = _server(mfa: true);
    final left = await pumpConnect(tester, server: server);
    await tester.enterText(_password, testPassword);
    await tester.enterText(field('Código'), testTotp);
    await tester.pumpAndSettle();
    if (left.isEmpty) await tapAndSettle(tester, button('Conectar'));
    expect(server.adapter.sent.last.data, {
      'password': testPassword,
      'code': testTotp,
    });
    expect(left, hasLength(1));
  });

  testWidgets('two-step verification turned on elsewhere asks for the code', (
    tester,
  ) async {
    final server = _server();
    final left = await pumpConnect(tester, server: server);
    server.me = meJson(mfa: true, theme: 'light');
    expect(find.text('Código'), findsNothing);
    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Conectar'));
    expect(find.text('Código'), findsOneWidget);
    expect(left, isEmpty);
  });

  testWidgets('refusing connects nothing and leads back', (tester) async {
    final server = _server();
    final left = await pumpConnect(tester, server: server);
    await tapAndSettle(tester, button('Não conectar'));
    expect(left, ['$assistantReturn?error=access_denied']);
    expect(server.assistants, isEmpty);
    expect(find.text('Nada foi conectado'), findsOneWidget);
  });

  testWidgets('one answer at a time', (tester) async {
    final server = _server();
    await pumpConnect(tester, server: server);
    await tester.enterText(_password, testPassword);
    final gate = server.hold('POST');
    await tester.ensureVisible(button('Conectar'));
    await tester.tap(button('Conectar'));
    await tester.pump();
    expect(enabled(tester, 'Não conectar'), isFalse);
    expect(
      find.descendant(
        of: button('Não conectar'),
        matching: find.byType(ButtonSpinner),
      ),
      findsNothing,
    );
    gate.complete();
    await tester.pumpAndSettle();
    expect(server.adapter.count('POST', '$_request/deny'), 0);
  });

  testWidgets('a refusal that fails can go again', (tester) async {
    final server = _server()
      ..fail('$_request/deny', Reply.problem(500, 'internal_error'));
    final left = await pumpConnect(tester, server: server);
    await tapAndSettle(tester, button('Não conectar'));
    expect(left, isEmpty);
    expect(find.text(_title), findsOneWidget);
    await tapAndSettle(tester, button('Não conectar'));
    expect(left, hasLength(1));
  });

  testWidgets('a request no longer valid says to start again', (tester) async {
    await pumpConnect(tester, server: _server()..assistantRequest = null);
    expect(find.text(_gone), findsOneWidget);
    await tapAndSettle(tester, button('Ir para o painel'));
    expect(tester.appLocation.path, AppRoutes.home);
  });

  testWidgets('a request that expires while the page is open', (tester) async {
    final server = _server();
    final left = await pumpConnect(tester, server: server);
    server.assistantRequest = null;
    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Conectar'));
    expect(find.text(_gone), findsOneWidget);
    expect(left, isEmpty);
  });

  testWidgets('with the feature off there is nothing to answer', (
    tester,
  ) async {
    await pumpConnect(tester, server: ProfileServer());
    expect(find.text(_gone), findsOneWidget);
  });

  testWidgets('a full account leads to the settings', (tester) async {
    final server = _server()..maxAssistants = 0;
    await pumpConnect(tester, server: server);
    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Conectar'));
    expect(find.text('Limite de assistentes atingido'), findsOneWidget);
    await tapAndSettle(tester, button('Configurações'));
    expect(tester.appLocation.path, AppRoutes.settings);
  });

  testWidgets('a failed read can go again', (tester) async {
    final server = _server()
      ..fail(_request, Reply.problem(500, 'internal_error'));
    await pumpConnect(tester, server: server);
    expect(find.text(_title), findsNothing);
    await tapAndSettle(tester, button('Tentar de novo'));
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('never goes to an address of another kind', (tester) async {
    final server = _server()
      ..fail(
        '$_request/approve',
        Reply.json({'redirectTo': 'javascript:alert(1)'}),
      );
    final left = await pumpConnect(tester, server: server);
    await tester.enterText(_password, testPassword);
    await tapAndSettle(tester, button('Conectar'));
    expect(left, isEmpty);
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('a permission this app does not know is shown', (tester) async {
    final server = _server();
    server.assistantRequest = {
      ...server.assistantRequest!,
      'scopes': ['finance:read', 'transactions:write'],
    };
    await pumpConnect(tester, server: server);
    expect(find.text('Outra permissão: transactions:write'), findsOneWidget);
  });

  for (final (code, text) in [
    ('invalid_client', 'O Monthra não reconhece'),
    ('invalid_redirect_uri', 'O Monthra não reconhece'),
    ('client_unavailable', 'O assistente não respondeu'),
    ('invalid_request', 'O pedido do assistente chegou incompleto'),
    ('<b>Ligue+para+0800</b>', 'O pedido do assistente chegou incompleto'),
  ]) {
    testWidgets('explains $code without a session', (tester) async {
      final server = _server();
      await pumpConnect(
        tester,
        server: server,
        fragment: 'error=$code',
        signedIn: false,
      );
      expect(find.text('Não foi possível conectar'), findsOneWidget);
      expect(find.textContaining(text), findsOneWidget);
      expect(find.textContaining('0800'), findsNothing);
    });
  }

  testWidgets('an id of another shape never reaches the API', (tester) async {
    final server = _server();
    await pumpConnect(tester, server: server, fragment: 'request=..%2F..%2Fme');
    expect(find.text(_gone), findsOneWidget);
    expect(server.adapter.paths.where((p) => p.contains('assist')), isEmpty);
  });

  for (final (name, size) in [('phone', phone), ('desktop', desktop)]) {
    for (final brightness in Brightness.values) {
      testWidgets('meets the guidelines on a $name, ${brightness.name}', (
        tester,
      ) async {
        await pumpConnect(
          tester,
          server: _server(mfa: true, theme: brightness.name),
          size: Size(size.width, 1600),
          brightness: brightness,
        );
        expect(find.text(_title), findsOneWidget);
        await expectGuidelines(tester, phone: name == 'phone');
      });
    }
  }
}
