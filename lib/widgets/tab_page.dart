import 'package:flutter/material.dart';

import 'settings_action.dart';

/// Page frame of a tab: app bar with title and settings gear.
class TabPage extends StatelessWidget {
  const TabPage({
    required this.title,
    required this.body,
    this.actions = const [],
    super.key,
  });

  final String title;
  final Widget body;

  /// More buttons before the gear (2.0.0: rename the robot).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [...actions, const SettingsAction()],
      ),
      body: body,
    );
  }
}
