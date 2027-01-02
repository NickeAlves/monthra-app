import 'package:flutter/widgets.dart';
import 'package:monthra/features/assistants/data/models/assistant.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

extension AssistantLabels on AppLocalizations {
  /// What [scope] lets an assistant do. One newer than this app reads as
  /// the server wrote it: nothing is granted without being shown.
  String assistantScope(String scope) => switch (scope) {
    assistantScopeRead => assistantsScopeRead,
    _ => assistantsScopeUnknown(scope),
  };
}

const IconData assistantIcon = LucideIcons.bot300;
