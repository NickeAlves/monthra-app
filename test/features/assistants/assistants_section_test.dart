import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/design_system/design_system.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/profile_server.dart';
import '../settings/security_test_helpers.dart';

const _path = '/api/v1/assistants';

ProfileServer _server([List<Map<String, Object?>>? list]) =>
    ProfileServer(assistants: list ?? [assistantJson()]);

Future<ProfileServer> _pump(WidgetTester tester, ProfileServer server) =>
    pumpSignedIn(tester, location: AppRoutes.settings, server: server);

void main() {
  testWidgets('with the feature off the page has no card and no gap', (
    tester,
  ) async {
    await _pump(tester, ProfileServer());
    expect(find.text('Assistentes'), findsNothing);
    final sessions = tester.getBottomLeft(_card('Sessões')).dy;
    final data = tester.getTopLeft(_card('Seus dados')).dy;
    expect(data - sessions, MonthraSpacing.x6);
  });

  testWidgets('sits between the sessions and the data, evenly', (tester) async {
    await _pump(tester, _server());
    final card = _card('Assistentes');
    expect(
      tester.getTopLeft(card).dy - tester.getBottomLeft(_card('Sessões')).dy,
      MonthraSpacing.x6,
    );
    expect(
      tester.getTopLeft(_card('Seus dados')).dy - tester.getBottomLeft(card).dy,
      MonthraSpacing.x6,
    );
  });

  testWidgets('without assistants it says how to connect one', (tester) async {
    final copied = watchClipboard(tester);
    await _pump(tester, _server([]));
    expect(find.text('Desconectar'), findsNothing);
    expect(find.text('https://app.monthra.test/mcp'), findsOneWidget);
    await tapAndSettle(tester, button('Copiar endereço'));
    expect(copied, ['https://app.monthra.test/mcp']);
  });

  testWidgets('lists each one with its domain, access and last use', (
    tester,
  ) async {
    await _pump(
      tester,
      _server([
        assistantJson(),
        assistantJson(
          id: 'as-gpt',
          name: 'ChatGPT',
          host: 'chatgpt.com',
          paused: true,
          lastUsedAt: null,
        ),
      ]),
    );
    expect(find.text('claude.ai'), findsOneWidget);
    expect(find.text('chatgpt.com'), findsOneWidget);
    expect(find.textContaining('Ver suas finanças'), findsNWidgets(2));
    final when = DateFormat.yMMMd('pt-BR')
        .add_Hm()
        .format(DateTime.utc(2026, 11, 22, 14, 30).toLocal());
    expect(find.text('Último uso em $when'), findsOneWidget);
    expect(find.text('Ainda não leu nada'), findsOneWidget);
    expect(find.text('Pausado'), findsOneWidget);
    expect(find.bySemanticsLabel('Pausar Claude'), findsOneWidget);
    expect(find.bySemanticsLabel('Retomar ChatGPT'), findsOneWidget);
    expect(find.bySemanticsLabel('Desconectar ChatGPT'), findsOneWidget);
  });

  testWidgets('pauses and resumes', (tester) async {
    final server = await _pump(tester, _server());
    await tapAndSettle(tester, button('Pausar'));
    expect(server.adapter.sent.last.data, {'paused': true});
    expect(find.text('Claude está em pausa.'), findsOneWidget);
    expect(find.text('Pausado'), findsOneWidget);
    await waitOutToasts(tester);

    await tapAndSettle(tester, button('Retomar'));
    expect(server.adapter.sent.last.data, {'paused': false});
    expect(find.text('Pausado'), findsNothing);
  });

  testWidgets('only the button whose call runs spins', (tester) async {
    Finder spinnerIn(Finder button) =>
        find.descendant(of: button, matching: find.byType(ButtonSpinner));
    final server = await _pump(tester, _server());
    final gate = server.hold();
    await tester.ensureVisible(button('Pausar'));
    await tester.tap(button('Pausar'));
    await tester.pump();
    expect(spinnerIn(button('Pausar')), findsOneWidget);
    expect(spinnerIn(button('Desconectar')), findsNothing);
    expect(enabled(tester, 'Desconectar'), isFalse);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ButtonSpinner), findsNothing);
  });

  testWidgets('disconnects once confirmed', (tester) async {
    final server = await _pump(tester, _server());
    await tapAndSettle(tester, button('Desconectar'));
    expect(find.text('Desconectar Claude?'), findsOneWidget);
    await tapAndSettle(tester, button('Cancelar'));
    expect(server.assistants, hasLength(1));

    await tapAndSettle(tester, button('Desconectar'));
    await tester.tap(button('Desconectar').last);
    await tester.pumpAndSettle();
    expect(server.adapter.paths, contains('DELETE $_path/as-claude'));
    expect(find.text('Claude foi desconectado.'), findsOneWidget);
    expect(find.text('claude.ai'), findsNothing);
  });

  testWidgets('one disconnected elsewhere leaves the list', (tester) async {
    final server = await _pump(tester, _server());
    server.assistants = [];
    await tapAndSettle(tester, button('Pausar'));
    expect(find.text('Claude já tinha sido desconectado.'), findsOneWidget);
    expect(find.text('claude.ai'), findsNothing);
  });

  testWidgets('a failure says so and keeps the row', (tester) async {
    await _pump(
      tester,
      _server()
        ..fail('$_path/as-claude', Reply.problem(503, 'service_unavailable')),
    );
    await tapAndSettle(tester, button('Pausar'));
    expect(find.text('Nada mudou em Claude'), findsOneWidget);
    expect(find.text('Pausado'), findsNothing);
    expect(enabled(tester, 'Pausar'), isTrue);
  });

  testWidgets('a failed load offers to try again', (tester) async {
    await _pump(
      tester,
      _server()..fail(_path, Reply.problem(500, 'internal_error')),
    );
    expect(
      find.text('Não foi possível carregar os assistentes'),
      findsOneWidget,
    );
    await tapAndSettle(tester, button('Tentar de novo'));
    expect(find.text('claude.ai'), findsOneWidget);
  });

  testWidgets('a password change reads the list again', (tester) async {
    await _pump(tester, _server());
    expect(find.text('claude.ai'), findsOneWidget);
    await tapAndSettle(tester, button('Alterar senha'));
    await tester.enterText(field('Senha atual'), testPassword);
    await tester.enterText(field('Nova senha'), 'a brand new password');
    await tapAndSettle(tester, button('Salvar nova senha'));
    expect(find.text('claude.ai'), findsNothing);
  });

  for (final (name, size) in [('phone', phone), ('desktop', desktop)]) {
    for (final brightness in Brightness.values) {
      testWidgets('meets the guidelines on a $name, ${brightness.name}', (
        tester,
      ) async {
        await pumpSignedIn(
          tester,
          location: AppRoutes.settings,
          size: Size(size.width, 3600),
          brightness: brightness,
          server: ProfileServer(
            me: meJson(theme: brightness.name),
            assistants: [
              assistantJson(),
              assistantJson(id: 'as-gpt', name: 'ChatGPT', paused: true),
            ],
          ),
        );
        expect(find.text('Assistentes'), findsOneWidget);
        await expectGuidelines(tester, phone: name == 'phone');
      });
    }
  }
}

Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(MonthraCard));
