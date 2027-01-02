import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/core/platform/leave_app.dart';
import 'package:monthra/features/assistants/application/assistants_controller.dart';
import 'package:monthra/features/assistants/data/assistants_api.dart';
import 'package:monthra/features/assistants/data/models/assistant.dart';
import 'package:monthra/features/assistants/presentation/assistant_labels.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/presentation/auth_layout.dart';
import 'package:monthra/features/settings/presentation/data/widgets/data_point.dart';
import 'package:monthra/features/settings/presentation/security/mfa_profile.dart';
import 'package:monthra/features/settings/presentation/security/widgets/step_up_form.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

enum _Step {
  loading,

  /// The request could not be read now; it may still be good.
  failed,

  /// Who asks, for what, and the answer.
  asking,

  /// Unknown, expired, answered already or opened by another account.
  gone,

  /// No room for another assistant.
  full,

  /// Answered: on the way back to the assistant.
  connected,
  denied,
}

/// An AI assistant asks to read the account (`/connect-assistant`, opened by
/// the server's `GET /oauth/authorize`): who it is, what it will see, and
/// the password (and a code) to let it. Either answer sends the browser back
/// to the assistant.
class ConnectAssistantPage extends ConsumerStatefulWidget {
  const new({required this.requestId, required this.error, super.key});

  /// The request to answer; null when the address holds no valid one.
  final String? requestId;

  /// Why the server could not take the request. Anyone can write one in a
  /// link, so it only picks a sentence and is never shown.
  final String? error;

  /// The `?request=` of [uri] when it looks like an id of the server's.
  static String? requestOf(Uri uri) {
    final id = uri.queryParameters['request'];
    return id != null && _id.hasMatch(id) ? id : null;
  }

  static String? errorOf(Uri uri) => uri.queryParameters['error'];

  static final _id = RegExp(r'^[A-Za-z0-9_-]{43}$');

  @override
  ConsumerState<ConnectAssistantPage> createState() =>
      _ConnectAssistantPageState();
}

class _ConnectAssistantPageState extends ConsumerState<ConnectAssistantPage> {
  late _Step _step = widget.requestId == null ? _Step.gone : _Step.loading;

  /// Set from [_Step.asking] on.
  late AssistantRequest _request;
  ApiException? _error;

  /// An answer is on its way, and whether it is the refusal.
  bool _busy = false;
  bool _denying = false;

  /// Where the answer leads: it carries the assistant's code, so it lives
  /// here only.
  late String _returnTo;

  AssistantsApi get _api => ref.read(assistantsApiProvider);

  @override
  void initState() {
    super.initState();
    if (_step == _Step.loading) unawaited(_load());
  }

  static bool _isGone(ApiException e) =>
      e is ApiProblemException &&
      (e.code == ProblemCode.assistantRequestInvalid ||
          e.code == ProblemCode.notFound);

  Future<void> _load() async {
    try {
      final request = await _api.request(widget.requestId!);
      if (!mounted) return;
      setState(() {
        _request = request;
        _step = _Step.asking;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _step = _isGone(e) ? _Step.gone : _Step.failed;
      });
    }
  }

  void _retry() {
    setState(() {
      _error = null;
      _step = _Step.loading;
    });
    unawaited(_load());
  }

