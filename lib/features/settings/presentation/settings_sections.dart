import 'package:flutter/widgets.dart';
import 'package:monthra/features/assistants/presentation/assistants_section.dart';
import 'package:monthra/features/settings/presentation/sections/data_section.dart';
import 'package:monthra/features/settings/presentation/sections/preferences_section.dart';
import 'package:monthra/features/settings/presentation/sections/profile_section.dart';
import 'package:monthra/features/settings/presentation/sections/security_section.dart';
import 'package:monthra/features/settings/presentation/sections/sessions_section.dart';

/// The cards of the settings page, top to bottom: the one place a new
/// section goes. A flow that needs a screen of its own becomes a sub-route
/// of the settings destination, so the menu keeps Settings selected.
const List<Widget> settingsSections = [
  ProfileSection(),
  PreferencesSection(),
  SecuritySection(),
  SessionsSection(),
  AssistantsSection(),
  DataSection(),
];
