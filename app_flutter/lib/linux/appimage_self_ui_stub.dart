import 'package:material_ui/material_ui.dart';

class AppImageSelfHost extends StatelessWidget {
  const AppImageSelfHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

class AppImageUninstallTile extends StatelessWidget {
  const AppImageUninstallTile({super.key, this.narrow = false});

  final bool narrow;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