  Future<void> _approve(String password, String code) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final to = await _api.approve(
        widget.requestId!,
        password: password,
        code: code,
      );
      _leave(to, _Step.connected);
    } on ApiProblemException catch (e) {
      if (e.code == ProblemCode.limitReached) {
        if (mounted) setState(() => _step = _Step.full);
        return;
      }
      if (_isGone(e)) {
        if (mounted) setState(() => _step = _Step.gone);
        return;
      }
      // No code sent, yet one was asked: two-step verification was turned
      // on elsewhere. Once the profile says so, the form asks for it.
      if (code.isEmpty && e.code == ProblemCode.mfaCodeInvalid) {
        await reloadMfa(ref);
      }
      rethrow;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deny() async {
    if (_busy) return;
    setState(() {
      _busy = _denying = true;
      _error = null;
    });
    try {
      _leave(await _api.deny(widget.requestId!), _Step.denied);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (_isGone(e)) {
          _step = _Step.gone;
        } else {
          _error = e;
        }
      });
    } finally {
      if (mounted) setState(() => _busy = _denying = false);
    }
  }

  void _leave(String to, _Step step) {
    if (!mounted) return;
    setState(() {
      _returnTo = to;
      _step = step;
    });
    if (step == _Step.connected) ref.invalidate(assistantsControllerProvider);
    _go();
  }

  void _go() => unawaited(ref.read(leaveAppProvider)(_returnTo));

  @override
  Widget build(BuildContext context) => AuthLayout(
    child: switch (_step) {
      _Step.loading => const _Loading(),
      _Step.failed => _failed(context),
      _Step.asking => _asking(context, _request),
      _Step.gone => _gone(context),
      _Step.full => _full(context),
      _Step.connected || _Step.denied => _answered(context, _request),
    },
  );

  Widget _asking(BuildContext context, AssistantRequest request) {
    final l10n = context.l10n;
    final error = _error;
    final email = ref.watch(
      authControllerProvider.select((s) => s is SignedIn ? s.me.email : null),
    );
    const between = SizedBox(height: MonthraSpacing.x4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeading(
          title: l10n.connectAssistantTitle(request.clientName),
          subtitle: l10n.connectAssistantSubtitle,
        ),
        DataPoint(
          icon: LucideIcons.globe300,
          text: l10n.connectAssistantHost(request.clientHost),
        ),
        if (email != null) ...[
          between,
          DataPoint(
            icon: LucideIcons.user300,
            text: l10n.connectAssistantAccount(email),
          ),
        ],
        for (final scope in request.scopes) ...[
          between,
          DataPoint(icon: LucideIcons.eye300, text: l10n.assistantScope(scope)),
        ],
        between,
        DataPoint(
          icon: LucideIcons.send300,
          text: l10n.connectAssistantSharing(request.clientName),
        ),
        between,
        DataPoint(
          icon: LucideIcons.pause300,
          text: l10n.connectAssistantControl,
        ),
        const SizedBox(height: MonthraSpacing.x6),
        if (error != null) ...[
          FormAlert.error(l10n.apiError(error)),
          const SizedBox(height: MonthraSpacing.x6),
        ],
        StepUpForm(
          askCode: watchMfaEnabled(ref),
          // What is asked comes first: on a phone the keyboard would hide it.
          autofocus: false,
          submitLabel: l10n.connectAssistantApprove,
          onSubmit: _approve,
          secondary: MonthraTapTarget(
            child: ShadButton.outline(
              enabled: !_busy,
              onPressed: _deny,
              child: ButtonLabel(l10n.connectAssistantDeny, busy: _denying),
            ),
          ),
        ),
      ],
    );
  }

  Widget _answered(BuildContext context, AssistantRequest request) {
    final l10n = context.l10n;
    return _Message(
      title: _step == _Step.connected
          ? l10n.connectAssistantDoneTitle(request.clientName)
          : l10n.connectAssistantDeniedTitle,
      message: l10n.connectAssistantLeaving(request.clientName),
      action: ShadButton(
        onPressed: _go,
        child: ButtonLabel(l10n.connectAssistantReturn(request.clientName)),
      ),
    );
  }

  Widget _gone(BuildContext context) {
    final l10n = context.l10n;
    final (title, message) = switch (widget.error) {
      null => (l10n.connectAssistantGoneTitle, l10n.connectAssistantGone),
      'client_unavailable' => (
        l10n.connectAssistantRefusedTitle,
        l10n.connectAssistantUnavailable,
      ),
      'invalid_client' || 'invalid_redirect_uri' => (
        l10n.connectAssistantRefusedTitle,
        l10n.connectAssistantUnknownClient,
      ),
      _ => (l10n.connectAssistantRefusedTitle, l10n.connectAssistantInvalid),
    };
    return _Message(
      title: title,
      message: message,
      action: ShadButton.outline(
        onPressed: () => context.go(AppRoutes.home),
        child: ButtonLabel(l10n.connectAssistantHome),
      ),
    );
  }

  Widget _full(BuildContext context) {
    final l10n = context.l10n;
    return _Message(
      title: l10n.connectAssistantFullTitle,
      message: l10n.connectAssistantFull,
      action: ShadButton(
        onPressed: () => context.go(AppRoutes.settings),
        child: ButtonLabel(l10n.navSettings),
      ),
    );
  }

  Widget _failed(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeading(title: l10n.connectAssistantLoadingTitle),
        FormAlert.error(l10n.apiError(_error!)),
        const SizedBox(height: MonthraSpacing.x6),
        MonthraTapTarget(
          child: ShadButton(
            onPressed: _retry,
            leading: const Icon(LucideIcons.rotateCw300),
            child: ButtonLabel(l10n.appRetry),
          ),
        ),
      ],
    );
  }
}

/// A step that only says something: read out when it takes the place of
/// another.
class _Message extends StatelessWidget {
  const new({required this.title, required this.message, required this.action});

  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        liveRegion: true,
        container: true,
        explicitChildNodes: true,
        child: AuthHeading(title: title, subtitle: message),
      ),
      MonthraTapTarget(child: action),
    ],
  );
}

class _Loading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AuthHeading(title: context.l10n.connectAssistantLoadingTitle),
      const SkeletonText(),
    ],
  );
}
