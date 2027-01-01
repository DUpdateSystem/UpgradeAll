import 'package:material_ui/material_ui.dart';

import '../data/appimage_rpc.dart';
import '../data/getter_rpc.dart';
import '../l10n/gen/app_localizations.dart';
import 'self_install_policy.dart';

/// Builds [builder]'s child, telling it whether the self-install /
/// self-overwrite action for a tracked item must be shown disabled.
typedef SelfActionBuilder =
    Widget Function(BuildContext context, bool disabled, String tooltip);

/// Disables self-install and self-overwrite buttons for tracked items whose
/// target path resolves to the running copy of UpgradeAll while
/// `UPGRADEALL_DISABLE_SELF_INSTALL `is set.
///
/// The item is identified by path, never by name or id: [targetPath] for
/// items that have one (tracked AppImages), otherwise the paths that
/// updating [packageId] would write (see [SelfPackageResolver]).
class SelfInstallActionGuard extends StatefulWidget {
  const SelfInstallActionGuard({
    super.key,
    this.targetPath,
    this.packageId,
    this.getter,
    required this.builder,
  });

  final String? targetPath;
  final String? packageId;

  /// Used to list tracked AppImages bound to [packageId].
  final Object? getter;

  final SelfActionBuilder builder;

  @override
  State<SelfInstallActionGuard> createState() => _SelfInstallActionGuardState();
}

class _SelfInstallActionGuardState extends State<SelfInstallActionGuard> {
  bool _disabled = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(SelfInstallActionGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetPath != widget.targetPath ||
        oldWidget.packageId != widget.packageId) {
      _resolve();
    }
  }

  Future<void> _resolve() async {
    final generation = ++_generation;
    var disabled = false;
    if (selfInstallDisabledByEnvironment) {
      final path = widget.targetPath;
      if (path != null) {
        disabled = isRunningSelfPath(path);
      } else {
        final id = widget.packageId;
        if (id != null) {
          final getter = widget.getter;
          final GetterRpcClient? rpc = getter is GetterRpcClient
              ? getter
              : null;
          final resolver = SelfPackageResolver(
            listAppImages: rpc == null || currentRunningSelfPaths().isEmpty
                ? null
                : () => AppImageRpcClient(rpc).list(),
          );
          disabled = await resolver.packageTargetsSelf(id);
        }
      }
    }
    if (!mounted || generation != _generation) return;
    if (disabled != _disabled) setState(() => _disabled = disabled);
  }

  @override
  Widget build(BuildContext context) {
    final tooltip = AppLocalizations.of(context).selfInstallManagedExternally;
    return widget.builder(context, _disabled, tooltip);
  }
}

/// Wraps [child] in a tooltip when [disabled].
Widget selfInstallTooltip({
  required bool disabled,
  required String tooltip,
  required Widget child,
}) => disabled ? Tooltip(message: tooltip, child: child) : child;
