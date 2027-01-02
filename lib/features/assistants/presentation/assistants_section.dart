import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/assistants/application/assistants_controller.dart';
import 'package:monthra/features/assistants/data/models/assistant.dart';
import 'package:monthra/features/assistants/presentation/assistant_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The AI assistants connected to the account ([AssistantsController]), each
/// with a pause and a way to disconnect it, and the address a new one is
/// given. It draws nothing, [gap] included, until the list is known and
/// while the server has the feature off: nobody waits for it, and its own
/// gap above keeps the cards around it in place.
class AssistantsSection extends ConsumerStatefulWidget {
  const new({super.key});

  static const double gap = MonthraSpacing.x6;

  @override
  ConsumerState<AssistantsSection> createState() => _AssistantsSectionState();
}

enum _Action { pause, disconnect }

class _AssistantsSectionState extends ConsumerState<AssistantsSection> {
  /// What is running on each assistant.
  final Map<String, _Action> _busy = {};

  AssistantsController get _controller =>
      ref.read(assistantsControllerProvider.notifier);

  /// Runs [call], which answers what to say once done.
  Future<void> _run(
    Assistant assistant,
    _Action action,
    Future<String> Function() call,
  ) async {
    final l10n = context.l10n;
    setState(() => _busy[assistant.id] = action);
    try {
      final done = await call();
      if (!mounted) return;
      showMonthraToast(context, title: done, closeLabel: l10n.appClose);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMonthraToast(
        context,
        title: l10n.assistantsChangeFailed(assistant.clientName),
        description: l10n.apiError(e).message,
        destructive: true,
        closeLabel: l10n.appClose,
      );
    } finally {
      if (mounted) setState(() => _busy.remove(assistant.id));
    }
  }

  Future<void> _setPaused(Assistant a, {required bool paused}) {
    final l10n = context.l10n;
    return _run(a, _Action.pause, () async {
      final there = await _controller.setPaused(a.id, paused: paused);
      if (!there) return l10n.assistantsGone(a.clientName);
      return paused
          ? l10n.assistantsPausedToast(a.clientName)
          : l10n.assistantsResumedToast(a.clientName);
    });
  }

  Future<void> _disconnect(Assistant a) async {
    final l10n = context.l10n;
    final confirmed = await showMonthraConfirm(
      context,
      title: l10n.assistantsDisconnectTitle(a.clientName),
      description: l10n.assistantsDisconnectDescription,
      confirmLabel: l10n.assistantsDisconnect,
      cancelLabel: l10n.appCancel,
      barrierLabel: l10n.appClose,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(a, _Action.disconnect, () async {
      await _controller.disconnect(a.id);
      return l10n.assistantsDisconnectedToast(a.clientName);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = switch (ref.watch(assistantsControllerProvider)) {
      AsyncData(value: final list?) => _list(list),
      AsyncError(:final error) => ErrorState(
        title: l10n.assistantsLoadFailed,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => ref.invalidate(assistantsControllerProvider),
        retryLabel: l10n.appRetry,
      ),
      _ => null,
    };
    if (content == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AssistantsSection.gap),
      child: MonthraCard(
        title: Text(l10n.assistantsTitle),
        description: Text(l10n.assistantsDescription),
        // ShadCard sets the content right under the description.
        child: Padding(
          padding: const EdgeInsets.only(top: MonthraSpacing.x6),
          child: content,
        ),
      ),
    );
  }

  Widget _list(AssistantList list) {
    final theme = ShadTheme.of(context);
    final rule = Padding(
      padding: const EdgeInsets.symmetric(vertical: MonthraSpacing.x4),
      child: SizedBox(
        height: 1,
        child: ColoredBox(color: theme.colorScheme.border),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in list.assistants) ...[
          _AssistantRow(
            assistant: a,
            running: _busy[a.id],
            onPause: () => _setPaused(a, paused: !a.paused),
            onDisconnect: () => _disconnect(a),
          ),
          rule,
        ],
        _ConnectHelp(mcpUrl: list.mcpUrl),
      ],
    );
  }
}

class _AssistantRow extends StatelessWidget {
  const new({
    required this.assistant,
    required this.running,
    required this.onPause,
    required this.onDisconnect,
  });

  final Assistant assistant;
  final _Action? running;
  final VoidCallback onPause;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final a = assistant;
    final name = a.clientName;
    final muted = theme.textTheme.muted.copyWith(
      color: theme.colorScheme.mutedForeground,
    );
    final locale = Localizations.localeOf(context).toLanguageTag();
    final lastUsed = a.lastUsedAt;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            assistantIcon,
            size: 20,
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        const SizedBox(width: MonthraSpacing.x3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: MonthraSpacing.x2,
                runSpacing: MonthraSpacing.x1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.p.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.foreground,
                    ),
                  ),
                  if (a.paused)
                    ShadBadge.secondary(child: Text(l10n.assistantsPaused)),
                ],
              ),
              const SizedBox(height: MonthraSpacing.x1),
              Text(a.clientHost, style: muted),
              for (final scope in a.scopes)
                Text(l10n.assistantScope(scope), style: muted),
              Text(
                lastUsed == null
                    ? l10n.assistantsNeverUsed
                    : l10n.assistantsLastUsed(
                        DateFormat.yMMMd(locale)
                            .add_Hm()
                            .format(lastUsed.toLocal()),
                      ),
                style: muted,
              ),
              const SizedBox(height: MonthraSpacing.x3),
              Wrap(
                spacing: MonthraSpacing.x2,
                runSpacing: MonthraSpacing.x2,
                children: [
                  MonthraTapTarget(
                    child: ShadButton.outline(
                      enabled: running == null,
                      onPressed: onPause,
                      child: ButtonLabel(
                        a.paused ? l10n.assistantsResume : l10n.assistantsPause,
                        semanticsLabel: a.paused
                            ? l10n.assistantsResumeLabel(name)
                            : l10n.assistantsPauseLabel(name),
                        busy: running == _Action.pause,
                      ),
                    ),
                  ),
                  MonthraTapTarget(
                    child: ShadButton.destructive(
                      enabled: running == null,
                      onPressed: onDisconnect,
                      child: ButtonLabel(
                        l10n.assistantsDisconnect,
                        semanticsLabel: l10n.assistantsDisconnectLabel(name),
                        busy: running == _Action.disconnect,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How to connect one: it starts on the assistant's side, with [mcpUrl].
class _ConnectHelp extends StatelessWidget {
  const new({required this.mcpUrl});

  final String mcpUrl;

  Future<void> _copy(BuildContext context) async {
    final l10n = context.l10n;
    await Clipboard.setData(ClipboardData(text: mcpUrl));
    if (!context.mounted) return;
    showMonthraToast(
      context,
      title: l10n.assistantsAddressCopied,
      closeLabel: l10n.appClose,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.assistantsConnectTitle,
          style: theme.textTheme.p.copyWith(
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.foreground,
          ),
        ),
        const SizedBox(height: MonthraSpacing.x1),
        Text(
          l10n.assistantsConnectHelp,
          style: theme.textTheme.muted.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        const SizedBox(height: MonthraSpacing.x3),
        Text(
          mcpUrl,
          style: theme.textTheme.small.copyWith(
            color: theme.colorScheme.foreground,
          ),
        ),
        const SizedBox(height: MonthraSpacing.x3),
        MonthraTapTarget(
          child: ShadButton.outline(
            onPressed: () => _copy(context),
            leading: const Icon(LucideIcons.copy300),
            child: ButtonLabel(l10n.assistantsCopyAddress),
          ),
        ),
      ],
    );
  }
}
