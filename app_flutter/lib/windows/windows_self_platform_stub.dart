import 'package:material_ui/material_ui.dart';

import '../shared/uninstall_dialog.dart';

class WindowsSelfHost extends StatelessWidget {
  const WindowsSelfHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Backend for the current platform, or null where none is implemented yet.
UninstallBackend? defaultUninstallBackend() => null;
